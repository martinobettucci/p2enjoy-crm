#!/usr/bin/env bash
# @spec CRM-005 (docs/BACKLOG.md) — seed socle : comptes, espace de travail, rôles
# @spec CRM-092 (docs/BACKLOG.md), docs/SPEC-session-sso.md §11 — tranche T4 : aucun compte n'est plus
#       créé ; les attentes de l'espace sont consommées par la vraie connexion LeLabs
# @spec CRM-123 (docs/BACKLOG.md), docs/SPEC-cards.md §3.6 point 11 — l'espace seedé écrit explicitement le préfixe
#       d'adresse « c- », que de nombreuses preuves supposent ; un préfixe modifié se démontre dans l'E2E de la plateforme
# @spec CRM-020 (docs/BACKLOG.md) — tracks de démonstration, dont un archivé
# @spec CRM-021 (docs/BACKLOG.md) — channels de démonstration, dont un archivé
# @spec CRM-030 (docs/BACKLOG.md) — catalogue de nœuds de démonstration, dont un archivé
# @spec CRM-031 (docs/BACKLOG.md) — workflow par défaut, ses étapes et ses transitions
# @spec CRM-032 (docs/BACKLOG.md) — copie du workflow vers un track, par la véritable RPC
# @spec CRM-035 (docs/BACKLOG.md) — champs de formulaire et règles de visibilité
# @spec CRM-018 (docs/BACKLOG.md) — champs exigés par une transition, avec intégrité référentielle
# @spec CRM-078 (docs/BACKLOG.md) — une version publiée du workflow par défaut
# @spec CRM-073 (docs/BACKLOG.md) — tranche T3 : trois webhooks et leurs remises par la vraie chaîne (docs/SPEC-seed.md §34,
#       docs/SPEC-webhooks.md §8)
# @spec CRM-074 (docs/BACKLOG.md) — tranche T3 : un courrier réellement reçu avec cinq pièces jointes, leur texte extrait
#       par la vraie chaîne (docs/SPEC-seed.md §35, docs/SPEC-pieces-jointes.md §8)
# @spec CRM-081 (docs/BACKLOG.md) — deux affaires en sommeil, dont une échue (docs/SPEC-cards.md §16.11.6)
# @spec CRM-062 (docs/BACKLOG.md) — la relance de la card figée, écrite par le VRAI mécanisme
#       (docs/SPEC-relances.md §9.9)
# @spec CRM-060 (docs/BACKLOG.md) — contacts et organisations, tranche 1 (docs/SPEC-contacts.md §5)
# @spec CRM-063 (docs/BACKLOG.md) — tranche 4a : la séquence de relance de démonstration et ses
#       trois paliers (docs/SPEC-modeles-emails.md §11.9)
# @spec CRM-097 (docs/BACKLOG.md) — tranche T2.d : une suggestion de l'assistant IA en revue, par la vraie fonction
#       et le simulateur (docs/SPEC-ia.md §11.6, §12.8)
# @spec CRM-097 tranche T3.d — une suggestion qui fait évoluer le workflow par défaut, en revue, avec son défaut
#       `remapping_required` (docs/SPEC-seed.md §16 bis, docs/SPEC-ia.md §13.5) ; décision 620
# @spec CRM-099 (docs/BACKLOG.md) — tranche T2 : les réels des lignes de coût et une ligne soldée (docs/SPEC-seed.md
#       §18, docs/SPEC-costs.md §2.3 bis)
# @spec CRM-098 (docs/BACKLOG.md) — tranche T4 : le temps et le coût du personnel de démonstration, par la vraie API
#       sous le jeton de chaque profil (docs/SPEC-seed.md §17, docs/SPEC-temps.md §8) ; décision 621
# @spec docs/SPEC-seed.md §2 (contrat), §2.9 (copie), §3 (mécanismes mesurés), §4 (identifiants),
#       §5 (gardes)
# @spec docs/SPEC-tracks.md §8 (seed des tracks) ; docs/SPEC-channels.md §8 (seed des channels)
# @spec docs/SPEC-workflow-engine.md §2.9 (catalogue initial), §3.9 (workflow par défaut),
#       §4.10 (copie livrée par le seed)
# @spec docs/SPEC-form-composer.md §2.9 (champs et règles livrés par le seed) ;
#       docs/SPEC-seed.md §2.10
# @spec docs/SCHEMA.md §1 (identité et cloisonnement), §2 (organisation), §3 (workflows),
#       §4 (formulaires conditionnels)
# @spec docs/SPEC-permissions-rls.md §2.1 (rôles de workspace)
# @spec docs/DAT.md §11 (données de développement) ; README.md §5 et §8
# @spec CRM-103 (docs/BACKLOG.md) — tranche T3.b : le connecteur MCP, comptes, matrices et journal par de vraies
#       connexions OAuth (docs/SPEC-seed.md §22, docs/SPEC-mcp.md §12)
# @spec CRM-105 (docs/BACKLOG.md) — descriptions des tracks, channels et affaires : docs/SPEC-seed.md §20,
#       docs/DESIGN_SYSTEM.md §5.58 (décision 629)
# @spec CRM-111 T2.4.3 (docs/BACKLOG.md) — les lectures et mises à jour de rattachement passent par card_placements,
#       sous la clé de service (décision 746, migration 124) ; docs/SPEC-rattachements.md §12
# @spec CRM-156 (docs/BACKLOG.md) — tranche T5 : l'inbox — un mail transféré, un expéditeur bloqué, un expéditeur inconnu,
#       par la vraie relève et les RPC de l'écran (docs/SPEC-seed.md §49 ; docs/SPEC-mail-subsystem.md §32.12)
# @spec CRM-159 (docs/BACKLOG.md) — tranche T4 : deux mails Spam, l'un aussi Lead, déposés et relevés, pastillés par la vraie
#       passe (docs/SPEC-seed.md §52 ; docs/SPEC-mail-subsystem.md §31.13.8)
# @spec CRM-160 (docs/BACKLOG.md) — une réponse reçue à la seule adresse d'une affaire, dans le fil de l'envoi de Camille,
#       déposée et relevée ; « Seulement moi » la retient pour Camille et Driss (docs/SPEC-seed.md §53 ;
#       docs/SPEC-mail-subsystem.md §27.7)
# @spec INC-335 (docs/BACKLOG.md, correctif de la décision 805, T1) — Camille reçoit une identité personnelle, et
#       l'envoi de démonstration part d'elle : l'identité de service ne s'emprunte plus ; docs/SPEC-seed.md §2.18,
#       docs/SPEC-mail-subsystem.md §14.2 et §22.14
# @spec CRM-162 (docs/BACKLOG.md) — tranche T3 : les homonymes de « Studio Lumen », pour que l'aperçu du déplacement d'un
#       track du seed liste des référentiels réutilisés, des créés, et un refus (docs/SPEC-seed.md §54 ;
#       docs/SPEC-deplacement-track.md §7, §14)
# @spec CRM-165 (docs/BACKLOG.md) — tranche T3 : les consignes de la plateforme, écrites par Sabine par la vraie fonction et
#       sous son jeton, pour que l'onglet « Connecteur MCP » montre un texte, son auteur et sa date (docs/SPEC-seed.md §56 ;
#       docs/SPEC-mcp.md §18.6)
# @spec INC-216 (docs/BACKLOG.md) — tranche T1 : « Studio Lumen » reçoit son fuseau par la vraie fonction, sous le jeton de son
#       administratrice, pour que le rendu d'un e-mail y diffère de celui de l'espace principal (docs/SPEC-seed.md §57 ;
#       docs/SPEC-modeles-emails.md §8.6 bis)
#
# Applique le seed socle sur la pile de développement en cours d'exécution.
#
# Rien n'est écrit en SQL direct : les comptes naissent de l'API d'administration GoTrue, les
# profils du trigger de `CRM-003`, l'espace de travail et les appartenances de l'API REST
# (docs/JOURNAL.md décision 32). Un seed qui contournerait le produit ne prouverait rien du
# produit.
#
# Le script CONVERGE : il est rejouable sans erreur ni doublon, et rattrape une dérive. Il ne
# détruit aucune donnée inconnue ni copie utilisateur. La seule reconstruction destructive est
# celle de l'ancienne fixture dérivée sans formulaire, sous les gardes de la décision 300.
#
# GARDE PRINCIPALE : il refuse tout profil d'environnement autre que `dev`. Les mots de passe
# qu'il pose sont publiés dans ce dépôt.
#
# Usage :
#   supabase/seed/apply-seed.sh
#   supabase/seed/apply-seed.sh --help

set -euo pipefail

# shellcheck source=../../scripts/lib/env.sh
source "$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)/scripts/lib/env.sh"
# shellcheck source=scripts/lib/sso.sh
source "$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)/scripts/lib/sso.sh"
# shellcheck source=scripts/lib/fuseau.sh
source "$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)/scripts/lib/fuseau.sh"

usage() { print_header_help "${BASH_SOURCE[0]}"; }

while [ $# -gt 0 ]; do
	case "$1" in
		--help|-h) usage; exit 0 ;;
		*)         die "option inconnue « $1 ». Voir supabase/seed/apply-seed.sh --help." ;;
	esac
	shift
done

# --- Gardes ------------------------------------------------------------------------------------

# @spec INC-177 (docs/BACKLOG.md), docs/SPEC-test-harness.md §3.9 : le seed écrit dans la base que mesure une campagne.
# shellcheck source=scripts/lib/campagne.sh
source "$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)/scripts/lib/campagne.sh"
campagne_garde seed || exit $?

env_validate
env_require_profile dev

KONG_HTTP_PORT=$(env_get "$ENV_FILE" KONG_HTTP_PORT)
SERVICE_ROLE_KEY=$(env_get "$ENV_FILE" SERVICE_ROLE_KEY)
ANON_KEY=$(env_get "$ENV_FILE" ANON_KEY)
API="http://127.0.0.1:${KONG_HTTP_PORT}"

command -v curl >/dev/null 2>&1 || die "curl est introuvable : le seed passe par l'API."
command -v jq   >/dev/null 2>&1 || die "jq est introuvable : le seed lit des réponses JSON."

# La pile doit tourner. Sans elle le seed ne peut qu'échouer, et il doit le dire plutôt que
# réussir à moitié (docs/SPEC-seed.md §5).
# `CRM-092` T4 : l'API REST, et non plus GoTrue, qui quitte la pile en T6.
if ! curl -sf -o /dev/null "$API/rest/v1/" \
	-H "apikey: $SERVICE_ROLE_KEY" -H "Authorization: Bearer $SERVICE_ROLE_KEY"; then
	die "l'API ne répond pas sur $API. Lancez ./runDev.sh, puis relancez le seed."
fi

# --- Le simulateur des pastilles, AVANT TOUT MAIL — INC-364, CRM-141 (docs/SPEC-seed.md §46 révisé) ---------------------
# @spec CRM-141 (docs/BACKLOG.md), correctif INC-364 — le secret de développement `p2enjoy-labels-simulator` fait porter
#       `x-ai-simulator: labels` à l'appel de `pg_cron` (migration `0184`, `app.labels_wake`). Il est posé ICI,
#       en tête : chaque mail reçu entre dans la file des pastilles dès sa relève (§2.19), et la tâche tourne chaque minute.
#       Posé plus tard (au §46, jusqu'au 2026-11-21), il laissait les premières passes viser le serveur réel de
#       `OLLAMA_HOST`, deux minutes chacune, et les autres appels à `ia` échouaient à 10 s (docs/INCONSISTENCY_REPORT.md
#       INC-364). La clé de `.env` n'est jamais lue ni touchée ici.
docker exec -i "$(conteneur db)" psql -U postgres -d postgres -qtA -v ON_ERROR_STOP=1 -c "do \$\$ begin
	if not exists (select 1 from vault.secrets where name = 'p2enjoy-labels-simulator') then
		perform vault.create_secret('labels', 'p2enjoy-labels-simulator',
			'Développement seulement : la passe des pastilles vise le simulateur (CRM-141, docs/SPEC-mail-subsystem.md §31.5)');
	end if;
end \$\$;" >/dev/null || die "le secret du simulateur des pastilles n'a pas pu être posé : la migration 0184 est-elle appliquée ?"
[ "$(docker exec -i "$(conteneur db)" psql -U postgres -d postgres -qtA -c \
	"select decrypted_secret from vault.decrypted_secrets where name = 'p2enjoy-labels-simulator'")" = labels ] \
	|| die "le secret du simulateur des pastilles ne vaut pas « labels » : la passe viserait le serveur réel (INC-364)."

# --- Contrat du seed — docs/SPEC-seed.md §2 ----------------------------------------------------
# Toute valeur ci-dessous est le contrat opposable au code. Elle ne se déduit d'aucune exécution :
# elle est écrite ici et dans `docs/SPEC-seed.md`, et `scripts/verify-seed.sh` la vérifie.

WS_ID='5eed0000-0000-4000-8000-000000000001'
WS_NAME='P2Enjoy SAS'
WS_SLUG='p2enjoy'
WS_DOMAIN='crm.p2enjoy.test'

# Le mot de passe des comptes n'est plus une donnée du seed (`CRM-092` T4) : le CRM n'en connaît
# aucun. Les comptes sont ceux du realm de développement (`keycloak/realm-lelabs.json`), et
# `scripts/lib/sso.sh` porte le mot de passe publié que leur connexion emploie (§2.3).

# id | email | nom affiché | avatar même origine | rôle de workspace
COMPTES=(
	'5eed0000-0000-4000-8000-000000000011|admin@p2enjoy.test|Camille Aubert|/avatars/camille-aubert.svg|admin'
	'5eed0000-0000-4000-8000-000000000012|bizdev@p2enjoy.test|Driss Lemoine|/avatars/driss-lemoine.svg|business_developer'
	'5eed0000-0000-4000-8000-000000000013|viewer@p2enjoy.test|Farida Nowak|/avatars/farida-nowak.svg|viewer'
)

# Tracks du workspace — docs/SPEC-tracks.md §8.
#
# Le quatrième est **archivé** : sans lui, l'état « archivé » serait documenté sans être
# démontrable, ce que `CLAUDE.md` §8 refuse (« couvrir les principaux états »). Les couleurs
# emploient quatre des cinq jetons du design system ; `danger` reste libre, aucune activité ne se
# décrivant honnêtement comme « en danger » par défaut.
#
# `position` est écrite explicitement plutôt que laissée au trigger : le seed est un **contrat**
# opposable, et un ordre attribué par un effet de bord ne serait pas reproductible si l'ordre des
# insertions changeait. Le trigger reste éprouvé par la suite pgTAP et par les scénarios d'API.
#
# LE CINQUIÈME EST EN CORBEILLE, ET SON ÉTAT N'EST PAS DÉCLARÉ ICI — `CRM-077`, docs/SPEC-seed.md
# §10. Il naît **actif** comme les trois premiers, et la section 8 septies l'y met par un geste
# réel. Déclarer `deleted_at` dans cette charge le ferait naître en corbeille avec un `deleted_by`
# NUL — la clé de service ne porte aucune revendication `sub` —, et le trigger de la migration 37
# figerait ensuite ce nul pour toujours. Son icône est `folder`, prise au catalogue de
# `webapp/src/app/presentation-tracks.ts` : un nom hors catalogue tomberait sur le repli et le seed
# démontrerait le repli au lieu du track. Sa couleur reste `neutral` et n'inaugure pas `danger` :
# une activité retirée n'est pas une activité en danger, et la corbeille est réversible.
#
# id | slug | nom | couleur | icône | position | date d'archivage (ou « - »)
TRACKS=(
	'5eed0000-0000-4000-8000-000000000021|conseil-ia|Conseil & IA|brand|sparkles|1|-'
	'5eed0000-0000-4000-8000-000000000022|studio-web|Studio web|success|layout-dashboard|2|-'
	'5eed0000-0000-4000-8000-000000000023|formation|Formation|accent|graduation-cap|3|-'
	'5eed0000-0000-4000-8000-000000000024|pipeline-2024|Pipeline 2024|neutral|archive|4|2026-01-15T09:00:00Z'
	'5eed0000-0000-4000-8000-000000000025|legacy-2023|Legacy 2023|neutral|folder|5|-'
)

# Channels des tracks actifs, et deux sous le track en corbeille — docs/SPEC-channels.md §8.
#
# Trois tracks actifs sur quatre en portent ; `formation` n'en porte qu'**un**, ce qui donne une
# barre à un seul onglet — un cas d'affichage réel, distinct de la barre vide. Le track archivé
# `pipeline-2024` n'en porte **aucun** : un track masqué n'a pas à démontrer une barre d'onglets.
#
# `appels-offres` est **archivé**, pour que l'état le soit aussi côté channels et non seulement
# documenté (`CLAUDE.md` §8).
#
# `workflow_id` est **obligatoire** depuis `CRM-033` (INC-029 soldée) : les six channels naissent
# rattachés au workflow par défaut, dont la ligne est créée en section 3 bis. `prospection` est
# ensuite rattaché à la copie de portée `track` en section 7 — elle dérive du workflow global et ne
# peut donc pas le précéder (docs/SPEC-workflow-engine.md §4.12.7).
#
# `position` est écrite explicitement, pour le même motif que les tracks : un ordre attribué par
# effet de bord ne serait pas reproductible si l'ordre des insertions changeait.
#
# LES DEUX DERNIERS SONT SOUS LE TRACK EN CORBEILLE — `CRM-077`, docs/SPEC-seed.md §10. Ils
# démontrent les DEUX situations que le §3.3 de `docs/SPEC-corbeille.md` distingue, et qu'aucune
# donnée ne séparait :
#
#   * `dossiers-2023` reste ACTIF et ne porte AUCUN `deleted_at`. C'est le point le plus facile à
#     manquer en relisant la base : en colonne, ce channel est parfaitement vivant. Il est
#     injoignable parce que son track ne se résout plus (troisième tranche, webapp/src/lib/tracks.ts),
#     et c'est précisément ce qui garde la restauration NON AMBIGUË — restaurer le track le rend,
#     sans que quiconque ait eu à distinguer les enfants emportés de ceux déjà retirés ;
#   * `annexes-2023` est lui-même EN CORBEILLE, de sorte que sa restauration rend
#     `parent_en_corbeille` (garde de la migration 38). Son état n'est pas déclaré ici, pour le
#     motif du §10.2 : la section 8 septies l'y met par un geste réel.
#
# Un seul des deux aurait laissé croire que « enfant d'un parent en corbeille » est un état unique.
#
# id | track | slug | nom | position | date d'archivage (ou « - »)
CHANNELS=(
	'5eed0000-0000-4000-8000-000000000031|5eed0000-0000-4000-8000-000000000021|prospection|Prospection|1|-'
	'5eed0000-0000-4000-8000-000000000032|5eed0000-0000-4000-8000-000000000021|grands-comptes|Grands comptes|2|-'
	"5eed0000-0000-4000-8000-000000000033|5eed0000-0000-4000-8000-000000000021|appels-offres|Appels d'offres|3|2026-02-01T09:00:00Z"
	'5eed0000-0000-4000-8000-000000000034|5eed0000-0000-4000-8000-000000000022|refonte|Refonte de site|1|-'
	'5eed0000-0000-4000-8000-000000000035|5eed0000-0000-4000-8000-000000000022|maintenance|Maintenance|2|-'
	'5eed0000-0000-4000-8000-000000000036|5eed0000-0000-4000-8000-000000000023|inter-entreprises|Inter-entreprises|1|-'
	'5eed0000-0000-4000-8000-000000000037|5eed0000-0000-4000-8000-000000000025|dossiers-2023|Dossiers 2023|1|-'
	'5eed0000-0000-4000-8000-000000000038|5eed0000-0000-4000-8000-000000000025|annexes-2023|Annexes 2023|2|-'
)

# Couleur des channels — `CRM-116`, docs/SPEC-seed.md §2.6, docs/DESIGN_SYSTEM.md §5.68 (décision 729).
#
# Les cinq jetons sont démontrés, dont le défaut : `maintenance` reste `neutral`, et les deux channels sous le track en
# corbeille aussi, faute de rien à démontrer. La couleur est TOUJOURS envoyée — déclarée ou `neutral` — pour que le
# rejeu converge, comme la description.
declare -A COULEURS_CHANNELS=(
	[5eed0000-0000-4000-8000-000000000031]=brand
	[5eed0000-0000-4000-8000-000000000032]=success
	[5eed0000-0000-4000-8000-000000000033]=danger
	[5eed0000-0000-4000-8000-000000000034]=accent
	[5eed0000-0000-4000-8000-000000000036]=success
)

# Droits fins par track et par channel — docs/SPEC-seed.md §2.11, docs/SPEC-permissions-rls.md §2.2.
#
# Quatre lignes, choisies pour que **chacune des quatre situations** de la matrice du §2.2 soit
# exercée par une donnée réelle, et non seulement décrite. Elles ne sont posées qu'à partir de
# `CRM-012`, l'unité qui les rend opposables : avant elle, elles auraient donné à croire à une
# restriction qui n'existait pas.
#
# La quatrième — un `none` sur l'administratrice — mérite son motif : sans elle, « un administrateur
# n'est jamais restreint » resterait démontré par la seule suite pgTAP, sur une ligne créée puis
# détruite. Avec elle, la démonstration est **permanente** et opposable.
#
# Aucune ligne ne vise un track ou un channel **archivé** : les deux causes de refus s'y
# confondraient, et l'assertion ne prouverait plus laquelle agit.
#
# table | cible | compte | access
# Descriptions des tracks, des channels et des affaires — `CRM-105`, docs/SPEC-seed.md §20.
#
# L'infobulle de description (docs/DESIGN_SYSTEM.md §5.58) n'est démontrable que si des objets en portent
# une, et sa branche contraire — l'élément rendu comme avant — que si d'autres n'en portent pas. Les objets
# absents de ce tableau envoient `description: null` : un rejeu ramène la colonne au contrat (§20.3).
#
# CE QUI N'Y EST PAS EST VOULU (§20.1) : `…0c1` et `…0c3`, que les preuves d'API supposent nulles ; `…d001`,
# dont la preuve du titre long lit le `title` du lien, que l'infobulle remplacerait. Aucune description
# d'affaire ne contient un terme des preuves de recherche — `cards.search_tsv` les indexe.
#
# Les retours à la ligne sont écrits `\n` et rendus par `printf '%b'` : la description de `…0c2` en porte un,
# celle de `…d002` sépare trois paragraphes — la donnée longue de l'infobulle.
declare -A DESCRIPTIONS=(
	[5eed0000-0000-4000-8000-000000000021]="Missions de conseil et de mise en œuvre de l'intelligence artificielle : diagnostic, prototype, déploiement."
	[5eed0000-0000-4000-8000-000000000022]="Conception, développement et maintenance de sites et d'applications web."
	[5eed0000-0000-4000-8000-000000000031]="Premiers contacts et pistes à qualifier avant toute proposition chiffrée."
	[5eed0000-0000-4000-8000-000000000032]="Clients stratégiques suivis par un interlocuteur dédié, sur des cycles de décision longs."
	[5eed0000-0000-4000-8000-000000000035]="Contrats récurrents de support et d'évolution des applications livrées."
	[5eed0000-0000-4000-8000-0000000000c2]="Bascule de l'ancien progiciel de gestion vers la nouvelle plateforme comptable.\nDécision attendue de la direction financière avant la clôture de l'exercice."
	[5eed0000-0000-4000-8000-0000000000cd]="Entrepôt de données et tableaux de bord pour les équipes commerciales."
	[5eed0000-0000-4000-8000-00000000d002]="Reconduction de la tierce maintenance applicative du dossier patient informatisé et du portail de prise de rendez-vous.\n\nPérimètre demandé par la clinique : correctifs sous quarante-huit heures ouvrées, deux montées de version par an, accompagnement des équipes soignantes lors des mises en production, et un comité de suivi trimestriel avec la direction des systèmes d'information.\n\nPoints ouverts : le volume d'heures inclus, la reprise des tickets en cours chez le prestataire sortant, et la clause de réversibilité en fin de contrat."
)

# La description déclarée d'un objet, en JSON : une chaîne, ou `null` s'il n'en déclare aucune.
description_json() {
	local texte="${DESCRIPTIONS[$1]:-}"
	if [ -z "$texte" ]; then printf 'null'; return; fi
	jq -nc --arg v "$(printf '%b' "$texte")" '$v'
}

DROITS_FINS=(
	'track_members|5eed0000-0000-4000-8000-000000000021|5eed0000-0000-4000-8000-000000000013|none'
	'channel_members|5eed0000-0000-4000-8000-000000000031|5eed0000-0000-4000-8000-000000000013|member'
	'channel_members|5eed0000-0000-4000-8000-000000000035|5eed0000-0000-4000-8000-000000000012|viewer'
	'track_members|5eed0000-0000-4000-8000-000000000021|5eed0000-0000-4000-8000-000000000011|none'
)

# Catalogue de nœuds du workspace — docs/SPEC-workflow-engine.md §2.9.
#
# Les sept nœuds du tableau de la spécification, plus **un huitième archivé** : sans lui, l'état
# « archivé » du catalogue serait documenté sans être démontrable, ce que `CLAUDE.md` §8 refuse.
# C'est le même choix qu'un track archivé pour `CRM-020` et un channel archivé pour `CRM-021`.
#
# Les couleurs emploient les **cinq** jetons du design system : les deux nœuds terminaux prennent
# `success` et `danger`, dont c'est exactement le sens (`docs/DESIGN_SYSTEM.md` §1), `relance` prend
# `accent`, et `prospection` reste `neutral` — un début d'affaire ne porte aucun jugement.
#
# Le seuil de relance est **nul** pour les deux nœuds terminaux : une affaire livrée ou perdue
# n'est pas en retard. La contrainte de la migration refuserait un zéro, qui signalerait toute card
# dès son arrivée.
#
# `position` est écrite explicitement, pour le même motif que les tracks et les channels : un ordre
# attribué par effet de bord ne serait pas reproductible si l'ordre des insertions changeait. Le
# trigger reste éprouvé par la suite pgTAP et par les scénarios d'API.
#
# id | clé | libellé | type | couleur | probabilité (ou « - ») | seuil en jours (ou « - ») |
#    position | date d'archivage (ou « - »)
NOEUDS=(
	'5eed0000-0000-4000-8000-000000000041|prospection|Prospection|open|neutral|10|14|1|-'
	'5eed0000-0000-4000-8000-000000000042|relance|Relance|open|accent|20|7|2|-'
	'5eed0000-0000-4000-8000-000000000043|negociation|Négociation|open|brand|50|10|3|-'
	'5eed0000-0000-4000-8000-000000000044|signature|Signature|open|brand|90|7|4|-'
	'5eed0000-0000-4000-8000-000000000045|realisation|Réalisation|open|success|100|30|5|-'
	'5eed0000-0000-4000-8000-000000000046|livre|Livré|won|success|100|-|6|-'
	'5eed0000-0000-4000-8000-000000000047|perdu|Perdu|lost|danger|0|-|7|-'
	'5eed0000-0000-4000-8000-000000000048|qualification|Qualification|open|neutral|5|21|8|2026-03-01T09:00:00Z'
)

# Workflow par défaut du workspace — docs/SPEC-workflow-engine.md §3.9.
#
# Un seul workflow, `global`, par défaut du workspace. Sept étapes, une par nœud **actif** du
# catalogue : le nœud archivé `qualification` reste hors du workflow, un vocabulaire retiré ne
# s'instanciant pas.
#
# Trois surcharges, sur les TROIS colonnes surchargeables, sans quoi la faculté de surcharger serait
# documentée sans être démontrable (`CLAUDE.md` §8) : `negociation` raccourcit son seuil de relance
# ET relève sa probabilité, `realisation` change son libellé. Une surcharge absente vaut « prendre
# la valeur du catalogue », jamais zéro — elle est donc envoyée **null** et non omise, pour qu'un
# rejeu convergent efface une valeur posée à la main.
#
# LA SURCHARGE DE PROBABILITÉ EST POSÉE PAR `CRM-066` TRANCHE 2 c (docs/SPEC-analytique.md §9), et
# sa valeur n'est pas libre. Le catalogue donne 50 % à `negociation` ; l'étape porte **65 %** et
# l'affaire « Reprise du dossier Marchand » **30 %** (section 8 terdecies). Les trois niveaux
# rendent donc trois nombres DISTINCTS, et l'encadrement 30 < 50 < 65 est délibéré : une résolution
# écrite à l'envers rendrait 50, un `greatest` rendrait 65, un `least` rendrait 50 sur les huit
# autres affaires du nœud. Seul « le plus spécifique gagne » rend 30 ici et 65 ailleurs.
#
# ELLE EST POSÉE ICI, DANS LE CONTRAT DES ÉTAPES, ET NON PAR UN `PATCH` ULTÉRIEUR : la copie du
# workflow vers le track (section 7) recopie `probability_override`, et la version publiée
# (section 8 undecies) photographie la composition. Une surcharge écrite après elles ferait diverger
# un seed rejoué d'un seed appliqué à froid — la copie et la version porteraient l'ancienne valeur.
#
# `position` est écrite explicitement, pour le même motif que les tracks, les channels et les
# nœuds : un ordre attribué par effet de bord ne serait pas reproductible si l'ordre des insertions
# changeait. Le trigger reste éprouvé par la suite pgTAP et par les scénarios d'API.
WF_ID=5eed0000-0000-4000-8000-000000000051
WF_NOM='Cycle commercial standard'

# Copie du workflow par défaut vers le track « Conseil & IA » — docs/SPEC-workflow-engine.md §4.10.
#
# Le contrat porte ici le **track**, le **nom** et la **source**, mais **pas l'identifiant** de la
# copie : il est frappé par la fonction, et c'est voulu. `CLAUDE.md` §8 exige qu'une donnée de
# démonstration naisse du mécanisme réel ; imposer un identifiant supposerait un paramètre de plus
# sur `copy_workflow_to_track`, ajouté pour le seul confort du seed. La copie se retrouve donc par
# sa source et son track, ce que font les preuves (docs/SPEC-seed.md §2.9).
WF_COPIE_TRACK=5eed0000-0000-4000-8000-000000000021
WF_COPIE_NOM='Cycle commercial — Conseil IA'
# Le channel qui suit la copie, et non le workflow global — docs/SPEC-workflow-engine.md §4.12.7.
# `prospection` appartient au track « Conseil & IA », celui-là même que la copie porte : c'est le cas
# **accepté** le plus intéressant de la règle de `CRM-033`, et il doit être démontrable.
WF_COPIE_CHANNEL=5eed0000-0000-4000-8000-000000000031

# id | nœud | position | initiale (oui/non) | libellé surchargé (ou « - ») | probabilité (ou « - »)
#    | seuil surchargé (ou « - »)
ETAPES=(
	'5eed0000-0000-4000-8000-000000000061|5eed0000-0000-4000-8000-000000000041|1|oui|-|-|-'
	'5eed0000-0000-4000-8000-000000000062|5eed0000-0000-4000-8000-000000000042|2|non|-|-|-'
	'5eed0000-0000-4000-8000-000000000063|5eed0000-0000-4000-8000-000000000043|3|non|-|65|5'
	'5eed0000-0000-4000-8000-000000000064|5eed0000-0000-4000-8000-000000000044|4|non|-|-|-'
	'5eed0000-0000-4000-8000-000000000065|5eed0000-0000-4000-8000-000000000045|5|non|Réalisation en cours|-|-'
	'5eed0000-0000-4000-8000-000000000066|5eed0000-0000-4000-8000-000000000046|6|non|-|-|-'
	'5eed0000-0000-4000-8000-000000000067|5eed0000-0000-4000-8000-000000000047|7|non|-|-|-'
)

# Onze transitions, exactement celles du graphe de docs/SPEC-workflow-engine.md §3.9 : la
# progression linéaire, le retour Négociation → Relance, et le passage vers Perdu depuis les **cinq**
# étapes non terminales.
#
# **`Réalisation en cours → Perdu` EST déclarée depuis la décision 259** (INC-003, close). Elle ne
# l'était pas : le graphe d'origine recopiait une **énumération d'exemples** du responsable comme
# s'il s'agissait du graphe complet, et laissait une affaire signée puis abandonnée en cours de
# réalisation sans aucun chemin vers Perdu — un cul-de-sac à l'endroit exact où une affaire échoue.
#
# Le graphe a été **relu en entier** à cette occasion, et la règle tenue est : toute étape a au
# moins une sortie, ou son absence de sortie est justifiée. Deux étapes n'en ont pas, et les deux
# sont justifiées — `Livré` porte l'issue `won`, `Perdu` l'issue `lost` : ce sont les deux fins du
# cycle, et une transition sortante y contredirait la notion même d'issue.
#
# Les cinq transitions vers Perdu **exigent un commentaire** : une affaire perdue sans motif n'est
# exploitable par aucune analyse, et c'est la seule transition du graphe dont la raison ne se déduit
# pas de l'étape d'arrivée. Choix pris faute d'énoncé d'origine, nommé au §3.9 et renversable ici
# même (docs/JOURNAL.md, décision 75).
#
# id | étape de départ | étape d'arrivée | libellé | commentaire exigé (oui/non)
# La sixième colonne porte l'identifiant du champ à lier **après** la création de `form_fields`.
# Elle n'est plus envoyée dans `workflow_transitions` depuis `CRM-018`. « Démarrer la réalisation »
# exige `lien-proposition` : c'est la SEULE donnée du seed qui exerce le second membre de l'union
# de docs/SPEC-form-composer.md §3.5, celui porté par l'arête et non par l'étape.
TRANSITIONS=(
	'5eed0000-0000-4000-8000-000000000071|5eed0000-0000-4000-8000-000000000061|5eed0000-0000-4000-8000-000000000062|Relancer|non|-'
	'5eed0000-0000-4000-8000-000000000072|5eed0000-0000-4000-8000-000000000062|5eed0000-0000-4000-8000-000000000063|Engager la négociation|non|-'
	'5eed0000-0000-4000-8000-000000000073|5eed0000-0000-4000-8000-000000000063|5eed0000-0000-4000-8000-000000000064|Passer en signature|non|-'
	'5eed0000-0000-4000-8000-000000000074|5eed0000-0000-4000-8000-000000000064|5eed0000-0000-4000-8000-000000000065|Démarrer la réalisation|non|5eed0000-0000-4000-8000-000000000086'
	'5eed0000-0000-4000-8000-000000000075|5eed0000-0000-4000-8000-000000000065|5eed0000-0000-4000-8000-000000000066|Marquer comme livré|non|-'
	'5eed0000-0000-4000-8000-000000000076|5eed0000-0000-4000-8000-000000000063|5eed0000-0000-4000-8000-000000000062|Revenir en relance|non|-'
	'5eed0000-0000-4000-8000-000000000077|5eed0000-0000-4000-8000-000000000061|5eed0000-0000-4000-8000-000000000067|Marquer perdu|oui|-'
	'5eed0000-0000-4000-8000-000000000078|5eed0000-0000-4000-8000-000000000062|5eed0000-0000-4000-8000-000000000067|Marquer perdu|oui|-'
	'5eed0000-0000-4000-8000-000000000079|5eed0000-0000-4000-8000-000000000063|5eed0000-0000-4000-8000-000000000067|Marquer perdu|oui|-'
	'5eed0000-0000-4000-8000-00000000007a|5eed0000-0000-4000-8000-000000000064|5eed0000-0000-4000-8000-000000000067|Marquer perdu|oui|-'
	'5eed0000-0000-4000-8000-00000000007b|5eed0000-0000-4000-8000-000000000065|5eed0000-0000-4000-8000-000000000067|Marquer perdu|oui|-'
)

# Champs de formulaire du workflow par défaut — docs/SPEC-form-composer.md §2.9,
# docs/SPEC-seed.md §2.10.
#
# NEUF champs, dont **un archivé** : sans lui, l'état « archivé » serait documenté sans être
# démontrable côté formulaire, ce que `CLAUDE.md` §8 refuse. C'est le même choix qu'un track, un
# channel et un nœud archivés avant lui, et il démontre en outre qu'un champ archivé **garde sa clé
# réservée** (décision 96).
#
# SEPT ÉTAIENT SEEDÉS JUSQU'À LA SOUS-TRANCHE 4d DE `CRM-060`. Les deux derniers — `contact` et
# `user` — arrivent avec l'écran qui les montre, et c'est la décision écrite au §9.6 de
# `docs/SPEC-contacts.md` : ces deux types n'avaient aucun contrôle avant les sélecteurs du §13, et
# une donnée de démonstration qu'aucun écran ne rend ne démontre rien. Elle déplace en revanche onze
# preuves qui comparaient ce nombre — révisées dans le même changement, motif écrit (§13.6).
#
# NEUF types distincts sont couverts, et ce n'est pas un hasard : `money` et `select` sont les deux
# seuls dont la base **exige** des options (décision 94) ; `contact` et `user` sont les deux seuls
# que le validateur **RÉSOUT** vers une autre table depuis la migration `0047` (tranche 3). Sans eux
# ici, ces quatre contraintes seraient documentées sans être démontrables.
#
# Ce commentaire annonçait « six types distincts » alors que les sept champs en couvraient **sept** —
# `money`, `select`, `date`, `textarea`, `checkbox`, `url`, `number`. L'écart était antérieur à cette
# sous-tranche et ne portait que sur le commentaire, jamais sur une assertion : `verify-champs-formulaire.sh`
# comptait bien sept. Corrigé ici plutôt que reconduit faux, et consigné (INC-159).
#
# `options` est envoyé pour **tous** les champs, `{}` compris, et non omis : omettre laisserait la
# valeur précédente en place lors d'un rejeu convergent, de sorte qu'un `choices` posé à la main sur
# `motif-perte` y survivrait. Le seed est un contrat opposable ; il doit ramener la ligne à son état
# déclaré, y compris pour effacer.
#
# `position` est écrite explicitement, pour le même motif que les tracks, les channels, les nœuds et
# les étapes : un ordre attribué par effet de bord ne serait pas reproductible si l'ordre des
# insertions changeait. Le trigger reste éprouvé par la suite pgTAP et par les scénarios d'API.
#
# id | clé | libellé | type | position | aide (ou « - ») | date d'archivage (ou « - »)
CHAMPS=(
	'5eed0000-0000-4000-8000-000000000081|budget|Budget estimé|money|1|Montant hors taxes, en euros.|-'
	"5eed0000-0000-4000-8000-000000000082|source|Origine du contact|select|2|-|-"
	'5eed0000-0000-4000-8000-000000000083|date-signature-prevue|Date de signature prévue|date|3|-|-'
	'5eed0000-0000-4000-8000-000000000084|motif-perte|Motif de la perte|textarea|4|Repris tel quel dans l’analyse des affaires perdues.|-'
	'5eed0000-0000-4000-8000-000000000085|decideur-identifie|Décideur identifié|checkbox|5|-|-'
	'5eed0000-0000-4000-8000-000000000086|lien-proposition|Lien vers la proposition|url|6|-|-'
	'5eed0000-0000-4000-8000-000000000087|budget-previsionnel|Budget prévisionnel|number|7|-|2026-03-15T09:00:00Z'
	'5eed0000-0000-4000-8000-000000000088|contact-principal|Contact principal|contact|8|-|-'
	'5eed0000-0000-4000-8000-000000000089|referent-technique|Référent technique|user|9|-|-'
)

# Options des deux champs qui ne peuvent pas s'en passer. Écrites à part parce qu'elles contiennent
# des séparateurs `|` impossibles à loger dans le tableau ci-dessus.
OPTIONS_BUDGET='{"currency": "EUR", "min": 0}'
OPTIONS_SOURCE='{"choices": [
	{"key": "salon",         "label": "Salon"},
	{"key": "recommandation","label": "Recommandation"},
	{"key": "site",          "label": "Site web"},
	{"key": "prospection",   "label": "Prospection directe"}
]}'

# Règles de visibilité — docs/SPEC-form-composer.md §3.1, docs/SPEC-seed.md §2.10.
#
# Quinze règles couvrant les **trois** visibilités. `visible` est écrit **explicitement** deux fois,
# bien qu'il soit la valeur par défaut : sans cela, la valeur `'visible'` de la colonne ne serait
# jamais exercée par aucune donnée, et rien ne distinguerait « déclaré facultatif » de « non
# déclaré ».
#
# QUARANTE ET UN couples champ × étape restent **sans règle** — sept étapes fois HUIT champs actifs,
# moins les quinze règles, qui portent toutes sur un champ actif. C'est ce qui démontre la valeur par
# défaut du §3.1 : une valeur par défaut qu'aucune donnée n'exerce n'est pas démontrée.
#
# Le compte était de vingt-sept avant la sous-tranche 4d de `CRM-060` : les deux champs `contact` et
# `user` sont actifs et ne reçoivent **aucune** règle, précisément pour que la valeur par défaut les
# rende `visible` à toutes les étapes — sans quoi les deux sélecteurs du §13 ne seraient atteignables
# que depuis certaines affaires.
#
# Le champ archivé n'a **aucune** règle : l'archivage ne demande aucun ménage.
#
# champ | étape | visibilité
REGLES=(
	'5eed0000-0000-4000-8000-000000000081|5eed0000-0000-4000-8000-000000000061|hidden'
	'5eed0000-0000-4000-8000-000000000081|5eed0000-0000-4000-8000-000000000063|required'
	'5eed0000-0000-4000-8000-000000000081|5eed0000-0000-4000-8000-000000000064|required'
	'5eed0000-0000-4000-8000-000000000082|5eed0000-0000-4000-8000-000000000061|required'
	'5eed0000-0000-4000-8000-000000000082|5eed0000-0000-4000-8000-000000000062|visible'
	'5eed0000-0000-4000-8000-000000000083|5eed0000-0000-4000-8000-000000000061|hidden'
	'5eed0000-0000-4000-8000-000000000083|5eed0000-0000-4000-8000-000000000064|required'
	'5eed0000-0000-4000-8000-000000000084|5eed0000-0000-4000-8000-000000000061|hidden'
	'5eed0000-0000-4000-8000-000000000084|5eed0000-0000-4000-8000-000000000062|hidden'
	'5eed0000-0000-4000-8000-000000000084|5eed0000-0000-4000-8000-000000000063|hidden'
	'5eed0000-0000-4000-8000-000000000084|5eed0000-0000-4000-8000-000000000064|hidden'
	'5eed0000-0000-4000-8000-000000000084|5eed0000-0000-4000-8000-000000000067|required'
	'5eed0000-0000-4000-8000-000000000085|5eed0000-0000-4000-8000-000000000064|required'
	'5eed0000-0000-4000-8000-000000000086|5eed0000-0000-4000-8000-000000000061|hidden'
	'5eed0000-0000-4000-8000-000000000086|5eed0000-0000-4000-8000-000000000063|visible'
)

# Cards de démonstration — docs/SPEC-cards.md §9, docs/SPEC-seed.md §2.12.
#
# Treize cards sur le workflow **global**, réparties sur cinq channels et quatre tracks, aux
# **sept** étapes du graphe. Chaque état du cycle de vie est représenté par une donnée réelle : onze
# actives, **une archivée**, **une en corbeille**. Sans ces deux dernières, les deux suppressions
# douces de `docs/SPEC-cards.md` §4 seraient documentées sans être démontrables, ce que
# `CLAUDE.md` §8 refuse.
#
# LA TREIZIÈME EST AJOUTÉE PAR LA CINQUIÈME TRANCHE DE `CRM-077` (docs/SPEC-seed.md §10.4 bis), et
# elle n'est pas décorative non plus : `…0cf` vit sous `dossiers-2023`, l'enfant VIVANT d'un track
# EN CORBEILLE. Elle donne son compte non nul à l'énumération du §3.5 de `docs/SPEC-corbeille.md` —
# sans elle, le track `…025` énumérerait un channel et zéro affaire, et la composition des deux
# lignes ne serait démontrée par aucune donnée — et elle est le SEUL cas de garde à deux niveaux du
# seed : son channel est vivant, son track ne l'est pas. Son étape est `negociation` par mesure et
# non par goût : `livre` aurait faussé le préalable de `e2e/api/cards.spec.ts` — « plus aucune card
# ACTIVE » à cette étape une fois `…0cd` archivée —, et `perdu` EXIGE `motif-perte`, si bien que
# l'affaire y serait née avec une fiche incomplète.
#
# LES TROIS DERNIÈRES SONT AJOUTÉES PAR `CRM-046` (docs/SPEC-seed.md §9.3), et aucune n'est
# décorative : elles ferment les trois étapes que `CRM-040` laissait sans card active — MESURÉ le
# 2026-08-06 : `realisation` **0**, `livre` **1 card archivée**, `perdu` **0**. Sur un board de sept
# colonnes, trois étaient vides quel que soit le profil.
#
#   * `…0cc` occupe `realisation`, et porte `lien-proposition` : l'arête « Démarrer la réalisation »
#     l'**exige** par sa liaison, et une card à cette étape sans ce champ décrirait un
#     franchissement que `move_card` aurait refusé ;
#   * `…0cd` occupe `livre` et est **active** : la seule card de cette étape était archivée, donc
#     invisible de tout écran ;
#   * `…0ce` occupe `perdu` — la **branche alternative** du graphe, que rien n'exerçait — et porte
#     `motif-perte`, que son étape exige.
#
# LES CARDS DE `prospection` SONT AILLEURS : elles vivent sur le workflow **dérivé**, et leurs deux
# clés étrangères ne peuvent pas être écrites dans un contrat. Voir `CARDS_DERIVE` ci-dessous.
#
# L'obstruction qui interdisait toute card dans `prospection` jusqu'à `CRM-045` — sections 4 et 7
# repointant le channel, clé composite refusant en `23503` — est levée par **convergence par état**
# (décision 221, §9.2). Le PATCH direct d'un channel peuplé reste refusé ; CRM-019 ferme ensuite
# INC-046 par `change_channel_workflow`, que le seed n'a pas besoin d'appeler sur un état conforme.
#
# `email_local_part` n'est **jamais** envoyé : il est généré par le trigger de la migration 0011 et
# ne doit pas venir du client (docs/SPEC-cards.md §3.4). Il reste donc **stable d'un rejeu à
# l'autre**, la branche `merge-duplicates` ne mettant à jour que les colonnes envoyées.
#
# `position` est écrite explicitement, pour le même motif que les tracks, les channels, les nœuds,
# les étapes et les champs : un ordre attribué par effet de bord ne serait pas reproductible si
# l'ordre des insertions changeait. Le trigger reste éprouvé par la suite pgTAP et par les
# scénarios d'API.
#
# `owner_id`, `amount`, `next_action` et `next_action_at` sont envoyés **null** lorsque le contrat
# dit « - », et non omis : un rejeu convergent doit ramener la ligne à son état déclaré, y compris
# pour effacer une valeur posée à la main.
#
# id | channel | étape | titre | responsable | montant | devise | position | prochaine action | échéance | archivage | corbeille
CARDS=(
	'5eed0000-0000-4000-8000-0000000000c1|5eed0000-0000-4000-8000-000000000032|5eed0000-0000-4000-8000-000000000062|Refonte du site vitrine|5eed0000-0000-4000-8000-000000000012|48000.00|EUR|1|Relancer la DSI après la démo|2026-08-12T09:00:00Z|-|-'
	'5eed0000-0000-4000-8000-0000000000c2|5eed0000-0000-4000-8000-000000000032|5eed0000-0000-4000-8000-000000000062|Migration ERP Sogexia|5eed0000-0000-4000-8000-000000000012|125000.00|EUR|2|Obtenir le cadrage technique|2026-08-20T09:00:00Z|-|-'
	'5eed0000-0000-4000-8000-0000000000c3|5eed0000-0000-4000-8000-000000000032|5eed0000-0000-4000-8000-000000000061|Audit sécurité applicative|5eed0000-0000-4000-8000-000000000011|15500.00|EUR|1|Premier appel de qualification|2026-08-07T14:00:00Z|-|-'
	'5eed0000-0000-4000-8000-0000000000c4|5eed0000-0000-4000-8000-000000000034|5eed0000-0000-4000-8000-000000000063|Refonte intranet Ville de Lyon|5eed0000-0000-4000-8000-000000000012|72000.00|EUR|1|Négocier le lot accessibilité|2026-08-18T10:30:00Z|-|-'
	'5eed0000-0000-4000-8000-0000000000c5|5eed0000-0000-4000-8000-000000000035|5eed0000-0000-4000-8000-000000000061|Support niveau 2 — Atelier Meunier|5eed0000-0000-4000-8000-000000000013|9600.00|EUR|1|Confirmer le périmètre d’astreinte|2026-08-25T09:00:00Z|-|-'
	'5eed0000-0000-4000-8000-0000000000c6|5eed0000-0000-4000-8000-000000000036|5eed0000-0000-4000-8000-000000000061|Piste entrante à qualifier|-|-|EUR|1|-|-|-|-'
	'5eed0000-0000-4000-8000-0000000000c7|5eed0000-0000-4000-8000-000000000036|5eed0000-0000-4000-8000-000000000064|Formation Data & IA — promo 2026|5eed0000-0000-4000-8000-000000000011|28000.00|CHF|2|Faire signer la convention|2026-08-21T09:00:00Z|-|-'
	'5eed0000-0000-4000-8000-0000000000c8|5eed0000-0000-4000-8000-000000000032|5eed0000-0000-4000-8000-000000000066|Contrat cadre 2025|5eed0000-0000-4000-8000-000000000011|96000.00|EUR|1|-|-|2026-03-31T16:00:00Z|-'
	'5eed0000-0000-4000-8000-0000000000c9|5eed0000-0000-4000-8000-000000000032|5eed0000-0000-4000-8000-000000000061|Saisie erronée|5eed0000-0000-4000-8000-000000000011|-|EUR|2|-|-|-|2026-04-02T11:00:00Z'
	'5eed0000-0000-4000-8000-0000000000cc|5eed0000-0000-4000-8000-000000000034|5eed0000-0000-4000-8000-000000000065|Portail adhérents — MGEN Loire|5eed0000-0000-4000-8000-000000000012|64000.00|EUR|1|Recetter le module de cotisations|2026-09-04T09:00:00Z|-|-'
	'5eed0000-0000-4000-8000-0000000000cd|5eed0000-0000-4000-8000-000000000032|5eed0000-0000-4000-8000-000000000066|Socle analytique — Vertuo|5eed0000-0000-4000-8000-000000000011|210000.00|EUR|1|-|-|-|-'
	'5eed0000-0000-4000-8000-0000000000ce|5eed0000-0000-4000-8000-000000000036|5eed0000-0000-4000-8000-000000000067|Cursus DevSecOps — Institut Berthier|5eed0000-0000-4000-8000-000000000012|31000.00|EUR|1|-|-|-|-'
	'5eed0000-0000-4000-8000-0000000000cf|5eed0000-0000-4000-8000-000000000037|5eed0000-0000-4000-8000-000000000063|Reprise du dossier Marchand|5eed0000-0000-4000-8000-000000000012|22000.00|EUR|1|-|-|-|-'
)

# --- Cards de VOLUME et de DONNÉES LONGUES — docs/SPEC-seed.md §9.11, `CRM-046` tranche 2 -------
#
# Vingt-six cards dans le seul channel `maintenance`, qui passe de 1 à VINGT-SEPT cards actives.
#
# CE QU'ELLES FERMENT, ET LE MANQUE EST MESURÉ (§9.11, 2026-08-16, pile réelle) : le titre le plus
# long du seed faisait 36 caractères, la prochaine action la plus longue 34, et le channel le plus
# chargé portait 4 cards actives là où la vue liste pagine à 25 lignes. Les données longues et la
# seconde page de `CRM-042` n'étaient donc démontrables que contre des réponses SUBSTITUÉES.
#
# VINGT-SEPT ET NON VINGT-SIX : à vingt-six, la seconde page ne porterait qu'une ligne, et une page
# d'une ligne ne se distingue pas d'une erreur d'un rang au bord de la plage — le cas même que le
# §12.6 de docs/SPEC-cards.md classe sous le 416. À vingt-sept, la première page est pleine, la
# seconde en porte deux.
#
# `maintenance` ET NON `grands-comptes` (§9.11.1) : un channel de maintenance porte structurellement
# beaucoup d'affaires simultanées, et il est cité par SIX fichiers de preuves contre VINGT-NEUF pour
# `grands-comptes` — charger le second réécrirait les onze captures du board de `CRM-041` et les
# douze de `CRM-042` sans rien démontrer de plus.
#
# QUATRE ÉTAPES SUR SEPT, ET CHAQUE EXCLUSION EST UNE RÈGLE MESURÉE (§9.11.3).
#
#   * `realisation` et `perdu` : la transition `signature → realisation` exige `lien-proposition`,
#     et l'étape `perdu` exige `motif-perte`. Une card posée là sans sa valeur décrirait un
#     franchissement que `move_card` aurait REFUSÉ — la trace fabriquée que CLAUDE.md §8 proscrit.
#     Les deux portent déjà leur card de démonstration, `…0cc` et `…0ce`, avec leurs valeurs ;
#   * `signature` : le seed y démontre, et lui seul, que `previsualiser_exigence` rend ZÉRO affaire
#     « sur place » quand elle en rend plusieurs « à l'entrée » — l'inversion exacte du compte de
#     `Prospection`, qui est le fait justifiant l'écran de prévisualisation
#     (`supabase/tests/0034_previsualisation_exigence.test.sql`, assertions 5 et 6). Y poser du
#     volume effacerait cette démonstration sans rien apporter à celle-ci.
#
# UNE SEULE porte les données longues, `…d001` : titre de 128 caractères, prochaine action de 134 —
# exactement les longueurs que les réponses substituées de `CRM-042` servent aujourd'hui. Son titre
# commence par « A », ce qui la place en PREMIÈRE page du tri par défaut (`title` ascendant) : une
# donnée longue reléguée en seconde page ne serait pas capturable sans un geste de pagination.
#
# `position` tient compte de l'existant : `…0c5` occupe déjà la position 1 de l'étape `prospection`
# dans ce channel, les cards de volume y commencent donc à 2. Les quatre autres étapes sont vides.
#
# Aucune valeur de formulaire, aucun commentaire, aucun événement écrit à la main : elles démontrent
# un VOLUME et une LONGUEUR, pas une règle de formulaire (§9.11.5).
#
# AUCUNE NE CUMULE « SANS RESPONSABLE » ET « SANS MONTANT », et c'est une contrainte MESURÉE, non
# une préférence : `supabase/tests/0012_cards.test.sql` démontre le caractère nullable des deux
# colonnes par l'UNICITÉ d'une telle card dans le seed. `…d004` et `…d015` sont donc sans
# responsable mais AVEC montant — la cellule « Responsable » vide reste démontrée dans le volume,
# et l'assertion de `CRM-040` garde l'objet qu'elle s'était donné.
#
# id | channel | étape | titre | responsable | montant | devise | position | prochaine action | échéance | archivage | corbeille
CARDS_VOLUME=(
	'5eed0000-0000-4000-8000-00000000d001|5eed0000-0000-4000-8000-000000000035|5eed0000-0000-4000-8000-000000000061|Astreinte 24/7 et supervision applicative du portail client de la Ville de Lyon — reconduction sous engagement de niveau garanti|5eed0000-0000-4000-8000-000000000013|142000.00|EUR|2|Consolider le relevé complet des incidents des douze derniers mois et présenter le plan de remédiation au comité de pilotage du client|2026-09-18T09:00:00Z|-|-'
	'5eed0000-0000-4000-8000-00000000d002|5eed0000-0000-4000-8000-000000000035|5eed0000-0000-4000-8000-000000000061|Renouvellement TMA — Clinique Saint-Ambroise|5eed0000-0000-4000-8000-000000000013|18400.00|EUR|3|Chiffrer le lot astreinte|2026-09-02T09:00:00Z|-|-'
	'5eed0000-0000-4000-8000-00000000d003|5eed0000-0000-4000-8000-000000000035|5eed0000-0000-4000-8000-000000000061|Correctifs de sécurité — extranet Perrin|5eed0000-0000-4000-8000-000000000012|7200.00|EUR|4|Planifier la fenêtre de mise en production|2026-08-29T14:00:00Z|-|-'
	'5eed0000-0000-4000-8000-00000000d004|5eed0000-0000-4000-8000-000000000035|5eed0000-0000-4000-8000-000000000061|Supervision applicative — Groupe Vallier|-|5400.00|EUR|5|-|-|-|-'
	'5eed0000-0000-4000-8000-00000000d005|5eed0000-0000-4000-8000-000000000035|5eed0000-0000-4000-8000-000000000061|Maintenance évolutive — boutique Havas Nord|5eed0000-0000-4000-8000-000000000011|11900.00|EUR|6|Recueillir les besoins de la saison 2027|2026-10-06T10:00:00Z|-|-'
	'5eed0000-0000-4000-8000-00000000d006|5eed0000-0000-4000-8000-000000000035|5eed0000-0000-4000-8000-000000000061|Reprise de dette technique — API Sogexia|5eed0000-0000-4000-8000-000000000012|26500.00|EUR|7|Cadrer le périmètre avec l’architecte|2026-09-24T09:30:00Z|-|-'
	'5eed0000-0000-4000-8000-00000000d007|5eed0000-0000-4000-8000-000000000035|5eed0000-0000-4000-8000-000000000062|Contrat TMA 2026 — Mairie de Vaulx|5eed0000-0000-4000-8000-000000000013|33000.00|EUR|1|Relancer le service juridique|2026-09-08T09:00:00Z|-|-'
	'5eed0000-0000-4000-8000-00000000d008|5eed0000-0000-4000-8000-000000000035|5eed0000-0000-4000-8000-000000000062|Hébergement infogéré — Éditions Bertrand|5eed0000-0000-4000-8000-000000000011|21750.00|EUR|2|Obtenir la validation budgétaire|2026-08-24T11:00:00Z|-|-'
	'5eed0000-0000-4000-8000-00000000d009|5eed0000-0000-4000-8000-000000000035|5eed0000-0000-4000-8000-000000000062|Sauvegardes externalisées — Cabinet Lorris|5eed0000-0000-4000-8000-000000000012|9400.00|EUR|3|-|-|-|-'
	'5eed0000-0000-4000-8000-00000000d010|5eed0000-0000-4000-8000-000000000035|5eed0000-0000-4000-8000-000000000062|Mise à niveau PHP — intranet Duchamp|5eed0000-0000-4000-8000-000000000013|13600.00|EUR|4|Confirmer la date de gel des développements|2026-09-30T09:00:00Z|-|-'
	'5eed0000-0000-4000-8000-00000000d011|5eed0000-0000-4000-8000-000000000035|5eed0000-0000-4000-8000-000000000062|Support de niveau 3 — plateforme Nordis|5eed0000-0000-4000-8000-000000000011|47000.00|CHF|5|Arbitrer le volume d’heures mensuel|2026-10-13T08:30:00Z|-|-'
	'5eed0000-0000-4000-8000-00000000d012|5eed0000-0000-4000-8000-000000000035|5eed0000-0000-4000-8000-000000000063|Refonte du monitoring — Vertuo|5eed0000-0000-4000-8000-000000000012|38900.00|EUR|1|Négocier la reprise de l’outillage existant|2026-09-11T15:00:00Z|-|-'
	'5eed0000-0000-4000-8000-00000000d013|5eed0000-0000-4000-8000-000000000035|5eed0000-0000-4000-8000-000000000063|Astreinte week-end — Transports Béranger|5eed0000-0000-4000-8000-000000000013|16250.00|EUR|2|Ajuster la grille de pénalités|2026-09-19T09:00:00Z|-|-'
	'5eed0000-0000-4000-8000-00000000d014|5eed0000-0000-4000-8000-000000000035|5eed0000-0000-4000-8000-000000000063|Migration base de données — MGEN Loire|5eed0000-0000-4000-8000-000000000011|54000.00|EUR|3|Trancher la fenêtre de bascule|2026-10-02T07:00:00Z|-|-'
	'5eed0000-0000-4000-8000-00000000d015|5eed0000-0000-4000-8000-000000000035|5eed0000-0000-4000-8000-000000000063|Audit de performance — portail Meunier|-|8300.00|EUR|4|-|-|-|-'
	'5eed0000-0000-4000-8000-00000000d016|5eed0000-0000-4000-8000-000000000035|5eed0000-0000-4000-8000-000000000063|Plan de reprise d’activité — Institut Berthier|5eed0000-0000-4000-8000-000000000012|61500.00|EUR|5|Faire valider le RTO par la direction|2026-10-20T10:00:00Z|-|-'
	'5eed0000-0000-4000-8000-00000000d017|5eed0000-0000-4000-8000-000000000035|5eed0000-0000-4000-8000-000000000062|TMA annuelle — Fédération sportive du Rhône|5eed0000-0000-4000-8000-000000000013|24800.00|EUR|6|Faire signer l’avenant de reconduction|2026-09-05T09:00:00Z|-|-'
	'5eed0000-0000-4000-8000-00000000d018|5eed0000-0000-4000-8000-000000000035|5eed0000-0000-4000-8000-000000000063|Veille de vulnérabilités — Atelier Meunier|5eed0000-0000-4000-8000-000000000011|6900.00|EUR|6|Recueillir la signature électronique|2026-09-12T09:00:00Z|-|-'
	'5eed0000-0000-4000-8000-00000000d019|5eed0000-0000-4000-8000-000000000035|5eed0000-0000-4000-8000-000000000066|Optimisation du cache — site Havas Nord|5eed0000-0000-4000-8000-000000000012|12300.00|EUR|6|-|-|-|-'
	'5eed0000-0000-4000-8000-00000000d020|5eed0000-0000-4000-8000-000000000035|5eed0000-0000-4000-8000-000000000061|Reprise du parc de tests — Groupe Vallier|5eed0000-0000-4000-8000-000000000013|19700.00|EUR|8|Confirmer le périmètre de la recette|2026-09-26T14:00:00Z|-|-'
	'5eed0000-0000-4000-8000-00000000d021|5eed0000-0000-4000-8000-000000000035|5eed0000-0000-4000-8000-000000000062|Maintenance corrective — application Lorris|5eed0000-0000-4000-8000-000000000011|8800.00|EUR|7|Obtenir le bon de commande|2026-10-09T09:00:00Z|-|-'
	'5eed0000-0000-4000-8000-00000000d022|5eed0000-0000-4000-8000-000000000035|5eed0000-0000-4000-8000-000000000066|Correctif majeur livré — extranet Sogexia|5eed0000-0000-4000-8000-000000000012|15400.00|EUR|1|-|-|-|-'
	'5eed0000-0000-4000-8000-00000000d023|5eed0000-0000-4000-8000-000000000035|5eed0000-0000-4000-8000-000000000066|Montée de version livrée — portail de Vaulx|5eed0000-0000-4000-8000-000000000013|29600.00|EUR|2|-|-|-|-'
	'5eed0000-0000-4000-8000-00000000d024|5eed0000-0000-4000-8000-000000000035|5eed0000-0000-4000-8000-000000000066|Reprise d’incident livrée — Saint-Ambroise|5eed0000-0000-4000-8000-000000000011|4200.00|EUR|3|-|-|-|-'
	'5eed0000-0000-4000-8000-00000000d025|5eed0000-0000-4000-8000-000000000035|5eed0000-0000-4000-8000-000000000066|Automatisation des sauvegardes — Duchamp|5eed0000-0000-4000-8000-000000000012|17100.00|EUR|4|-|-|-|-'
	'5eed0000-0000-4000-8000-00000000d026|5eed0000-0000-4000-8000-000000000035|5eed0000-0000-4000-8000-000000000066|Tableau de bord de supervision livré — Nordis|5eed0000-0000-4000-8000-000000000013|22400.00|EUR|5|-|-|-|-'
)

# Cards du workflow DÉRIVÉ — docs/SPEC-seed.md §9.3 et §9.4, ajoutées par `CRM-046`.
#
# Elles vivent dans `prospection`, seul channel rattaché à la copie de portée `track`. Sans elles,
# le workflow dérivé est seedé, rattaché, et **rien ne l'exerce** : ses sept étapes portent zéro
# card, et la route `/tracks/conseil-ia/prospection` rend un board sans une seule colonne peuplée —
# l'écran vide que l'énoncé de `CRM-046` proscrit (§9.1, mesuré).
#
# ELLES NE PEUVENT PAS PORTER LEUR WORKFLOW NI LEUR ÉTAPE DANS CE CONTRAT, et ce n'est pas un
# relâchement du §4 : `copy_workflow_to_track` frappe la copie et ses sept étapes avec
# `gen_random_uuid()`. Le contrat porte donc la **clé de nœud** de l'étape voulue, stable et
# déclarée en section 5, et la section 8 septies résout les deux clés étrangères à l'exécution
# (décision 222). Les identifiants des cards, eux, restent fixes.
#
# Deux étapes distinctes, et non une seule : un board dont une seule colonne est peuplée ne
# démontre pas l'ordre des colonnes ni la répartition.
#
# Le formulaire copié est réellement exercé : les valeurs de `VALEURS_DERIVE` sont résolues par
# clé de champ vers les nouveaux identifiants. Réutiliser un identifiant source serait refusé par
# la clé composite, ce que les preuves de CRM-018 vérifient directement.
#
# id | channel | clé de nœud de l'étape | titre | responsable | montant | devise | position |
#    prochaine action | échéance
CARDS_DERIVE=(
	'5eed0000-0000-4000-8000-0000000000ca|5eed0000-0000-4000-8000-000000000031|prospection|Cadrage data — Groupe Vallier|5eed0000-0000-4000-8000-000000000012|38000.00|EUR|1|Fixer l’atelier de cadrage|2026-08-28T09:00:00Z'
	'5eed0000-0000-4000-8000-0000000000cb|5eed0000-0000-4000-8000-000000000031|negociation|Assistant IA support — Nordis|5eed0000-0000-4000-8000-000000000011|87000.00|EUR|1|Arbitrer le périmètre de la V1|2026-09-11T10:00:00Z'
)

# --- Valeurs de formulaire — docs/SPEC-form-composer.md §6.11, docs/SPEC-seed.md §2.13 ----------
# Dix-huit valeurs sur neuf cards du workflow global. Chaque ligne exerce une règle, aucune n'est
# décorative :
#
#   * `…0c1` porte `budget` à `null` — une LIGNE PRÉSENTE N'EST PAS UNE VALEUR RENSEIGNÉE
#     (§6.6) : sa transition vers négociation est refusée, et c'est le cas de refus permanent du
#     produit ;
#   * `…0c2` est son symétrique exact — même étape, même transition, acceptée. Sans cette paire, un
#     refus ne prouverait pas que la règle discrimine ;
#   * `…0c3` porte une valeur sur `budget`, HIDDEN à son étape courante (§4, section repliée), et
#     une valeur sur `budget-previsionnel`, champ ARCHIVÉ (§5, décision 129) ;
#   * `…0c4` manque deux exigences de la transition suivante : la liste du refus porte DEUX clés ;
#   * `…0c6` rend le parcours « Marquer perdu » franchissable — l'étape perdu exige `motif-perte` ;
#   * `…0c7` satisfait les trois exigences de son étape et reste bloquée par une QUATRIÈME, portée
#     par la liaison de l'arête et non par l'étape.
#
# Quatre valeurs sont ajoutées par `CRM-046` (docs/SPEC-seed.md §9.6), et aucune n'est décorative :
#
#   * `…0cc` porte `lien-proposition` parce que l'arête « Démarrer la réalisation » l'EXIGE, et
#     `budget` pour que le cumul de sa colonne ne soit pas muet ;
#   * `…0cd` porte `budget` : c'est la seule affaire GAGNÉE active du seed, et une colonne « Livré »
#     sans montant ne dirait rien du cumul ;
#   * `…0ce` porte `motif-perte`, que son étape exige — une affaire perdue sans motif est une donnée
#     que le produit refuse de produire lui-même.
#
# Trois valeurs supplémentaires vivent sur les deux cards du workflow dérivé : `…0ca` démontre la
# règle `source` requise en prospection ; `…0cb` démontre `budget` requis et
# `lien-proposition` visible en négociation. Leurs identifiants de champ sont résolus à l'exécution.
#
# `false` serait tout autant renseigné que `true` (§6.6) : `decideur-identifie` vaut `true` parce
# que la card est en signature, pas parce que la valeur fausse serait refusée.
#
# La valeur est du JSON **littéral**, envoyé tel quel : c'est ce que la colonne `jsonb` attend, et
# le trigger de validation la juge selon `form_fields.type`.
#
# card | champ | valeur JSON
VALEURS=(
	'5eed0000-0000-4000-8000-0000000000c1|5eed0000-0000-4000-8000-000000000082|"recommandation"'
	'5eed0000-0000-4000-8000-0000000000c1|5eed0000-0000-4000-8000-000000000081|null'
	'5eed0000-0000-4000-8000-0000000000c2|5eed0000-0000-4000-8000-000000000082|"salon"'
	'5eed0000-0000-4000-8000-0000000000c2|5eed0000-0000-4000-8000-000000000081|45000'
	'5eed0000-0000-4000-8000-0000000000c3|5eed0000-0000-4000-8000-000000000082|"site"'
	'5eed0000-0000-4000-8000-0000000000c3|5eed0000-0000-4000-8000-000000000081|90000'
	'5eed0000-0000-4000-8000-0000000000c3|5eed0000-0000-4000-8000-000000000087|72000'
	'5eed0000-0000-4000-8000-0000000000c4|5eed0000-0000-4000-8000-000000000081|120000'
	'5eed0000-0000-4000-8000-0000000000c4|5eed0000-0000-4000-8000-000000000086|"https://p2enjoy.fr/propositions/lyon-intranet"'
	'5eed0000-0000-4000-8000-0000000000c6|5eed0000-0000-4000-8000-000000000082|"prospection"'
	'5eed0000-0000-4000-8000-0000000000c6|5eed0000-0000-4000-8000-000000000084|"Budget gelé jusqu\u2019au prochain exercice."'
	'5eed0000-0000-4000-8000-0000000000c7|5eed0000-0000-4000-8000-000000000081|78000'
	'5eed0000-0000-4000-8000-0000000000c7|5eed0000-0000-4000-8000-000000000083|"2026-09-30"'
	'5eed0000-0000-4000-8000-0000000000c7|5eed0000-0000-4000-8000-000000000085|true'
	'5eed0000-0000-4000-8000-0000000000cc|5eed0000-0000-4000-8000-000000000086|"https://p2enjoy.fr/propositions/mgen-loire"'
	'5eed0000-0000-4000-8000-0000000000cc|5eed0000-0000-4000-8000-000000000081|64000'
	'5eed0000-0000-4000-8000-0000000000cd|5eed0000-0000-4000-8000-000000000081|210000'
	'5eed0000-0000-4000-8000-0000000000ce|5eed0000-0000-4000-8000-000000000084|"Budget arbitré au profit d’un organisme déjà référencé."'
	# LES DEUX VALEURS RÉSOLUES de la sous-tranche 4d (docs/SPEC-contacts.md §13.6). L'affaire `…0c2`
	# est « Migration ERP Sogexia », et Léo Marchand est le directeur achats de **Sogexia** : la donnée
	# de démonstration raconte alors quelque chose au lieu de remplir une case. Le validateur les
	# résout comme toute autre écriture — une valeur qui ne désignerait personne ferait échouer le
	# seed, ce qui est exactement le comportement voulu.
	'5eed0000-0000-4000-8000-0000000000c2|5eed0000-0000-4000-8000-000000000088|"5eed0000-0000-4000-8000-000000000091"'
	'5eed0000-0000-4000-8000-0000000000c2|5eed0000-0000-4000-8000-000000000089|"5eed0000-0000-4000-8000-000000000012"'
)

# card dérivée | clé du champ dérivé | valeur JSON
VALEURS_DERIVE=(
	'5eed0000-0000-4000-8000-0000000000ca|source|"recommandation"'
	'5eed0000-0000-4000-8000-0000000000cb|budget|87000'
	'5eed0000-0000-4000-8000-0000000000cb|lien-proposition|"https://p2enjoy.fr/propositions/nordis-assistant-ia"'
)

# --- Commentaires — docs/SPEC-cards.md §13.11, docs/SPEC-seed.md §2.14 -------------------------
# Cinq commentaires sur trois cards, écrits par les trois comptes. Aucun n'est décoratif :
#
#   * deux auteurs sur `…0c1` font un FIL, ce qu'un commentaire isolé ne démontre pas ;
#   * le troisième est MODIFIÉ : `edited_at` renseigné, état démontré et non seulement décrit ;
#   * celui de `…0c4` est RETIRÉ PAR LA MODÉRATION — pierre tombale, corps vide, `deleted_by`
#     différent d'`author_id` (INC-072, décision 376) —, et il vit dans un channel d'un AUTRE
#     track, pour que le retrait ne soit pas prouvé sur le seul channel déjà couvert ;
#   * celui de `…0c5` porte pour auteur Farida Nowak, `viewer` du workspace. Il est le TÉMOIN de la
#     preuve de lecture : sans lui, « le viewer lit `200` et `[]` » serait vrai que la RLS refuse ou
#     qu'elle autorise tout (décision 50). C'est la seule ligne du seed dont l'auteur ne pourrait
#     PAS l'écrire lui-même : la politique d'insertion exige le droit d'écriture (INC-071), et le
#     seed le dit plutôt que de le maquiller.
#
# `workspace_id` n'est JAMAIS envoyé : le trigger de la migration 15 le dérive de la card, quelle
# que soit la valeur fournie. `edited_at`, `deleted_at` et `deleted_by` non plus — ils sont posés
# par le produit, dans les deux mises à jour conditionnelles de la section 8 quinquies.
#
# id | card | auteur | corps
COMMENTAIRES=(
	'5eed0000-0000-4000-8000-0000000000d1|5eed0000-0000-4000-8000-0000000000c1|5eed0000-0000-4000-8000-000000000011|La DSI a confirmé le périmètre de la refonte : trois gabarits, pas cinq.'
	'5eed0000-0000-4000-8000-0000000000d2|5eed0000-0000-4000-8000-0000000000c1|5eed0000-0000-4000-8000-000000000012|Démo faite le 3 août. Retour attendu sous quinzaine, relance calée.'
	'5eed0000-0000-4000-8000-0000000000d3|5eed0000-0000-4000-8000-0000000000c1|5eed0000-0000-4000-8000-000000000011|Budget confirmé à 48 000 EUR hors maintenance.'
	'5eed0000-0000-4000-8000-0000000000d4|5eed0000-0000-4000-8000-0000000000c4|5eed0000-0000-4000-8000-000000000012|Note interne publiée par erreur sur la mauvaise affaire.'
	"5eed0000-0000-4000-8000-0000000000d5|5eed0000-0000-4000-8000-0000000000c5|5eed0000-0000-4000-8000-000000000013|Astreinte à confirmer : le client demande une couverture jusqu'à 20 h."
)

# Corps du commentaire `…d3` APRÈS modification. C'est ce second corps qui pose `edited_at` : le
# trigger ne marque que si le corps change réellement.
COMMENTAIRE_D3_MODIFIE='Budget confirmé à 48 000 EUR hors maintenance, et hors reprise de contenu.'

# --- Accès à l'API -----------------------------------------------------------------------------

CORPS=$(mktemp)
trap 'rm -f "$CORPS"' EXIT

# Rend le code HTTP sur la sortie standard ; le corps de la réponse est dans $CORPS.
api() {
	local method=$1 chemin=$2
	shift 2
	curl -s -o "$CORPS" -w '%{http_code}' -X "$method" "$API$chemin" \
		-H "apikey: $SERVICE_ROLE_KEY" \
		-H "Authorization: Bearer $SERVICE_ROLE_KEY" \
		-H 'Content-Type: application/json' \
		"$@"
}

# Échoue bruyamment plutôt que de poursuivre sur un état partiel. Un seed qui continue après une
# erreur laisse une base à moitié peuplée, plus trompeuse qu'une base vide.
attendu() {
	local code=$1 libelle=$2
	shift 2
	for voulu in "$@"; do
		[ "$code" = "$voulu" ] && return 0
	done
	die "$libelle : code HTTP $code, attendu $*.
        Réponse : $(head -c 400 "$CORPS")"
}

# Sélectionne la fixture dérivée selon l'unique contrat de la décision 300. Cette fonction est
# appelée avant les channels, puis avant la convergence complète de la copie : les deux sections
# ne doivent jamais interpréter différemment la présence de copies utilisateur.
#
# Résultats globaux : `copies_total`, `copies_exactes`, `copie_selectionnee`.
selectionner_copie_seed() {
	local fichier=$1

	copies_total=$(jq -r 'length' "$fichier")
	copies_exactes=$(jq -r --arg nom "$WF_COPIE_NOM" \
		'[.[] | select(.name == $nom)] | length' "$fichier")
	copie_selectionnee=''

	if [ "$copies_exactes" -eq 1 ]; then
		copie_selectionnee=$(jq -r --arg nom "$WF_COPIE_NOM" \
			'.[] | select(.name == $nom) | .id' "$fichier")
	elif [ "$copies_exactes" -gt 1 ]; then
		die "plusieurs copies portent le nom seedé « $WF_COPIE_NOM » : état ambigu, aucune suppression.
        Identifiants : $(jq -r --arg nom "$WF_COPIE_NOM" \
			'[.[] | select(.name == $nom) | .id] | join(", ")' "$fichier")"
	elif [ "$copies_total" -eq 1 ]; then
		# Reprise d'une fixture historique unique qui aurait été renommée ou déplacée.
		copie_selectionnee=$(jq -r '.[0].id' "$fichier")
	elif [ "$copies_total" -gt 1 ]; then
		die "plusieurs dérivations existent sans candidate seedée non ambiguë : aucune suppression.
        Identifiants : $(jq -r '[.[].id] | join(", ")' "$fichier")"
	fi
}

# Rend la composition métier canonique d'un workflow en faisant abstraction des identifiants que
# `copy_workflow_to_track` remappe et des horodatages techniques — décision 303. Les nœuds du
# catalogue gardent leur identifiant dans la copie ; les étapes sont donc identifiées par `node_id`,
# les champs par `key`, et les arêtes par le couple de nœuds qu'elles relient.
#
# Cette lecture passe uniquement par l'API réelle. Elle ne sert pas à déclarer qu'une copie
# utilisateur doit rester identique à sa source : elle ne sera appelée que pour la candidate
# officielle sélectionnée par `selectionner_copie_seed`.
composition_metier_workflow() {
	local workflow=$1 code etapes transitions champs regles

	code=$(api GET "/rest/v1/workflow_steps?workflow_id=eq.$workflow&select=id,node_id,position,label_override,probability_override,stale_after_days,is_initial")
	attendu "$code" "lecture des étapes pour comparer la copie seedée" 200
	etapes=$(cat "$CORPS")

	code=$(api GET "/rest/v1/workflow_transitions?workflow_id=eq.$workflow&select=id,from_step_id,to_step_id,label,require_comment,workflow_transition_required_fields(field_id)")
	attendu "$code" "lecture des transitions et exigences pour comparer la copie seedée" 200
	transitions=$(cat "$CORPS")

	code=$(api GET "/rest/v1/form_fields?workflow_id=eq.$workflow&select=id,key,label,type,options,help_text,position,archived_at")
	attendu "$code" "lecture des champs pour comparer la copie seedée" 200
	champs=$(cat "$CORPS")

	code=$(api GET "/rest/v1/form_field_rules?workflow_id=eq.$workflow&select=field_id,step_id,visibility")
	attendu "$code" "lecture des règles pour comparer la copie seedée" 200
	regles=$(cat "$CORPS")

	jq -ncS --argjson etapes "$etapes" --argjson transitions "$transitions" \
		--argjson champs "$champs" --argjson regles "$regles" '
		def noeud($etape_id):
			first($etapes[] | select(.id == $etape_id) | .node_id);
		def cle_champ($champ_id):
			first($champs[] | select(.id == $champ_id) | .key);
		{
			steps: ([$etapes[] | {
				node_id, position, label_override, probability_override, stale_after_days, is_initial
			}] | sort_by(.node_id)),
			transitions: ([$transitions[] | {
				from_node_id: noeud(.from_step_id),
				to_node_id: noeud(.to_step_id),
				label: .label,
				require_comment
			}] | sort_by(.from_node_id, .to_node_id)),
			fields: ([$champs[] | {
				key,
				label: .label,
				type,
				options,
				help_text,
				position,
				archived_at
			}] | sort_by(.key)),
			rules: ([$regles[] | {
				field_key: cle_champ(.field_id),
				node_id: noeud(.step_id),
				visibility
			}] | sort_by(.field_key, .node_id)),
			required_fields: ([
				$transitions[] as $transition
				| $transition.workflow_transition_required_fields[]?
				| {
					from_node_id: noeud($transition.from_step_id),
					to_node_id: noeud($transition.to_step_id),
					field_key: cle_champ(.field_id)
				}
			] | sort_by(.from_node_id, .to_node_id, .field_key))
		}'
}

verifier_composition_copie_seed() {
	local copie=$1 composition_source composition_copie
	composition_source=$(composition_metier_workflow "$WF_ID")
	composition_copie=$(composition_metier_workflow "$copie")
	[ "$composition_source" = "$composition_copie" ] || die "la composition métier de la copie seedée moderne $copie diverge de sa source,
		malgré des volumes éventuellement identiques.
        Refus de la réécrire ou de la reconstruire automatiquement — décision 303. Restaurer
        explicitement cette fixture, ou repartir d'une base locale neuve par ./resetMe.sh."
}

say "Application du seed socle — docs/SPEC-seed.md"
info "Cible : $API"
info "Profil d'environnement : dev (vérifié)"

# --- 1. Espace de travail ----------------------------------------------------------------------
# Upsert natif de PostgREST : `resolution=merge-duplicates` a été mesuré comme un véritable upsert
# (docs/JOURNAL.md décision 34). Une ligne modifiée à la main est donc rétablie, pas dupliquée.

echo
say "1. Espace de travail"

code=$(api POST /rest/v1/workspaces \
	-H 'Prefer: return=representation,resolution=merge-duplicates' \
	-d "$(jq -nc --arg id "$WS_ID" --arg name "$WS_NAME" --arg slug "$WS_SLUG" \
	              --arg domaine "$WS_DOMAIN" \
	     '{id: $id, name: $name, slug: $slug, inbound_domain: $domaine, card_address_prefix: "c-", settings: {}}')")
attendu "$code" "création de l'espace de travail $WS_SLUG" 200 201
info "$WS_NAME ($WS_SLUG) — $WS_ID"

# --- 2. Attentes, connexions LeLabs, profils et appartenances — CRM-092 T4 ----------------------
#
# @spec CRM-092 (docs/BACKLOG.md), docs/SPEC-session-sso.md §11 (seed), §6 (admission), §10 (realm)
#
# LE SEED NE CRÉE PLUS AUCUN COMPTE : les comptes existent dans le Keycloak de développement,
# préchargé avec leur `sub` stable (keycloak/realm-lelabs.json). Le seed inscrit les ATTENTES de
# l'espace, puis OUVRE LA SESSION de chaque personne par la vraie connexion — page du realm, puis
# échangeur de session. Ce sont donc l'échangeur et `open_sso_session` qui créent profils et
# appartenances, par le chemin de production (`CLAUDE.md` §8). Chaque personne pose ensuite son nom
# et son avatar par la mise à jour de SON PROPRE profil, avec son propre jeton.
#
# Le rejeu ne crée rien : une personne déjà membre n'est pas réinscrite, sa connexion est admise par
# son appartenance, et la convergence du rôle reste un upsert. `attendu@` n'étant pas vérifié par
# LeLabs, son attente demeure — c'est l'état démontré ; `inconnu@` n'est attendu par personne.

echo
say "2. Attentes, connexions LeLabs, profils et appartenances"

sso_env_charger "$ENV_FILE"
# `attendu@` : attendu par l'espace, jamais admis tant que LeLabs ne l'a pas vérifié (§10).
ATTENTE_DEMONTREE='attendu@p2enjoy.test|viewer'
INCONNU_SUB='5eed0000-0000-4000-8000-000000000014'

inscrire_attente() {
	local email=$1 role=$2
	code=$(api POST /rest/v1/workspace_invitations \
		-H 'Prefer: return=representation,resolution=merge-duplicates' \
		-d "$(jq -nc --arg ws "$WS_ID" --arg e "$email" --arg r "$role" \
		     '{workspace_id: $ws, email: $e, role: $r}')")
	attendu "$code" "attente de $email" 200 201
}

for ligne in "${COMPTES[@]}"; do
	IFS='|' read -r id email nom avatar role <<< "$ligne"

	# 2.a. L'attente, pour une personne qui n'est pas encore membre.
	code=$(api GET "/rest/v1/workspace_members?select=user_id&workspace_id=eq.$WS_ID&user_id=eq.$id")
	attendu "$code" "lecture de l'appartenance de $email" 200
	if [ "$(jq 'length' "$CORPS")" -eq 0 ]; then
		inscrire_attente "$email" "$role"
		etat='attendu, puis admis'
	else
		etat='déjà membre'
	fi

	# 2.b. La connexion LeLabs réelle ; son `sub` doit être celui du contrat.
	jeton=$(sso_jeton_interne "$API" "$ANON_KEY" "$email") \
		|| die "connexion LeLabs de $email impossible. Le Keycloak de développement est-il démarré et
        préchargé (keycloak/README.md) ?"
	sub=$(sso_revendications "$jeton" | jq -r '.sub // empty')
	[ "$sub" = "$id" ] || die "le sub LeLabs de $email vaut « $sub », alors que le contrat du seed impose $id.
        Le realm de développement est-il celui de keycloak/realm-lelabs.json ? (docs/SPEC-session-sso.md §10)"

	# 2.c. Le profil, par la personne elle-même : seules ces deux colonnes lui sont ouvertes.
	code=$(curl -s -o "$CORPS" -w '%{http_code}' -X PATCH "$API/rest/v1/profiles?id=eq.$id" \
		-H "apikey: $ANON_KEY" -H "Authorization: Bearer $jeton" \
		-H 'Content-Type: application/json' -H 'Prefer: return=representation' \
		-d "$(jq -nc --arg nom "$nom" --arg avatar "$avatar" '{full_name: $nom, avatar_url: $avatar}')")
	attendu "$code" "profil de $email posé par la personne" 200
	[ "$(jq 'length' "$CORPS")" -eq 1 ] \
		|| die "aucun profil pour $email après sa connexion : l'échangeur ne l'a pas admis."

	# 2.d. Le rôle, convergé : l'appartenance est née de l'attente, un upsert n'y change rien.
	code=$(api POST /rest/v1/workspace_members \
		-H 'Prefer: return=representation,resolution=merge-duplicates' \
		-d "$(jq -nc --arg ws "$WS_ID" --arg u "$id" --arg r "$role" \
		     '{workspace_id: $ws, user_id: $u, role: $r}')")
	attendu "$code" "appartenance de $email au workspace" 200 201

	printf '  %-22s %-20s %s\n' "$email" "$role" "$etat"
done

IFS='|' read -r email role <<< "$ATTENTE_DEMONTREE"
inscrire_attente "$email" "$role"

# 2.d bis. `CRM-109` (docs/SPEC-refus-admission.md §4, §6) : la connexion d'`attendu@` est TENTÉE par le vrai chemin —
#          page du realm, puis échangeur. Elle est refusée (`attente_verification`), et c'est l'échangeur qui en laisse
#          la trace sur l'attente, comme en production. Le rejeu retire d'abord la trace précédente : le compte reste à
#          un, et l'état démontré est reproductible.
code=$(api DELETE "/rest/v1/admission_refusals?workspace_id=eq.$WS_ID&email=eq.$email")
attendu "$code" "retrait de la trace de refus précédente de $email" 200 204
if sso_jeton_interne "$API" "$ANON_KEY" "$email" >/dev/null 2>&1; then
	die "la connexion de $email a été ADMISE : LeLabs l'a-t-il vérifié ? L'attente démontrée suppose le contraire (§10)."
fi
code=$(api GET "/rest/v1/admission_refusals?select=refusal_reason,refusal_count&workspace_id=eq.$WS_ID&email=eq.$email")
attendu "$code" "lecture de la trace de refus de $email" 200
[ "$(jq -c '.' "$CORPS")" = '[{"refusal_reason":"awaiting_verification","refusal_count":1}]' ] \
	|| die "la connexion refusée de $email n'a pas laissé la trace attendue : $(cat "$CORPS") — l'échangeur journalise-t-il (CRM-109 T2) ?"
printf '  %-22s %-20s %s\n' "$email" "$role" "attendu, non vérifié par LeLabs — connexion refusée, tracée"

# 2.e. Relecture du contrat du §11 : trois profils et trois appartenances, l'attente d'`attendu@`
#      intacte, aucune trace d'`inconnu@`.
for ligne in "${COMPTES[@]}"; do
	IFS='|' read -r id email nom avatar role <<< "$ligne"
	code=$(api GET "/rest/v1/workspace_members?select=role&workspace_id=eq.$WS_ID&user_id=eq.$id")
	[ "$code" = 200 ] && [ "$(jq -r '.[0].role // empty' "$CORPS")" = "$role" ] \
		|| die "relecture : $email n'est pas $role de l'espace."
done
code=$(api GET "/rest/v1/workspace_invitations?select=role&workspace_id=eq.$WS_ID&email=eq.attendu@p2enjoy.test")
[ "$code" = 200 ] && [ "$(jq -r '.[0].role // empty' "$CORPS")" = viewer ] \
	|| die "relecture : l'attente d'attendu@p2enjoy.test n'est pas en place."
code=$(api GET "/rest/v1/profiles?select=id&id=eq.$INCONNU_SUB")
[ "$code" = 200 ] && [ "$(jq 'length' "$CORPS")" -eq 0 ] \
	|| die "relecture : inconnu@p2enjoy.test a laissé un profil, alors qu'aucun espace ne l'attend."

# --- 3. Tracks — docs/SPEC-tracks.md §8 --------------------------------------------------------
# Créés par la véritable API REST avec la clé de service, comme le workspace et les appartenances
# (docs/JOURNAL.md décision 32) : le seed ne parle jamais SQL à la place du produit.
#
# `resolution=merge-duplicates` : l'écriture est **convergente**. Un track renommé à la main pendant
# une session de développement est rétabli au contrat, pas dupliqué — mesuré par `CRM-005`
# (décision 34), et l'upsert porte ici sur la clé primaire `id`.

echo
say "3. Tracks"

for ligne in "${TRACKS[@]}"; do
	IFS='|' read -r id slug nom couleur icone position archive <<< "$ligne"

	# `description` est TOUJOURS envoyée, déclarée ou nulle : le rejeu converge (docs/SPEC-seed.md §20.3).
	description=$(description_json "$id")
	if [ "$archive" = '-' ]; then
		charge=$(jq -nc --arg id "$id" --arg ws "$WS_ID" --arg nom "$nom" --arg slug "$slug" \
		               --arg couleur "$couleur" --arg icone "$icone" --argjson position "$position" \
		               --argjson description "$description" \
		     '{id: $id, workspace_id: $ws, name: $nom, slug: $slug, color: $couleur,
		       icon: $icone, position: $position, description: $description, archived_at: null}')
	else
		charge=$(jq -nc --arg id "$id" --arg ws "$WS_ID" --arg nom "$nom" --arg slug "$slug" \
		               --arg couleur "$couleur" --arg icone "$icone" --argjson position "$position" \
		               --arg archive "$archive" --argjson description "$description" \
		     '{id: $id, workspace_id: $ws, name: $nom, slug: $slug, color: $couleur,
		       icon: $icone, position: $position, description: $description, archived_at: $archive}')
	fi

	code=$(api POST /rest/v1/tracks \
		-H 'Prefer: return=representation,resolution=merge-duplicates' \
		-d "$charge")
	attendu "$code" "création du track $slug" 200 201

	if [ "$archive" = '-' ]; then etat='actif'; else etat="archivé le ${archive%%T*}"; fi
	printf '  %-16s %-14s %-18s %s\n' "$slug" "$couleur" "$icone" "$etat"
done

# --- 3 bis. La ligne du workflow par défaut — docs/SPEC-workflow-engine.md §4.12.5 -------------
# Cette section n'existait pas avant `CRM-033`. Le workflow était créé en section 6, après les
# channels, et ceux-ci lui étaient rattachés par un `PATCH` de fin de section — la table `workflows`
# n'existant pas encore au moment de leur création (INC-029).
#
# `CRM-033` pose la contrainte `NOT NULL` sur `channels.workflow_id` : un channel ne peut plus naître
# sans workflow, et l'ordre du seed doit suivre le contrat du produit plutôt que l'inverse.
#
# Seule la **ligne** du workflow est créée ici. Ses **étapes** instancient des nœuds du catalogue,
# qui n'existe qu'en section 5 : elles restent donc en section 6, avec les transitions. Un workflow
# sans étape est un **brouillon**, état structurellement valide du produit (§3.5, décision 72) — le
# seed n'en fabrique pas un durablement, il traverse cet état le temps de deux sections.

echo
say "3 bis. Ligne du workflow par défaut"

charge=$(jq -nc --arg id "$WF_ID" --arg ws "$WS_ID" --arg nom "$WF_NOM" \
	'{id: $id, workspace_id: $ws, name: $nom, scope: "global", track_id: null,
	  derived_from_workflow_id: null, derived_at: null, is_default: true, archived_at: null}')
code=$(api POST /rest/v1/workflows \
	-H 'Prefer: return=representation,resolution=merge-duplicates' \
	-d "$charge")
attendu "$code" "création du workflow $WF_NOM" 200 201
info "$WF_NOM — global, par défaut du workspace ; ses étapes arrivent en section 6"

# --- 4. Channels — docs/SPEC-channels.md §8 ----------------------------------------------------
# Mêmes règles que les tracks : véritable API REST, clé de service, écriture convergente sur `id`.
#
# `workspace_id` est envoyé explicitement bien qu'il soit déductible du track : la colonne est
# `NOT NULL` et dénormalisée par convention (`docs/SCHEMA.md`). Sa cohérence avec le track n'est
# pas laissée à la bonne foi du seed — la clé étrangère composite de `CRM-021` la refuserait si
# elle mentait (docs/SPEC-channels.md §2.4).
#
# `workflow_id` est désormais **obligatoire** (`CRM-033`) : les six channels naissent rattachés au
# workflow par défaut, créé en section 3 bis. `prospection` sera rattaché à la copie de portée
# `track` en section 7, une fois celle-ci créée — elle dérive du workflow global et ne peut donc pas
# le précéder.
#
# CONVERGENCE PAR ÉTAT SUR `prospection` — `CRM-046`, décision 221, docs/SPEC-seed.md §9.2.
#
# Envoyer `workflow_id = $WF_ID` pour ce channel le RAMÈNE au workflow global, alors que son état
# déclaré est la copie. Tant qu'aucune card n'y vivait, l'aller-retour était invisible ; dès qu'une
# card l'occupe, la clé étrangère composite `cards (channel_id, workflow_id)` refuse le premier des
# deux gestes. MESURÉ : HTTP `409`, `23503`, code de sortie `1`, ici même en section 4.
#
# La valeur envoyée pour ce channel est donc **celle qu'il porte déjà** lorsqu'il suit la copie
# déclarée, et le workflow global sinon. Sur une base neuve, la copie n'existe pas encore : la
# valeur envoyée est le workflow global, et la section 7 fait le rattachement avant que la moindre
# card ne soit posée. Sur une base conforme, la colonne est réécrite **à l'identique** : la clé
# référencée `(id, workflow_id)` ne change pas, et la clé étrangère n'a rien à refuser.
#
# OMETTRE LA COLONNE NE MARCHE PAS, ET C'EST MESURÉ. L'`upsert` de PostgREST construit d'abord le
# tuple d'INSERT ; une colonne absente y vaut `NULL`, et `channels.workflow_id` est `NOT NULL`
# depuis `CRM-033`. PostgreSQL refuse en `23502` **avant** d'atteindre la clause `ON CONFLICT` :
#
#   {"code":"23502","message":"null value in column \"workflow_id\" of relation \"channels\"
#    violates not-null constraint"}
#
# Réécrire la valeur courante est donc la seule forme de non-écriture que cette route autorise.
#
# Ce n'est pas un relâchement de la garde : c'est le seed qui cesse de faire **changer** ce qui n'a
# pas à changer. Depuis CRM-019, un changement légitime passe par `change_channel_workflow`.

echo
say "4. Channels"

# L'état réel du rattachement de `prospection`, relu AVANT d'écrire quoi que ce soit.
code=$(api GET "/rest/v1/channels?id=eq.$WF_COPIE_CHANNEL&select=workflow_id")
attendu "$code" "relecture du rattachement de prospection" 200
CH_PROSPECTION_WF=$(jq -r '.[0].workflow_id // empty' "$CORPS")

code=$(api GET "/rest/v1/workflows?select=id,name&derived_from_workflow_id=eq.$WF_ID&order=created_at")
attendu "$code" "relecture des copies dérivées avant les channels" 200
selectionner_copie_seed "$CORPS"
WF_COPIE_ID_CONNUE=$copie_selectionnee

for ligne in "${CHANNELS[@]}"; do
	IFS='|' read -r id track slug nom position archive <<< "$ligne"

	# Le workflow envoyé. Le seul channel dont le workflow déclaré n'est pas le workflow global est
	# `prospection` : s'il porte déjà la copie déclarée, la valeur est réécrite à l'identique.
	wf_envoye=$WF_ID
	note=''
	if [ "$id" = "$WF_COPIE_CHANNEL" ] \
	   && [ -n "$WF_COPIE_ID_CONNUE" ] \
	   && [ "$CH_PROSPECTION_WF" = "$WF_COPIE_ID_CONNUE" ]; then
		wf_envoye=$WF_COPIE_ID_CONNUE
		note=' — workflow inchangé (déjà sur la copie)'
	fi

	# `description` est TOUJOURS envoyée, déclarée ou nulle : le rejeu converge (docs/SPEC-seed.md §20.3).
	description=$(description_json "$id")
	# `color` aussi, déclarée ou `neutral` (`CRM-116`, docs/SPEC-seed.md §2.6).
	couleur=${COULEURS_CHANNELS[$id]:-neutral}
	if [ "$archive" = '-' ]; then
		charge=$(jq -nc --arg id "$id" --arg ws "$WS_ID" --arg track "$track" --arg nom "$nom" \
		               --arg slug "$slug" --argjson position "$position" --arg wf "$wf_envoye" \
		               --argjson description "$description" --arg couleur "$couleur" \
		     '{id: $id, workspace_id: $ws, track_id: $track, name: $nom, slug: $slug,
		       workflow_id: $wf, position: $position, description: $description, color: $couleur,
		       archived_at: null}')
	else
		charge=$(jq -nc --arg id "$id" --arg ws "$WS_ID" --arg track "$track" --arg nom "$nom" \
		               --arg slug "$slug" --argjson position "$position" --arg archive "$archive" \
		               --arg wf "$wf_envoye" --argjson description "$description" --arg couleur "$couleur" \
		     '{id: $id, workspace_id: $ws, track_id: $track, name: $nom, slug: $slug,
		       workflow_id: $wf, position: $position, description: $description, color: $couleur,
		       archived_at: $archive}')
	fi

	code=$(api POST /rest/v1/channels \
		-H 'Prefer: return=representation,resolution=merge-duplicates' \
		-d "$charge")
	attendu "$code" "création du channel $slug" 200 201

	if [ "$archive" = '-' ]; then etat='actif'; else etat="archivé le ${archive%%T*}"; fi
	printf '  %-20s %-18s %s\n' "$slug" "${track: -3}" "$etat$note"
done

# --- 5. Catalogue de nœuds — docs/SPEC-workflow-engine.md §2.9 ---------------------------------
# Mêmes règles que les tracks et les channels : véritable API REST, clé de service, écriture
# convergente sur `id`.
#
# `default_probability` et `default_stale_after_days` sont envoyés **null** lorsque le contrat dit
# « — », et non omis : omettre laisserait la valeur précédente en place lors d'un rejeu convergent,
# de sorte qu'un seuil posé à la main sur `livre` y survivrait. Le seed est un contrat opposable ;
# il doit ramener la ligne à son état déclaré, y compris pour effacer.

echo
say "5. Catalogue de nœuds"

for ligne in "${NOEUDS[@]}"; do
	IFS='|' read -r id cle libelle type couleur proba seuil position archive <<< "$ligne"

	[ "$proba"   = '-' ] && proba_json='null'   || proba_json="$proba"
	[ "$seuil"   = '-' ] && seuil_json='null'   || seuil_json="$seuil"
	[ "$archive" = '-' ] && archive_json='null' || archive_json="\"$archive\""

	charge=$(jq -nc --arg id "$id" --arg ws "$WS_ID" --arg cle "$cle" --arg libelle "$libelle" \
	               --arg type "$type" --arg couleur "$couleur" --argjson position "$position" \
	               --argjson proba "$proba_json" --argjson seuil "$seuil_json" \
	               --argjson archive "$archive_json" \
	     '{id: $id, workspace_id: $ws, key: $cle, label: $libelle, kind: $type, color: $couleur,
	       default_probability: $proba, default_stale_after_days: $seuil, position: $position,
	       archived_at: $archive}')

	code=$(api POST /rest/v1/workflow_nodes_catalog \
		-H 'Prefer: return=representation,resolution=merge-duplicates' \
		-d "$charge")
	attendu "$code" "création du nœud $cle" 200 201

	if [ "$archive" = '-' ]; then etat='actif'; else etat="archivé le ${archive%%T*}"; fi
	[ "$proba" = '-' ] && affiche_proba='—' || affiche_proba="${proba} %"
	[ "$seuil" = '-' ] && affiche_seuil='—' || affiche_seuil="${seuil} j"
	printf '  %-14s %-6s %-9s %6s %5s   %s\n' \
		"$cle" "$type" "$couleur" "$affiche_proba" "$affiche_seuil" "$etat"
done

# --- 6. Workflow par défaut — docs/SPEC-workflow-engine.md §3.9 --------------------------------
# Mêmes règles que les sections précédentes : véritable API REST, clé de service, écriture
# convergente sur `id`.
#
# Cette section vient **après** le catalogue parce qu'une étape instancie un nœud. La **ligne** du
# workflow, elle, est créée en section 3 bis : `CRM-033` rend `channels.workflow_id` obligatoire, et
# les channels de la section 4 doivent pouvoir la désigner. Le `PATCH` de rattachement qui terminait
# cette section jusqu'à `CRM-031` a disparu pour la même raison.

echo
say "6. Étapes et transitions du workflow par défaut"

for ligne in "${ETAPES[@]}"; do
	IFS='|' read -r id noeud position initiale libelle proba seuil <<< "$ligne"

	[ "$initiale" = 'oui' ] && initiale_json='true' || initiale_json='false'
	[ "$libelle" = '-' ] && libelle_json='null'  || libelle_json="\"$libelle\""
	[ "$proba"   = '-' ] && proba_json='null'    || proba_json="$proba"
	[ "$seuil"   = '-' ] && seuil_json='null'    || seuil_json="$seuil"

	charge=$(jq -nc --arg id "$id" --arg wf "$WF_ID" --arg ws "$WS_ID" --arg noeud "$noeud" \
	               --argjson position "$position" --argjson initiale "$initiale_json" \
	               --argjson libelle "$libelle_json" --argjson proba "$proba_json" \
	               --argjson seuil "$seuil_json" \
	     '{id: $id, workflow_id: $wf, workspace_id: $ws, node_id: $noeud, position: $position,
	       is_initial: $initiale, label_override: $libelle, probability_override: $proba,
	       stale_after_days: $seuil}')

	code=$(api POST /rest/v1/workflow_steps \
		-H 'Prefer: return=representation,resolution=merge-duplicates' \
		-d "$charge")
	attendu "$code" "création de l'étape $position du workflow" 200 201

	cle=$(jq -r '.[0].node_id // empty' "$CORPS")
	[ "$initiale" = 'oui' ] && marque='initiale' || marque='        '
	# Les trois surcharges sont CUMULÉES dans la trace, et non écrasées l'une par l'autre : le
	# `=` de la ligne du seuil effaçait le libellé, et masquait entièrement la probabilité que
	# `CRM-066` tranche 2 c pose sur `negociation`. Une trace qui tait ce que le seed écrit ne
	# vaut rien pour la relecture.
	surcharge=''
	[ "$libelle" = '-' ] || surcharge="libellé « $libelle »"
	[ "$proba"   = '-' ] || surcharge="${surcharge:+$surcharge, }probabilité $proba %"
	[ "$seuil"   = '-' ] || surcharge="${surcharge:+$surcharge, }seuil $seuil j"
	printf '  étape %s  %s  %s\n' "$position" "$marque" "$surcharge"
done

for ligne in "${TRANSITIONS[@]}"; do
	IFS='|' read -r id depuis vers libelle commentaire champs <<< "$ligne"

	[ "$commentaire" = 'oui' ] && commentaire_json='true' || commentaire_json='false'

	charge=$(jq -nc --arg id "$id" --arg wf "$WF_ID" --arg ws "$WS_ID" --arg depuis "$depuis" \
	               --arg vers "$vers" --arg libelle "$libelle" \
	               --argjson commentaire "$commentaire_json" \
	     '{id: $id, workflow_id: $wf, workspace_id: $ws, from_step_id: $depuis, to_step_id: $vers,
	       label: $libelle, require_comment: $commentaire}')

	code=$(api POST /rest/v1/workflow_transitions \
		-H 'Prefer: return=representation,resolution=merge-duplicates' \
		-d "$charge")
	attendu "$code" "création de la transition « $libelle »" 200 201
done
info "Étapes : ${#ETAPES[@]} — transitions : ${#TRANSITIONS[@]}, dont 5 exigeant un commentaire"
info "L'exigence de lien-proposition sera posée avec le formulaire avant la copie — CRM-018"


# --- 6 bis. Formulaire source avant la copie — CRM-018, décision 293 ---------------------------
# La fonction du produit copie désormais champs, règles et exigences. Le formulaire source doit
# donc exister AVANT l'appel RPC, sous peine de recréer exactement l'ancien défaut : une copie vide
# qu'un second passage du seed ne saurait transformer en vraie copie.

echo
say "6 bis. Champs, règles et exigence du workflow source"

for ligne in "${CHAMPS[@]}"; do
	IFS='|' read -r id cle libelle type position aide archive <<< "$ligne"

	case "$cle" in
		budget) options=$OPTIONS_BUDGET ;;
		source) options=$OPTIONS_SOURCE ;;
		*)      options='{}' ;;
	esac

	[ "$aide"    = '-' ] && aide_json='null'    || aide_json=$(jq -nc --arg v "$aide" '$v')
	[ "$archive" = '-' ] && archive_json='null' || archive_json=$(jq -nc --arg v "$archive" '$v')

	charge=$(jq -nc --arg id "$id" --arg wf "$WF_ID" --arg ws "$WS_ID" --arg cle "$cle" \
	               --arg libelle "$libelle" --arg type "$type" --argjson position "$position" \
	               --argjson options "$options" --argjson aide "$aide_json" \
	               --argjson archive "$archive_json" \
	     '{id: $id, workflow_id: $wf, workspace_id: $ws, key: $cle, label: $libelle, type: $type,
	       options: $options, help_text: $aide, position: $position, archived_at: $archive}')

	code=$(api POST /rest/v1/form_fields \
		-H 'Prefer: return=representation,resolution=merge-duplicates' \
		-d "$charge")
	attendu "$code" "création du champ source $cle" 200 201
done

for ligne in "${REGLES[@]}"; do
	IFS='|' read -r champ etape visibilite <<< "$ligne"
	charge=$(jq -nc --arg champ "$champ" --arg etape "$etape" --arg wf "$WF_ID" --arg ws "$WS_ID" \
	               --arg v "$visibilite" \
	     '{field_id: $champ, step_id: $etape, workflow_id: $wf, workspace_id: $ws, visibility: $v}')
	code=$(api POST /rest/v1/form_field_rules \
		-H 'Prefer: return=representation,resolution=merge-duplicates' \
		-d "$charge")
	attendu "$code" "création de la règle source ${champ: -3}×${etape: -3}" 200 201
done

for ligne in "${TRANSITIONS[@]}"; do
	IFS='|' read -r transition_id reste_transition <<< "$ligne"
	code=$(api DELETE "/rest/v1/workflow_transition_required_fields?transition_id=eq.$transition_id")
	attendu "$code" "nettoyage des exigences source ${transition_id: -3}" 200 204
done

charge=$(jq -nc \
	--arg transition '5eed0000-0000-4000-8000-000000000074' \
	--arg champ '5eed0000-0000-4000-8000-000000000086' \
	'{transition_id: $transition, field_id: $champ}')
code=$(api POST /rest/v1/workflow_transition_required_fields \
	-H 'Prefer: return=representation,resolution=merge-duplicates' -d "$charge")
attendu "$code" "liaison source Démarrer la réalisation → lien-proposition" 200 201

# Une reconstruction de copie n'est autorisée que depuis la composition source EXACTE du seed.
# Les upserts ci-dessus garantissent déjà la présence de chaque identifiant connu ; l'égalité des
# comptes garantit donc qu'aucun objet utilisateur supplémentaire ne serait aspiré dans la copie
# puis revendiqué par les assertions du seed.
code=$(api GET "/rest/v1/workflow_steps?workflow_id=eq.$WF_ID&select=id")
attendu "$code" "inventaire exact des étapes source avant copie" 200
[ "$(jq -r 'length' "$CORPS")" -eq "${#ETAPES[@]}" ] || \
	die "le workflow source porte des étapes étrangères au seed : aucune copie n'est reconstruite."

code=$(api GET "/rest/v1/workflow_transitions?workflow_id=eq.$WF_ID&select=id")
attendu "$code" "inventaire exact des transitions source avant copie" 200
[ "$(jq -r 'length' "$CORPS")" -eq "${#TRANSITIONS[@]}" ] || \
	die "le workflow source porte des transitions étrangères au seed : aucune copie n'est reconstruite."

code=$(api GET "/rest/v1/form_fields?workflow_id=eq.$WF_ID&select=id")
attendu "$code" "inventaire exact des champs source avant copie" 200
[ "$(jq -r 'length' "$CORPS")" -eq "${#CHAMPS[@]}" ] || \
	die "le workflow source porte des champs étrangers au seed : aucune copie n'est reconstruite."

code=$(api GET "/rest/v1/form_field_rules?workflow_id=eq.$WF_ID&select=field_id,step_id")
attendu "$code" "inventaire exact des règles source avant copie" 200
[ "$(jq -r 'length' "$CORPS")" -eq "${#REGLES[@]}" ] || \
	die "le workflow source porte des règles étrangères au seed : aucune copie n'est reconstruite."

code=$(api GET "/rest/v1/workflow_transitions?workflow_id=eq.$WF_ID&select=id,workflow_transition_required_fields(field_id)")
attendu "$code" "inventaire exact des exigences source avant copie" 200
[ "$(jq -r '[.[].workflow_transition_required_fields[]?] | length' "$CORPS")" -eq 1 ] || \
	die "le workflow source ne porte pas exactement l'exigence seedée : aucune copie n'est reconstruite."
# `CRM-112` T8 (docs/SPEC-seed.md §38, décision 855) : le champ de l'affaire `siret` et son exigence sur « Négociation →
# Signature » appartiennent à la COMPOSITION du workflow source depuis la migration 0157. Posés ICI, avant la copie (section
# 7), la copie les porte aussi, et le rejeu ne voit aucune divergence ; posés après, ils feraient refuser la copie au second
# passage. Par PostgREST sous le jeton de Camille, comme Réglages ▸ « Champs de l'affaire » et l'éditeur de workflows ; la
# section « 8 tertricies » retrouve le champ par sa clé.
JETON_ADMIN_6B=$(sso_jeton_interne "$API" "$ANON_KEY" 'admin@p2enjoy.test' || true)
[ -n "$JETON_ADMIN_6B" ] || die "connexion de l'administratrice seedée impossible : le champ de l'affaire « siret » se déclare
        sous son jeton (docs/SPEC-seed.md §38.2)."
# INC-353 (décision 895, arbitrage du responsable) : `siret` est le seul champ de l'affaire créé SOUS LA CLÉ DE SERVICE,
# avec un IDENTIFIANT STABLE. Il est exigé par le workflow par défaut, donc photographié dans sa composition : un
# identifiant aléatoire changeait l'empreinte de ce workflow à chaque base neuve (`0037_versionnement_workflows`, preuve 2).
# Le jeton de Camille ne peut pas choisir un identifiant (`grant insert` par colonne, sans `id`, migration 0152) ; aucun
# droit n'est changé pour cela. Exception nommée à docs/SPEC-seed.md §38.2.
CHAMP_SIRET_ATTENDU='5eed0000-0000-4000-8000-00000000cf01'
code=$(api GET "/rest/v1/card_common_fields?select=id&workspace_id=eq.$WS_ID&key=eq.siret")
attendu "$code" "lecture du champ de l'affaire « siret »" 200
CHAMP_SIRET=$(jq -r '.[0].id // empty' "$CORPS")
if [ -z "$CHAMP_SIRET" ]; then
	code=$(api POST "/rest/v1/card_common_fields?select=id" -H 'Prefer: return=representation' \
		-d "$(jq -nc --arg w "$WS_ID" --arg i "$CHAMP_SIRET_ATTENDU" '{id: $i, workspace_id: $w, key: "siret", label: "SIRET",
			type: "text", options: {}, help_text: "Quatorze chiffres, sans espace", is_listed: true, position: 1}')")
	attendu "$code" "déclaration du champ de l'affaire « siret »" 201
	CHAMP_SIRET=$(jq -r '.[0].id' "$CORPS")
fi
# Une base seedée avant la décision 895 porte un `siret` d'identifiant aléatoire : le seed ne le réécrit pas (ses valeurs
# et son exigence y sont attachées) ; il le dit, et `./resetMe.sh` reconstruit la base.
[ "$CHAMP_SIRET" = "$CHAMP_SIRET_ATTENDU" ] \
	|| warn "le champ « siret » porte l'identifiant $CHAMP_SIRET, et non $CHAMP_SIRET_ATTENDU : base seedée avant la décision 895 — l'empreinte du workflow par défaut n'est pas celle de pgTAP 0037 ; ./resetMe.sh la reconstruit"
TRANSITION_SIGNATURE='5eed0000-0000-4000-8000-000000000073'
code=$(api GET "/rest/v1/workflow_transition_required_common_fields?select=transition_id&transition_id=eq.$TRANSITION_SIGNATURE&common_field_id=eq.$CHAMP_SIRET")
attendu "$code" "lecture de l'exigence du SIRET" 200
if [ "$(jq -r 'length' "$CORPS")" = "0" ]; then
	code=$(curl -s -o "$CORPS" -w '%{http_code}' -X POST "$API/rest/v1/workflow_transition_required_common_fields" \
		-H "apikey: $ANON_KEY" -H "Authorization: Bearer $JETON_ADMIN_6B" -H 'Content-Type: application/json' \
		-H 'Prefer: return=minimal' \
		-d "$(jq -nc --arg t "$TRANSITION_SIGNATURE" --arg f "$CHAMP_SIRET" '{transition_id: $t, common_field_id: $f}')")
	attendu "$code" "exigence du SIRET sur « Négociation → Signature »" 201
fi
info "Source : ${#CHAMPS[@]} champs, ${#REGLES[@]} règles, 1 exigence et le SIRET exigé vers Signature — prête à copier"


# CRM-133 T4 (docs/SPEC-seed.md §39, docs/SPEC-workflow-engine.md §7 sexies.6) : la description du nœud « Prospection » et
# la surcharge de description de l'étape « Négociation » du workflow par défaut. POSÉES AVANT LA COPIE (section 7), comme
# l'exigence du SIRET (décision 855) : la composition photographie la surcharge, et une surcharge écrite après la copie
# ferait diverger la source au rejeu. Sous la clé de service, par la même mise à jour que les écrans de Réglages
# (§39.2) ; chaque écriture n'a lieu que si la colonne diffère du texte attendu (§39.3) : le seed converge en deux passages.
# Le nœud « Négociation » n'en porte AUCUNE : l'étape démontre une surcharge sans description de nœud, « Prospection » une
# description de nœud sans surcharge (§39.1).
NOEUD_PROSPECTION_DESC='5eed0000-0000-4000-8000-000000000041'
ETAPE_NEGOCIATION_DESC='5eed0000-0000-4000-8000-000000000063'
DESCRIPTION_PROSPECTION='Premier contact établi : le besoin du client reste à qualifier.'
DESCRIPTION_NEGOCIATION='Proposition chiffrée envoyée : le client en discute les termes et le budget.'
code=$(api GET "/rest/v1/workflow_nodes_catalog?select=description&id=eq.$NOEUD_PROSPECTION_DESC")
attendu "$code" "lecture de la description du nœud « Prospection »" 200
if [ "$(jq -r '.[0].description // ""' "$CORPS")" != "$DESCRIPTION_PROSPECTION" ]; then
	code=$(api PATCH "/rest/v1/workflow_nodes_catalog?id=eq.$NOEUD_PROSPECTION_DESC" -H 'Prefer: return=minimal' \
		-d "$(jq -nc --arg d "$DESCRIPTION_PROSPECTION" '{description: $d}')")
	attendu "$code" "description du nœud « Prospection »" 204
fi
code=$(api GET "/rest/v1/workflow_steps?select=description_override&id=eq.$ETAPE_NEGOCIATION_DESC")
attendu "$code" "lecture de la surcharge de description de « Négociation »" 200
if [ "$(jq -r '.[0].description_override // ""' "$CORPS")" != "$DESCRIPTION_NEGOCIATION" ]; then
	code=$(api PATCH "/rest/v1/workflow_steps?id=eq.$ETAPE_NEGOCIATION_DESC" -H 'Prefer: return=minimal' \
		-d "$(jq -nc --arg d "$DESCRIPTION_NEGOCIATION" '{description_override: $d}')")
	attendu "$code" "surcharge de description de l'étape « Négociation »" 204
fi

# --- 7. Copie vers un track — docs/SPEC-workflow-engine.md §4.10 --------------------------------
# Cette section n'écrit **aucune** ligne directement : elle appelle `copy_workflow_to_track`, la
# véritable fonction du produit, par la véritable route — l'appel RPC de l'API REST. `CLAUDE.md` §8
# l'exige : « une inscription doit utiliser le véritable flux applicatif ».
#
# Quatre différences avec les sections précédentes, et toutes voulues.
#
# 1. **Le jeton employé est celui de l'administrateur seedé, obtenu par la vraie route de
#    connexion**, et non la clé de service. La fonction exige `app.is_workspace_admin`, qui lit
#    `auth.uid()` : la clé de service n'a pas de `sub`, `auth.uid()` y est nul, et l'appel serait
#    refusé par `workflow_not_found`. Ce n'est pas un obstacle contourné, c'est la garde qui
#    fonctionne — et le seed la traverse comme un administrateur le ferait.
#
# 2. **La convergence est vérifiée avant d'agir**, et non obtenue par un upsert : la fonction crée
#    toujours une ligne neuve. Le seed sélectionne sa candidate par le nom déclaré, avec repli sur
#    une dérivation unique ; un état ambigu est refusé et aucune copie utilisateur n'est détruite.
#
#    DÉFAUT RÉEL CORRIGÉ ICI PAR `CRM-033` — INC-041. La recherche portait sur la source **et** le
#    track. MESURÉ, reproductible en quatre gestes : le `track_id` de la copie déplacé à la main, la
#    recherche ne la trouvait plus et le seed en créait une **seconde**. Le contrat en déclare une ;
#    le seed en laissait deux, sans erreur ni avertissement. Il était idempotent sans être
#    convergent — troisième forme de la décision 57, la première sur un seed.
#
#    Le track est **ramené** à la valeur déclarée plutôt que de servir de critère de recherche.
#    Une dérivation supplémentaire est préservée conformément à la décision 300.
#
# 3. **`prospection` suit la copie**, et non le workflow global (docs/SPEC-workflow-engine.md
#    §4.12.7). Sans ce rattachement, le cas accepté le plus intéressant de la règle de `CRM-033` — un
#    workflow `track` sur un channel de **son** track — serait documenté sans être démontrable.
#
#    L'ordre des trois gestes n'est pas indifférent : le channel est d'abord rendu au workflow
#    global, ce qui **libère** la copie, puis la copie est ramenée à son track déclaré, puis le
#    channel la rejoint. Rattacher d'abord ferait refuser la convergence par le trigger de
#    `CRM-033`, qui interdit de déplacer un workflow sous ses occupants — la garde fonctionnant, le
#    seed la traverse dans le bon ordre plutôt que de la contourner.
#
# 4. **LA SÉQUENCE DES TROIS GESTES EST DÉSORMAIS CONDITIONNELLE** — `CRM-046`, décision 221,
#    docs/SPEC-seed.md §9.2.
#
#    Le premier des trois — la libération — ramène `prospection` au workflow global. Tant qu'aucune
#    card n'y vivait, le geste était gratuit ; dès qu'une card l'occupe, la clé étrangère composite
#    `cards (channel_id, workflow_id)` le refuse en `23503`. Or il n'a d'objet que si la copie doit
#    réellement bouger.
#
#    La séquence n'est donc jouée que si la copie **diverge** de son contrat — portée, track, nom,
#    défaut, archivage — ou si le channel ne la suit pas. Sur une base conforme, la section ne fait
#    AUCUNE écriture et le dit. Sur une base neuve, la copie n'existe pas : elle est créée par la
#    fonction du produit, puis le channel la rejoint — et aucune card n'existe encore, la section
#    8 ter venant après.
#
#    IL SUBSISTE UN CAS D'ÉCHEC LÉGITIME, et le seed le NOMME au lieu de laisser lire un `23503`
#    brut : une copie déplacée à la main **et** des cards dans `prospection`. La réparation exige
#    alors de déplacer le workflow d'un channel peuplé, ce qu'INC-046 interdit et doit interdire.

echo
say "7. Copie du workflow vers un track"

JETON_ADMIN=$(sso_jeton_interne "$API" "$ANON_KEY" 'admin@p2enjoy.test' || true)
[ -n "$JETON_ADMIN" ] || die "connexion de l'administrateur seedé impossible : la copie ne peut pas
        être créée par la véritable route."

# Rend le code HTTP d'un appel effectué avec le jeton RÉEL de l'administratrice.
#
# ELLE EST DÉFINIE ICI, ET NON PLUS À LA SECTION 8 SEXIES qui l'a introduite : la section 8
# quinquies en a besoin depuis la décision 376 pour retirer `…d4` comme un modérateur le ferait.
# La dupliquer aurait garanti que les deux copies divergent.
api_admin() {
	local method=$1 chemin=$2
	shift 2
	curl -s -o "$CORPS" -w '%{http_code}' -X "$method" "$API$chemin" \
		-H "apikey: $(env_get "$ENV_FILE" ANON_KEY)" \
		-H "Authorization: Bearer $JETON_ADMIN" \
		-H 'Content-Type: application/json' \
		"$@"
}

# L'état réel est relu AVANT toute écriture — décision 221. Trois questions, et leurs réponses
# décident de tout ce qui suit : combien de copies existent, laquelle est conforme à son contrat, et
# le channel la suit-il déjà.
code=$(api GET "/rest/v1/workflows?select=id,scope,track_id,name,is_default,archived_at,source_composition_fingerprint&derived_from_workflow_id=eq.$WF_ID&order=created_at")
attendu "$code" "recherche d'une copie existante" 200
COPIES_DERIVEES=$(cat "$CORPS")
selectionner_copie_seed "$CORPS"
copie_id=$copie_selectionnee

empreinte_copie=''
[ -z "$copie_id" ] || empreinte_copie=$(jq -r --arg id "$copie_id" \
	'.[] | select(.id == $id) | .source_composition_fingerprint // empty' <<< "$COPIES_DERIVEES")

composition_conforme='non'
composition_cible_verifiee='non'
if [ -n "$copie_id" ]; then
	code=$(api GET "/rest/v1/workflow_derivations?workflow_id=eq.$copie_id&select=source_modified_since_copy")
	attendu "$code" "comparaison de composition de la copie seedée" 200
	composition_conforme=$(jq -r \
		'if length == 1 and .[0].source_modified_since_copy == false then "oui" else "non" end' \
		"$CORPS")
fi

# `source_modified_since_copy` ne juge que la SOURCE. Une cible dont un libellé, une option, une
# règle ou une exigence aurait été modifié à compte constant passerait donc ce premier contrôle.
# Pour la seule fixture sélectionnée, les compositions normalisées doivent rester égales. Une
# divergence moderne est refusée avant toute écriture sur la cible : le seed ne s'approprie jamais
# une adaptation en la réécrivant silencieusement (décision 303).
if [ -n "$copie_id" ] && [ "$composition_conforme" = 'oui' ]; then
	verifier_composition_copie_seed "$copie_id"
	composition_cible_verifiee='oui'
fi

# DEUX CONFORMITÉS, ET NON UNE — défaut réel trouvé par `scripts/verify-seed-demo.sh`, décision 225.
#
# Conditionner TOUTE la réparation à la conformité de la copie fait perdre la convergence pour
# toute dérive : un nom modifié à la main n'était plus rattrapé dès qu'une card occupait
# « prospection ». Or une seule des colonnes du contrat exige de libérer le channel.
#
#   * `scope` et `track_id` — les DÉPLACER exige que le channel ne suive plus la copie : le trigger
#     de `CRM-033` interdit de déplacer un workflow sous ses occupants, et la clé composite refuse
#     de rendre le channel au workflow global si des cards y vivent. C'est le seul cas bloqué ;
#   * `name`, `is_default` et `archived_at` — leur convergence n'exige RIEN. Elle est faite
#     inconditionnellement, comme avant `CRM-046`.
copie_placee=$(jq -r --arg id "$copie_id" --arg tr "$WF_COPIE_TRACK" \
	'[.[] | select(.id == $id)] |
	 if length == 1 and .[0].scope == "track" and .[0].track_id == $tr
	 then "oui" else "non" end' <<< "$COPIES_DERIVEES")

# Une copie historique vide doit repasser par le vrai geste de copie. Une empreinte moderne
# divergente n'est jamais reconstruite automatiquement. Pour la fixture legacy, le seed ne retire
# que ses deux cards stables, uniquement sans formulaire, commentaire utilisateur, activité métier
# dans leur timeline ni card étrangère. Toute donnée inconnue transforme la réparation en refus
# explicite, jamais en perte silencieuse.
if [ -n "$copie_id" ] && [ "$composition_conforme" != 'oui' ]; then
	[ -z "$empreinte_copie" ] || die "la copie seedée porte une empreinte moderne mais sa source a
        divergé : refus de la reconstruire automatiquement. Inspecter $copie_id ou repartir d'une
        base locale neuve par ./resetMe.sh."

	code=$(api GET "/rest/v1/form_fields?workflow_id=eq.$copie_id&select=id&limit=1")
	attendu "$code" "absence de formulaire dans l'ancienne copie seedée" 200
	[ "$(jq -r 'length' "$CORPS")" -eq 0 ] || die "la copie legacy $copie_id porte déjà un
        formulaire : elle n'est pas reconstruite automatiquement pour ne perdre aucune adaptation."

	# `CRM-111` T2.4.3 : le workflow d'une affaire est celui de ses RATTACHEMENTS (docs/SPEC-rattachements.md §5) ;
	# l'inventaire les lit, et désigne l'affaire par `card_id`.
	code=$(api GET "/rest/v1/card_placements?workflow_id=eq.$copie_id&select=id:card_id")
	attendu "$code" "inventaire des cards avant recréation de la copie seedée" 200
	cards_copie=$(cat "$CORPS")
	if jq -e '[.[] | select(.id != "5eed0000-0000-4000-8000-0000000000ca" and
	                       .id != "5eed0000-0000-4000-8000-0000000000cb")] | length > 0' \
		<<< "$cards_copie" >/dev/null; then
		die "la copie seedée a divergé mais porte une card non détenue par le seed. Elle n'est pas
	        recréée automatiquement : sauvegarder ou déplacer cette card, puis relancer le seed."
	fi

	code=$(api GET "/rest/v1/card_placements?card_id=in.(5eed0000-0000-4000-8000-0000000000ca,5eed0000-0000-4000-8000-0000000000cb)&select=id:card_id,workflow_id")
	attendu "$code" "propriété des identifiants de cards avant recréation de la copie seedée" 200
	if jq -e --arg copie "$copie_id" 'any(.[]; .workflow_id != $copie)' "$CORPS" >/dev/null; then
		die "au moins une card seedée de la copie existe dans un autre workflow. Sa propriété est
	        ambiguë : aucune reconstruction ni réaffectation automatique — décision 300."
	fi

	for card_seedee in 5eed0000-0000-4000-8000-0000000000ca 5eed0000-0000-4000-8000-0000000000cb; do
		code=$(api GET "/rest/v1/card_comments?card_id=eq.$card_seedee&select=id&limit=1")
		attendu "$code" "absence de commentaire utilisateur avant recréation de la copie" 200
		[ "$(jq -r 'length' "$CORPS")" -eq 0 ] || die "la card seedée $card_seedee porte un
	        commentaire : la copie divergente n'est pas recréée pour ne pas perdre cette parole."

		code=$(api GET "/rest/v1/card_events?card_id=eq.$card_seedee&select=type,actor_id")
		attendu "$code" "timeline de la card seedée avant recréation de la copie" 200
		if ! jq -e 'length == 0 or
			(length == 1 and .[0].type == "created" and .[0].actor_id == null)' \
			"$CORPS" >/dev/null; then
			die "la card seedée $card_seedee porte une activité métier dans sa timeline. La cascade
	        la détruirait : aucune reconstruction automatique — décision 305."
		fi
	done

	# Les affaires sont désignées par leurs identifiants, inventoriés plus haut sur leurs rattachements : un filtre sur
	# le workflow ne porte plus sur `cards` (`CRM-111` T2.4.3).
	code=$(api DELETE "/rest/v1/cards?id=in.(5eed0000-0000-4000-8000-0000000000ca,5eed0000-0000-4000-8000-0000000000cb)")
	attendu "$code" "retrait des seules cards seedées avant vraie recopie" 200 204
	warn "Copie historique sans formulaire : ses seules fixtures sont retirées avant vraie recopie"
fi

code=$(api GET "/rest/v1/channels?id=eq.$WF_COPIE_CHANNEL&select=workflow_id")
attendu "$code" "relecture du rattachement de prospection" 200
channel_wf=$(jq -r '.[0].workflow_id // empty' "$CORPS")

# LE CHEMIN COURT, et c'est celui de toute base dont la copie est BIEN PLACÉE : sa portée et son
# track sont conformes, et le channel la suit. La libération ci-dessous ramènerait `prospection` au
# workflow global, ce que la clé étrangère composite refuse dès qu'une card l'occupe (§9.2, mesuré).
# Les trois autres colonnes sont convergées juste après, hors de cette branche.
if [ "$copie_placee" = 'oui' ] && [ "$composition_conforme" = 'oui' ] \
	&& [ -n "$copie_id" ] && [ "$channel_wf" = "$copie_id" ]; then
	info "Copie conforme et prospection la suit déjà : AUCUNE écriture (convergence par état, §9.2)"
	info "Copie : ${#ETAPES[@]} étapes et ${#TRANSITIONS[@]} transitions reprises, lignage renseigné"
	WF_COPIE_ID="$copie_id"
else
	# Quelque chose diverge. La réparation exige de déplacer le workflow de `prospection`, ce que
	# la clé composite refuse si des cards l'occupent. Le cas est NOMMÉ plutôt que laissé à un
	# `23503` brut — INC-046, docs/SPEC-seed.md §9.2.
	code=$(api GET "/rest/v1/card_placements?channel_id=eq.$WF_COPIE_CHANNEL&select=id&limit=1")
	attendu "$code" "recherche de cards dans prospection avant réparation" 200
	if [ "$(jq -r 'length' "$CORPS")" -gt 0 ]; then
		die "la copie de portée track est MAL PLACÉE — portée ou track divergents — et des cards
        occupent « prospection ». Réparer exigerait de déplacer le workflow d'un channel peuplé, ce que la clé étrangère
        composite « cards_channel_id_workflow_id_fkey » refuse — INC-046, docs/SPEC-seed.md §9.2.
        Copies trouvées : $copies_total, bien placée : $copie_placee, channel sur : ${channel_wf:-aucun}.
        Rétablir le rattachement à la main, ou repartir d'une base neuve par ./resetMe.sh."
	fi
	warn "Portée, track ou rattachement divergents : la séquence de réparation est jouée (§9.2)"

	# Le channel est rendu au workflow global : la copie doit être **libre** pour que son track
	# puisse être ramené à la valeur déclarée.
	code=$(api PATCH "/rest/v1/channels?id=eq.$WF_COPIE_CHANNEL" \
		-H 'Prefer: return=representation' \
		-d "$(jq -nc --arg wf "$WF_ID" '{workflow_id: $wf}')")
	attendu "$code" "libération du channel $WF_COPIE_CHANNEL avant convergence de la copie" 200

	if [ -n "$copie_id" ] && [ "$composition_conforme" != 'oui' ]; then
		code=$(api DELETE "/rest/v1/workflows?id=eq.$copie_id")
		attendu "$code" "retrait de la copie seedée à recomposer par la vraie RPC" 200 204
		warn "Copie $copie_id retirée : son empreinte était absente ou divergente"
		copie_id=''
	fi

	if [ -n "$copie_id" ]; then
		# Convergence : la copie retrouvée est **ramenée** à son track et à son nom déclarés. C'est ce
		# qui manquait, et ce qui faisait naître une seconde copie (INC-041).
		code=$(api PATCH "/rest/v1/workflows?id=eq.$copie_id" \
			-H 'Prefer: return=representation' \
			-d "$(jq -nc --arg tr "$WF_COPIE_TRACK" --arg nom "$WF_COPIE_NOM" \
			      '{scope: "track", track_id: $tr, name: $nom, is_default: false, archived_at: null}')")
		attendu "$code" "convergence de la copie $WF_COPIE_NOM" 200
		info "Copie déjà présente : $WF_COPIE_NOM — ramenée à son contrat (seed convergent)"
	else
		copie_id=$(curl -s -X POST "$API/rest/v1/rpc/copy_workflow_to_track" \
			-H "apikey: $(env_get "$ENV_FILE" ANON_KEY)" \
			-H "Authorization: Bearer $JETON_ADMIN" \
			-H 'Content-Type: application/json' \
			-d "$(jq -nc --arg wf "$WF_ID" --arg tr "$WF_COPIE_TRACK" --arg nom "$WF_COPIE_NOM" \
			      '{workflow_id: $wf, track_id: $tr, new_name: $nom}')" \
			| jq -r 'if type == "string" then . else empty end')
		[ -n "$copie_id" ] || die "l'appel à copy_workflow_to_track n'a rendu aucun identifiant."
		info "$WF_COPIE_NOM — créée par copy_workflow_to_track, portée track"
	fi

	info "Copie : ${#ETAPES[@]} étapes et ${#TRANSITIONS[@]} transitions reprises, lignage renseigné"

	# `prospection` rejoint la copie : un workflow de portée `track` sur un channel de **son** track,
	# cas accepté de la règle de `CRM-033` (docs/SPEC-workflow-engine.md §4.12.7).
	code=$(api PATCH "/rest/v1/channels?id=eq.$WF_COPIE_CHANNEL" \
		-H 'Prefer: return=representation' \
		-d "$(jq -nc --arg wf "$copie_id" '{workflow_id: $wf}')")
	attendu "$code" "rattachement de prospection à la copie de portée track" 200
	WF_COPIE_ID="$copie_id"
fi

[ -n "$WF_COPIE_ID" ] || die "la copie de portée track n'a pas d'identifiant à l'issue de la
        section 7 : les cards du workflow dérivé ne peuvent pas être posées (docs/SPEC-seed.md §9.4)."

# Convergence des trois colonnes qui n'exigent AUCUNE libération — décision 225. Elle est faite
# quel que soit le chemin emprunté ci-dessus : un nom modifié à la main, une copie archivée ou
# promue par défaut sont rattrapés même lorsque des cards occupent « prospection ».
#
# `scope` et `track_id` ne sont PAS de ce lot : les déplacer est le seul geste que la clé composite
# et le trigger de `CRM-033` peuvent refuser, et il vit dans la branche de réparation ci-dessus.
code=$(api PATCH "/rest/v1/workflows?id=eq.$WF_COPIE_ID" \
	-H 'Prefer: return=representation' \
	-d "$(jq -nc --arg nom "$WF_COPIE_NOM" '{name: $nom, is_default: false, archived_at: null}')")
attendu "$code" "convergence du nom, du défaut et de l'archivage de la copie" 200

info "prospection suit $WF_COPIE_NOM — les cinq autres channels suivent le workflow global"

# CRM-133 T4 (docs/SPEC-seed.md §39.3) : la copie porte la surcharge de « Négociation », posée avant elle. Une base seedée
# avant CRM-133 a une copie faite SANS la surcharge : le seed ne la réécrit pas (la copie diverge alors de sa source) ; il
# le dit, et `./resetMe.sh` la reconstruit — comme le SIRET d'avant la décision 895.
code=$(api GET "/rest/v1/workflow_steps?workflow_id=eq.$WF_COPIE_ID&select=description_override,workflow_nodes_catalog(key)")
attendu "$code" "lecture de la surcharge de description de la copie" 200
[ "$(jq -r '.[] | select(.workflow_nodes_catalog.key == "negociation") | .description_override // ""' "$CORPS")" = "$DESCRIPTION_NEGOCIATION" ] \
	|| warn "l'étape « Négociation » de la copie « $WF_COPIE_NOM » ne porte pas la surcharge de description : base seedée avant CRM-133 — la copie diverge de sa source ; ./resetMe.sh la reconstruit"
info "Descriptions d'étape : le nœud « Prospection » décrit, l'étape « Négociation » surchargée, la copie aussi — CRM-133, docs/SPEC-seed.md §39"

# --- 8. Vérification du formulaire réellement copié — CRM-018, décision 293 --------------------
# Cette section ne fabrique aucune composition dérivée. Elle constate que le vrai geste de copie a
# remappé chaque famille. Une copie ancienne sans empreinte est traitée plus haut par le chemin de
# recréation seedé ; une copie utilisateur n'est jamais complétée ici par des insertions directes.

echo
say "8. Formulaire et exigences de la copie"

code=$(api GET "/rest/v1/form_fields?workflow_id=eq.$WF_COPIE_ID&select=id,key")
attendu "$code" "lecture des champs remappés de la copie" 200
CHAMPS_COPIE=$(cat "$CORPS")
[ "$(jq -r 'length' <<< "$CHAMPS_COPIE")" -eq "${#CHAMPS[@]}" ] || \
	die "la copie ne porte pas les ${#CHAMPS[@]} champs attendus : reset local requis, CRM-018."
[ "$(jq -r '[.[].id] | unique | length' <<< "$CHAMPS_COPIE")" -eq "${#CHAMPS[@]}" ] || \
	die "la copie porte des identifiants de champ dupliqués : invariant CRM-018 rompu."

code=$(api GET "/rest/v1/form_field_rules?workflow_id=eq.$WF_COPIE_ID&select=field_id,step_id")
attendu "$code" "lecture des règles remappées de la copie" 200
[ "$(jq -r 'length' "$CORPS")" -eq "${#REGLES[@]}" ] || \
	die "la copie ne porte pas les ${#REGLES[@]} règles attendues : invariant CRM-018 rompu."

code=$(api GET "/rest/v1/workflow_transitions?workflow_id=eq.$WF_COPIE_ID&select=id,workflow_transition_required_fields(field_id)")
attendu "$code" "lecture de l'exigence remappée de la copie" 200
[ "$(jq -r '[.[].workflow_transition_required_fields[]?] | length' "$CORPS")" -eq 1 ] || \
	die "la copie doit porter exactement une exigence de transition remappée — CRM-018."

if jq -e --argjson source "$(printf '%s\n' "${CHAMPS[@]}" | cut -d'|' -f1 | jq -Rsc 'split("\n")[:-1]')" \
	'$source as $ids_source | any(.[]; .id as $id | ($ids_source | index($id)) != null)' \
	<<< "$CHAMPS_COPIE" >/dev/null; then
	die "la copie partage au moins un identifiant de champ avec sa source — CRM-018."
fi
[ "$composition_cible_verifiee" = 'oui' ] || verifier_composition_copie_seed "$WF_COPIE_ID"
info "Copie : ${#CHAMPS[@]} champs, ${#REGLES[@]} règles et 1 exigence, tous remappés"

# --- 8 bis. Droits fins par track et par channel — docs/SPEC-seed.md §2.11 ---------------------
# Posés par la véritable API REST avec la clé de service, comme tout le reste du seed. La clé de
# service est employée ici pour la même raison qu'aux sections précédentes : l'écriture par un
# **administrateur** est possible depuis `CRM-012` (§4.1), mais le seed doit pouvoir s'appliquer
# sur une base où aucun compte n'est encore connecté. Le geste d'administration réel est prouvé
# hors du seed, par `e2e/api/droits-fins.spec.ts` avec le jeton de l'administratrice.
#
# La clé primaire est le couple `(cible, utilisateur)` : `merge-duplicates` rend l'application
# convergente, un rejeu ne crée aucun doublon et corrige un `access` divergent.

echo
say "8 bis. Droits fins par track et par channel"

for ligne in "${DROITS_FINS[@]}"; do
	IFS='|' read -r table cible compte acces <<< "$ligne"

	case "$table" in
		track_members)   colonne=track_id ;;
		channel_members) colonne=channel_id ;;
		*) die "table de droit fin inconnue « $table » — corrigez DROITS_FINS." ;;
	esac

	charge=$(jq -nc --arg colonne "$colonne" --arg cible "$cible" --arg u "$compte" \
	               --arg a "$acces" \
	     '{($colonne): $cible, user_id: $u, access: $a}')

	code=$(api POST "/rest/v1/$table" \
		-H 'Prefer: return=representation,resolution=merge-duplicates' \
		-d "$charge")
	attendu "$code" "droit fin $table ${cible: -3} → ${compte: -3}" 200 201

	printf '  %-16s %-6s %s\n' "$table" "${cible: -3}" "$acces"
done
info "Droits fins : ${#DROITS_FINS[@]} — une ligne par situation de la matrice (docs/SPEC-permissions-rls.md §2.2)"
info "Farida Nowak (viewer) ne voit plus « Conseil & IA », mais voit « Prospection » : le droit"
info "de channel rouvre ce que le droit de track ferme. Camille Aubert (admin) voit tout."

# --- 8 bis bis. Points de checklist du workflow par défaut — CRM-068 T3a, docs/SPEC-seed.md §28.1 ----------------------------
# @spec CRM-068 (docs/BACKLOG.md) — tranche T3a : trois points d'étape sur le workflow par défaut, sans exigence
#       (docs/SPEC-checklists.md §6, décision 755 ; docs/SPEC-seed.md §28)
#
# POSÉS AVANT LES CARDS, ET C'EST CE QUI REND LE JEU CONVERGENT. Le déclencheur de la base ajoute les points d'une étape au
# rattachement qui y entre ; la convergence des cards réécrit l'étape à chaque passage. Posés après, ils manquaient aux
# affaires d'un premier passage et apparaissaient au second (mesuré le 2026-10-26). Posés ici, chaque affaire du jeu entrée
# en Prospection ou en Relance les porte dès le premier passage. Écrits sous le jeton de l'administratrice (§28.2).
JETON_ADMIN_CK_DEFAUT=$(sso_jeton_interne "$API" "$ANON_KEY" 'admin@p2enjoy.test' || true)
[ -n "$JETON_ADMIN_CK_DEFAUT" ] || die "connexion de l'administratrice impossible : les points d'étape s'écrivent sous son
        jeton (docs/SPEC-seed.md §28.2)."
for ligne in "61|5eed0000-0000-4000-8000-000000000061|Besoin confirmé|1" "62|5eed0000-0000-4000-8000-000000000061|Décideur identifié|2" \
	"63|5eed0000-0000-4000-8000-000000000062|Proposition envoyée|1"; do
	IFS='|' read -r suffixe etape libelle position <<< "$ligne"
	id="5eed0000-0000-4000-8000-0000000c68$suffixe"
	code=$(api GET "/rest/v1/workflow_step_checklist_items?select=id&id=eq.$id")
	attendu "$code" "lecture du point « $libelle »" 200
	[ "$(jq -r 'length' "$CORPS")" != "0" ] && continue
	code=$(curl -s -o "$CORPS" -w '%{http_code}' -X POST "$API/rest/v1/workflow_step_checklist_items" \
		-H "apikey: $ANON_KEY" -H "Authorization: Bearer $JETON_ADMIN_CK_DEFAUT" -H 'Content-Type: application/json' \
		-d "$(jq -nc --arg id "$id" --arg e "$etape" --arg l "$libelle" --argjson p "$position" \
			'{id: $id, workspace_id: "5eed0000-0000-4000-8000-000000000001", workflow_id: "5eed0000-0000-4000-8000-000000000051",
			  step_id: $e, label: $l, position: $p}')")
	attendu "$code" "point « $libelle » du workflow par défaut" 201
done

# --- 8 ter. Cards — docs/SPEC-cards.md §9 ------------------------------------------------------
# Mêmes règles que les sections précédentes : véritable API REST, clé de service, écriture
# convergente sur la clé primaire.
#
# Cette section vient **après** la copie de la section 7, et l'ordre n'est pas indifférent : à froid,
# `prospection` rejoint d'abord le workflow dérivé, puis seulement ses deux cards sont insérées. Au
# rejeu, les sections 4 et 7 conservent ce rattachement à l'identique ; la clé composite de
# `CRM-040` interdirait de le faire osciller sous les cards (INC-046).
#
# `workflow_id` vaut `$WF_ID` — le workflow **global** — pour les douze lignes de `CARDS`; leurs
# channels le suivent tous. Les deux lignes de `CARDS_DERIVE` résolvent au contraire
# `$WF_COPIE_ID` et les étapes de la copie avant leur écriture : aucune identité dérivée n'est figée
# dans le contrat, et la clé composite refuserait tout mélange en `23503`.

echo
say "8 ter. Cards"

# Poser UNE card du workflow global à partir d'une ligne de contrat.
#
# Extraite du corps de boucle par `CRM-046` tranche 2 (docs/SPEC-seed.md §9.11) : la section
# 8 ter ter pose vingt-six cards de plus, avec exactement le même contrat et exactement la même
# écriture. Recopier le corps aurait créé deux chemins d'écriture divergents pour une même table —
# le premier défaut que corrigerait la première évolution du contrat.
poser_card_globale() {
	local ligne="$1"
	local id channel etape titre owner montant devise position action echeance archive corbeille
	local owner_json montant_json action_json echeance_json archive_json corbeille_json charge code etat

	IFS='|' read -r id channel etape titre owner montant devise position action echeance archive corbeille <<< "$ligne"

	[ "$owner"     = '-' ] && owner_json='null'     || owner_json=$(jq -nc --arg v "$owner" '$v')
	[ "$montant"   = '-' ] && montant_json='null'   || montant_json=$montant
	[ "$action"    = '-' ] && action_json='null'    || action_json=$(jq -nc --arg v "$action" '$v')
	[ "$echeance"  = '-' ] && echeance_json='null'  || echeance_json=$(jq -nc --arg v "$echeance" '$v')
	[ "$archive"   = '-' ] && archive_json='null'   || archive_json=$(jq -nc --arg v "$archive" '$v')
	[ "$corbeille" = '-' ] && corbeille_json='null' || corbeille_json=$(jq -nc --arg v "$corbeille" '$v')

	charge=$(jq -nc --arg id "$id" --arg ws "$WS_ID" --arg ch "$channel" --arg wf "$WF_ID" \
	               --arg etape "$etape" --arg titre "$titre" --arg devise "$devise" \
	               --argjson position "$position" --argjson owner "$owner_json" \
	               --argjson montant "$montant_json" --argjson action "$action_json" \
	               --argjson echeance "$echeance_json" --argjson archive "$archive_json" \
	               --argjson corbeille "$corbeille_json" --argjson description "$(description_json "$id")" \
	     '{id: $id, workspace_id: $ws, channel_id: $ch, workflow_id: $wf, current_step_id: $etape,
	       title: $titre, description: $description, owner_id: $owner, amount: $montant, currency: $devise,
	       position: $position, next_action: $action, next_action_at: $echeance,
	       created_by: "5eed0000-0000-4000-8000-000000000011",
	       archived_at: $archive, deleted_at: $corbeille}')

	# `CRM-111` T2.4.5 : l'affaire, puis son rattachement (décisions 746 et 770). La clé de service pose l'une puis
	# l'autre. RÉVISÉ PAR `CRM-111` T3 (migration 0148, qui retire l'index « un rattachement par affaire ») : le
	# rattachement converge sur la clé `(card_id, channel_id)`. LIMITE NOMMÉE : la clé de service ne retire aucun
	# rattachement (décision 746) ; une preuve qui laisserait une affaire du seed rattachée ailleurs lui ferait gagner un
	# second rattachement au rejeu — d'où les affaires jetables des preuves de `CRM-111` T3.
	local charge_affaire charge_rattachement adresse
	charge_affaire=$(jq -c '{id, workspace_id, title, description, currency, created_by, deleted_at}' <<< "$charge")
	charge_rattachement=$(jq -c '{card_id: .id, workspace_id, channel_id, workflow_id, current_step_id, owner_id,
	                              amount, position, next_action, next_action_at, archived_at, created_by}' <<< "$charge")
	code=$(api POST /rest/v1/cards \
		-H 'Prefer: return=representation,resolution=merge-duplicates' \
		-d "$charge_affaire")
	attendu "$code" "création de la card ${titre:0:28}" 200 201
	adresse=$(jq -r '.[0].email_local_part // "?"' "$CORPS")
	code=$(api POST "/rest/v1/card_placements?on_conflict=card_id,channel_id" \
		-H 'Prefer: return=minimal,resolution=merge-duplicates' \
		-d "$charge_rattachement")
	attendu "$code" "rattachement de la card ${titre:0:28}" 200 201

	if   [ "$corbeille" != '-' ]; then etat='corbeille'
	elif [ "$archive"   != '-' ]; then etat='archivée'
	else                               etat='active'
	fi
	printf '  %-36s %-10s %s\n' "${titre:0:36}" "$etat" "$adresse"
}

for ligne in "${CARDS[@]}"; do
	poser_card_globale "$ligne"
done

info "Cards du workflow global : ${#CARDS[@]}, aux SEPT étapes, dont une archivée et une en corbeille"
info "— docs/SPEC-cards.md §9, étendu par CRM-046 (docs/SPEC-seed.md §9.3)."


# --- 8 ter ter. Volume et données longues — docs/SPEC-seed.md §9.11 ----------------------------
# Ajoutée par `CRM-046` tranche 2. Même contrat, même écriture, même fonction que la section 8 ter :
# ces cards ne sont pas d'une autre nature, elles sont simplement NOMBREUSES et l'une d'elles est
# LONGUE. Le motif de chaque choix — le channel, le compte de vingt-sept, les cinq étapes, la card
# `…d001` — est écrit au-dessus du tableau `CARDS_VOLUME`.

echo
say "8 ter ter. Volume et données longues"

for ligne in "${CARDS_VOLUME[@]}"; do
	poser_card_globale "$ligne"
done

info "Cards de volume : ${#CARDS_VOLUME[@]} dans « maintenance », qui porte désormais VINGT-SEPT cards actives"
info "La première page de la vue liste est PLEINE (25 lignes) et la seconde en porte deux — CRM-042"
info "« $(printf '%s' "${CARDS_VOLUME[0]}" | cut -d'|' -f4 | cut -c1-40)… » porte 128 caractères de titre et 134 de prochaine action"
info "— docs/SPEC-seed.md §9.11 : les données longues et la seconde page cessent d'être substituées."


# --- 8 ter bis. Cards du workflow DÉRIVÉ — docs/SPEC-seed.md §9.3 et §9.4 ----------------------
# Ajoutée par `CRM-046`. Elle est la seule section du seed dont deux clés étrangères sont RÉSOLUES
# À L'EXÉCUTION, et le motif est le produit lui-même : `copy_workflow_to_track` frappe la copie et
# ses sept étapes avec `gen_random_uuid()` (décision 222).
#
# La résolution passe par la **clé de nœud** du catalogue, stable et déclarée en section 5. Elle est
# obtenue par la jointure embarquée de PostgREST sur `workflow_nodes_catalog`, une seule requête
# pour les sept étapes.
#
# SI LA COPIE OU L'ÉTAPE MANQUE, LE SEED ÉCHOUE EN LE DISANT. Poser ces cards sur le workflow global
# rendrait un seed vert et un contrat faux : le board lit les étapes du workflow **du channel**, et
# la card n'apparaîtrait dans aucune colonne.
#
# Cette section vient après la section 8 ter pour une raison de lisibilité seule : rien ne la lie
# aux douze cards du workflow global. Elle vient en revanche nécessairement après la section 7, qui
# établit la copie et le rattachement du channel.

echo
say "8 ter bis. Cards du workflow dérivé"

code=$(api GET "/rest/v1/workflow_steps?workflow_id=eq.$WF_COPIE_ID&select=id,workflow_nodes_catalog(key)")
attendu "$code" "lecture des étapes de la copie de portée track" 200
ETAPES_COPIE=$(cat "$CORPS")

for ligne in "${CARDS_DERIVE[@]}"; do
	IFS='|' read -r id channel cle_noeud titre owner montant devise position action echeance <<< "$ligne"

	etape=$(printf '%s' "$ETAPES_COPIE" | jq -r --arg k "$cle_noeud" \
		'.[] | select(.workflow_nodes_catalog.key == $k) | .id' | head -n 1)
	[ -n "$etape" ] || die "la copie de portée track ne porte aucune étape instanciant le nœud
        « $cle_noeud » : la card « $titre » ne peut pas être posée sans mentir sur son workflow
        (docs/SPEC-seed.md §9.4)."

	[ "$owner"    = '-' ] && owner_json='null'    || owner_json=$(jq -nc --arg v "$owner" '$v')
	[ "$montant"  = '-' ] && montant_json='null'  || montant_json=$montant
	[ "$action"   = '-' ] && action_json='null'   || action_json=$(jq -nc --arg v "$action" '$v')
	[ "$echeance" = '-' ] && echeance_json='null' || echeance_json=$(jq -nc --arg v "$echeance" '$v')

	charge=$(jq -nc --arg id "$id" --arg ws "$WS_ID" --arg ch "$channel" --arg wf "$WF_COPIE_ID" \
	               --arg etape "$etape" --arg titre "$titre" --arg devise "$devise" \
	               --argjson position "$position" --argjson owner "$owner_json" \
	               --argjson montant "$montant_json" --argjson action "$action_json" \
	               --argjson echeance "$echeance_json" --argjson description "$(description_json "$id")" \
	     '{id: $id, workspace_id: $ws, channel_id: $ch, workflow_id: $wf, current_step_id: $etape,
	       title: $titre, description: $description, owner_id: $owner, amount: $montant, currency: $devise,
	       position: $position, next_action: $action, next_action_at: $echeance,
	       created_by: "5eed0000-0000-4000-8000-000000000011",
	       archived_at: null, deleted_at: null}')

	# `CRM-111` T2.4.5 : l'affaire, puis son rattachement (décisions 746 et 770). La clé de service pose l'une puis
	# l'autre. RÉVISÉ PAR `CRM-111` T3 (migration 0148, qui retire l'index « un rattachement par affaire ») : le
	# rattachement converge sur la clé `(card_id, channel_id)`. LIMITE NOMMÉE : la clé de service ne retire aucun
	# rattachement (décision 746) ; une preuve qui laisserait une affaire du seed rattachée ailleurs lui ferait gagner un
	# second rattachement au rejeu — d'où les affaires jetables des preuves de `CRM-111` T3.
	charge_affaire=$(jq -c '{id, workspace_id, title, description, currency, created_by, deleted_at}' <<< "$charge")
	charge_rattachement=$(jq -c '{card_id: .id, workspace_id, channel_id, workflow_id, current_step_id, owner_id,
	                              amount, position, next_action, next_action_at, archived_at, created_by}' <<< "$charge")
	code=$(api POST /rest/v1/cards \
		-H 'Prefer: return=representation,resolution=merge-duplicates' \
		-d "$charge_affaire")
	attendu "$code" "création de la card ${titre:0:28}" 200 201
	adresse=$(jq -r '.[0].email_local_part // "?"' "$CORPS")
	code=$(api POST "/rest/v1/card_placements?on_conflict=card_id,channel_id" \
		-H 'Prefer: return=minimal,resolution=merge-duplicates' \
		-d "$charge_rattachement")
	attendu "$code" "rattachement de la card ${titre:0:28}" 200 201

	printf '  %-36s %-14s %s\n' "${titre:0:36}" "$cle_noeud" "$adresse"
done

info "Cards du workflow dérivé : ${#CARDS_DERIVE[@]}, dans « prospection », à deux étapes distinctes"
info "Leurs workflow_id et current_step_id sont RÉSOLUS, jamais écrits — docs/SPEC-seed.md §9.4"
info "Leurs valeurs de formulaire seront résolues par clé vers les champs réellement copiés (§9.5)"


# --- 8 ter quater. Contacts et organisations — docs/SPEC-contacts.md §5, CRM-060 --------------
#
# CETTE SECTION A ÉTÉ REMONTÉE AVANT « 8 quater. Valeurs de formulaire » PAR LA SOUS-TRANCHE 4d
# (docs/SPEC-contacts.md §13.6), et l'ordre est STRUCTUREL, non cosmétique : le seed pose depuis
# lors une valeur de type `contact` et une de type `user`, que le trigger `app.card_field_values_valider()`
# RÉSOUT (migration 0047). Une valeur écrite avant que son contact n'existe rend `400` /
# `invalid_field_value` — MESURÉ, le seed s'arrêtait là. Elle ne dépend, elle, que des cards, qui
# sont posées plus haut.
#
# DEUX ORGANISATIONS ET TROIS CONTACTS, RATTACHÉS À DES AFFAIRES SEEDÉES. La règle 3 du classement
# (CRM-055) suppose « un contact rattaché à EXACTEMENT UNE card active » — ce contrat est posé
# ici, pour que la tranche suivante ait sa donnée de démonstration.
#
# Identifiants figés (§4 de docs/SPEC-contacts.md, tranche 1) : préfixe `5eed…08`, bloc réservé.
#
# Le seed CONVERGE : les identifiants sont fixes, les insertions sont conditionnées à leur absence.
# Un rejeu ne dédouble ni les organisations, ni les contacts, ni les rattachements.

ORG_SOGEXIA='5eed0000-0000-4000-8000-000000000081'
ORG_ANONYME='5eed0000-0000-4000-8000-000000000082'
# TROISIÈME ORGANISATION, SANS AUCUN CONTACT — CRM-060 tranche 4b, docs/SPEC-contacts.md §11.7.
# Sans elle, l'état vide de la liste de contacts de la fiche d'organisation (§11.9, cas d) n'est
# démontrable que contre une réponse SUBSTITUÉE, ce que CLAUDE.md §8 proscrit.
ORG_SANS_CONTACT='5eed0000-0000-4000-8000-000000000083'
CONTACT_MARCHAND='5eed0000-0000-4000-8000-000000000091'
CONTACT_DUPONT='5eed0000-0000-4000-8000-000000000092'
CONTACT_ELISE='5eed0000-0000-4000-8000-000000000093'

# `id|workspace_id|name|domain|website`
#
# TROIS ORGANISATIONS, ET CHACUNE EXERCE UN CAS DE LA FICHE — CRM-060 tranche 4b,
# docs/SPEC-contacts.md §11.7 :
#
#   * Sogexia porte un domaine ET un site web : c'est la seule qui rend le LIEN externe du §11.5.
#     Sans ce `website`, ce lien n'est jamais rendu et la capture ne le montre pas ;
#   * Studio Meunier n'a ni domaine ni site : ses deux valeurs restent VIDES (§11.9, cas b) ;
#   * Comptoir Vasseur n'a AUCUN contact : elle seule exerce l'état vide de la liste de contacts
#     (§11.9, cas d). Depuis CRM-114, c'est aussi l'organisation que SEUL l'onglet « Organisations »
#     rend atteignable (aucun contact ne mène à elle) : `e2e/ui/organisations.spec.ts` la lit, avec
#     son compte de contacts à 0 (docs/SPEC-organisations.md §6).
#
# AUCUN COMPTEUR FIGÉ N'EST DÉPLACÉ, et c'est MESURÉ : le contrôle ci-dessous compare à la taille
# du tableau lui-même ; aucun `scripts/verify-*.sh` ne cite `organizations` ; les preuves d'API de
# `e2e/api/contacts.spec.ts` créent leurs PROPRES organisations sondes. Le carnet, qui liste des
# CONTACTS et non des organisations, garde ses trois lignes.
ORGANIZATIONS_SEED=(
	"$ORG_SOGEXIA|$WS_ID|Sogexia|sogexia.example|https://www.sogexia.example"
	"$ORG_ANONYME|$WS_ID|Studio Meunier||"
	"$ORG_SANS_CONTACT|$WS_ID|Comptoir Vasseur|comptoir-vasseur.example|"
)

for entree in "${ORGANIZATIONS_SEED[@]}"; do
	IFS='|' read -r o_id o_ws o_name o_domain o_website <<< "$entree"
	corps=$(jq -nc --arg id "$o_id" --arg ws "$o_ws" --arg n "$o_name" --arg d "$o_domain" \
		--arg w "$o_website" \
		'{id: $id, workspace_id: $ws, name: $n}
		 + (if $d == "" then {} else {domain: $d}  end)
		 + (if $w == "" then {} else {website: $w} end)')
	code=$(api PUT "/rest/v1/organizations?id=eq.$o_id" -H 'Prefer: resolution=merge-duplicates' -d "$corps")
	attendu "$code" "insertion / rattrapage de l'organisation « $o_name »" 201 200 204
done

# `id|workspace_id|organization_id|full_name|email|phone|role_title`
CONTACTS_SEED=(
	"$CONTACT_MARCHAND|$WS_ID|$ORG_SOGEXIA|Léo Marchand|leo.marchand@sogexia.example||Directeur achats"
	"$CONTACT_DUPONT|$WS_ID||Sophie Dupont|sophie@dupont.test||"
	"$CONTACT_ELISE|$WS_ID|$ORG_ANONYME|Élise Fabre||+33 6 12 34 56 78|Cheffe d'atelier"
)

for entree in "${CONTACTS_SEED[@]}"; do
	IFS='|' read -r c_id c_ws c_org c_name c_email c_phone c_role <<< "$entree"
	corps=$(jq -nc --arg id "$c_id" --arg ws "$c_ws" --arg org "$c_org" --arg n "$c_name" \
		--arg e "$c_email" --arg p "$c_phone" --arg r "$c_role" \
		'{id: $id, workspace_id: $ws, full_name: $n}
		 + (if $org == "" then {} else {organization_id: $org} end)
		 + (if $e   == "" then {} else {email: $e}             end)
		 + (if $p   == "" then {} else {phone: $p}             end)
		 + (if $r   == "" then {} else {role_title: $r}        end)')
	code=$(api PUT "/rest/v1/contacts?id=eq.$c_id" -H 'Prefer: resolution=merge-duplicates' -d "$corps")
	attendu "$code" "insertion / rattrapage du contact « $c_name »" 201 200 204
done

# `card_id|contact_id|role`
# Léo Marchand est rattaché à EXACTEMENT UNE affaire active — la card `Migration ERP Sogexia`
# (`…0c2`) sur `grands-comptes`. C'est l'état précis que la règle 3 du classement lira.
# Sophie Dupont est rattachée à une seconde affaire — la card `Refonte intranet Ville de Lyon`
# (`…0c4`), sur un track distinct — sans être une candidate à la règle 3 (aucune boîte connectée
# ne l'attire vers l'affaire), démonstration que le rôle est libre.
CARD_CONTACTS_SEED=(
	"5eed0000-0000-4000-8000-0000000000c2|$CONTACT_MARCHAND|decideur"
	"5eed0000-0000-4000-8000-0000000000c4|$CONTACT_DUPONT|prescripteur"
)

for entree in "${CARD_CONTACTS_SEED[@]}"; do
	IFS='|' read -r rc_card rc_contact rc_role <<< "$entree"
	corps=$(jq -nc --arg ws "$WS_ID" --arg ci "$rc_card" --arg co "$rc_contact" --arg r "$rc_role" \
		'{workspace_id: $ws, card_id: $ci, contact_id: $co, role: $r}')
	code=$(api POST /rest/v1/card_contacts -H 'Prefer: resolution=merge-duplicates' -d "$corps")
	attendu "$code" "rattachement de $rc_contact à $rc_card" 201 200 204
done

# RÉVISÉ par `CRM-071` T5 (décision 51) : l'import du carnet (8 tricies, §33) crée ses propres organisations et contacts,
# vérifiés par sa section. Ce compte porte sur le carnet SEMÉ ICI : ses organisations par leurs identifiants, ses contacts
# hors de la source `import`.
organisations_semees=$(printf '%s\n' "${ORGANIZATIONS_SEED[@]}" | cut -d'|' -f1 | paste -sd, -)
organizations_count=$(curl -s "$API/rest/v1/organizations?select=id&id=in.($organisations_semees)" \
	-H "apikey: $SERVICE_ROLE_KEY" -H "Authorization: Bearer $SERVICE_ROLE_KEY" | jq -r 'length')
# `…a9`, « Régis Anonyme », est le contact du volet RGPD (`CRM-072` T3, §26) : semé plus loin, il n'appartient pas au
# carnet que ce compte vérifie, et le rejeu le trouverait déjà là.
# `CRM-161` T2.b (§55, décision 51) : les contacts de l'espace du seed — « Studio Lumen » a les siens.
contacts_count=$(curl -s "$API/rest/v1/contacts?select=id&workspace_id=eq.$WS_ID&id=neq.5eed0000-0000-4000-8000-0000000000a9&source=neq.import" \
	-H "apikey: $SERVICE_ROLE_KEY" -H "Authorization: Bearer $SERVICE_ROLE_KEY" | jq -r 'length')
# RÉVISÉ par `CRM-146` T3 (docs/SPEC-seed.md §41) : le §41 rattache trois contacts du fichier de salon à deux affaires,
# plus loin ; au rejeu, ils seraient déjà là. Ce compte porte sur les rattachements SEMÉS ICI, par leurs contacts.
contacts_rattaches=$(printf '%s\n' "${CARD_CONTACTS_SEED[@]}" | cut -d'|' -f2 | sort -u | paste -sd, -)
card_contacts_count=$(curl -s "$API/rest/v1/card_contacts?select=card_id&contact_id=in.($contacts_rattaches)" \
	-H "apikey: $SERVICE_ROLE_KEY" -H "Authorization: Bearer $SERVICE_ROLE_KEY" | jq -r 'length')
[ "$organizations_count" = "${#ORGANIZATIONS_SEED[@]}" ] || die "organizations :
        $organizations_count lignes au lieu de ${#ORGANIZATIONS_SEED[@]} — le rejeu a dupliqué."
[ "$contacts_count" = "${#CONTACTS_SEED[@]}" ] || die "contacts :
        $contacts_count lignes au lieu de ${#CONTACTS_SEED[@]} — le rejeu a dupliqué."
[ "$card_contacts_count" = "${#CARD_CONTACTS_SEED[@]}" ] || die "card_contacts :
        $card_contacts_count lignes au lieu de ${#CARD_CONTACTS_SEED[@]} — le rejeu a dupliqué."

# Léo Marchand : EXACTEMENT UNE card active (contrat du §5, tranche 1). La règle 3 du classement
# le lit ainsi. Si un rejeu (ou une future tranche) ajoute une seconde affaire à Léo, cette garde
# rouge dénoncera l'écart avant qu'il n'atteigne CRM-055.
leo_cards=$(curl -s "$API/rest/v1/card_contacts?select=card_id&contact_id=eq.$CONTACT_MARCHAND" \
	-H "apikey: $SERVICE_ROLE_KEY" -H "Authorization: Bearer $SERVICE_ROLE_KEY" | jq -r 'length')
[ "$leo_cards" = "1" ] || die "Léo Marchand doit être rattaché à EXACTEMENT UNE card active
        (contrat SPEC-contacts.md §5) — mesuré : $leo_cards. La règle 3 du classement en dépend."

info "Contacts et organisations : $organizations_count organisations, $contacts_count contacts,"
info "  $card_contacts_count rattachements — Léo Marchand exactement sur UNE card (CRM-060 §5)"

# --- 8 quater. Valeurs de formulaire — docs/SPEC-form-composer.md §6.11 ------------------------
# Mêmes règles que les sections précédentes : véritable API REST, clé de service, écriture
# convergente sur la clé primaire composite `(card_id, field_id)`.
#
# Cette section vient **après** les cards et **après** les champs, et l'ordre est structurel : les
# deux clés étrangères composites de la migration 13 exigent que la card et le champ existent tous
# deux, et qu'ils désignent le MÊME workflow. Un ordre différent ferait échouer le seed en `23503`,
# jamais en silence.
#
# `workflow_id` vaut `$WF_ID` pour les VINGT valeurs du workflow global ; les trois autres résolvent
# leurs champs dans `$WF_COPIE_ID`. Dans les deux familles, les clés composites refusent toute
# valeur dont la card et le champ ne suivent pas le même workflow.
#
# LE TRIGGER DE VALIDATION S'APPLIQUE ICI COMME AILLEURS. Le seed n'écrit pas « à côté » du
# produit : une valeur mal typée ferait échouer cette section, ce qui est exactement le
# comportement voulu — `CLAUDE.md` §8 proscrit les traces fabriquées.

echo
say "8 quater. Valeurs de formulaire"

for ligne in "${VALEURS[@]}"; do
	IFS='|' read -r card champ valeur <<< "$ligne"

	charge=$(jq -nc --arg card "$card" --arg champ "$champ" --arg wf "$WF_ID" --arg ws "$WS_ID" \
	               --argjson valeur "$valeur" \
	     '{card_id: $card, field_id: $champ, workflow_id: $wf, workspace_id: $ws, value: $valeur,
	       updated_by: "5eed0000-0000-4000-8000-000000000011"}')

	code=$(api POST /rest/v1/card_field_values \
		-H 'Prefer: return=representation,resolution=merge-duplicates' \
		-d "$charge")
	attendu "$code" "valeur ${card: -2}×${champ: -3}" 200 201

	printf '  card %s  champ %s  %s\n' "${card: -2}" "${champ: -3}" "$valeur"
done

for ligne in "${VALEURS_DERIVE[@]}"; do
	IFS='|' read -r card cle_champ valeur <<< "$ligne"
	champ=$(jq -r --arg cle "$cle_champ" '.[] | select(.key == $cle) | .id' <<< "$CHAMPS_COPIE")
	[ -n "$champ" ] || die "le champ dérivé « $cle_champ » manque : impossible de démontrer sa valeur."

	charge=$(jq -nc --arg card "$card" --arg champ "$champ" --arg wf "$WF_COPIE_ID" --arg ws "$WS_ID" \
	               --argjson valeur "$valeur" \
	     '{card_id: $card, field_id: $champ, workflow_id: $wf, workspace_id: $ws, value: $valeur,
	       updated_by: "5eed0000-0000-4000-8000-000000000011"}')
	code=$(api POST /rest/v1/card_field_values \
		-H 'Prefer: return=representation,resolution=merge-duplicates' \
		-d "$charge")
	attendu "$code" "valeur dérivée ${card: -2}×$cle_champ" 200 201
	printf '  card %s  champ dérivé %-20s %s\n' "${card: -2}" "$cle_champ" "$valeur"
done

info "Valeurs : $(( ${#VALEURS[@]} + ${#VALEURS_DERIVE[@]} )) sur 11 cards, dont 3 remappées sur la copie — docs/SPEC-form-composer.md §6.11"
info "« budget » de la card c1 vaut null : une ligne présente n'est PAS une valeur renseignée (§6.6)"

# --- 8 quinquies. Commentaires — docs/SPEC-cards.md §13.11 -------------------------------------
# CETTE SECTION NE CONVERGE PAS COMME LES AUTRES, et le motif est structurel (docs/SPEC-seed.md
# §2.14). Partout ailleurs le seed emploie `resolution=merge-duplicates` : la ligne présente est
# réécrite, ce qui répare une modification faite à la main. Ici ce geste ÉCHOUERAIT — le trigger de
# la migration 15 refuse toute écriture sur une ligne supprimée (`comment_deleted`), et le rejeu
# tomberait en erreur sur `…d4`. Il serait de surcroît faux dans son principe : un commentaire est
# une PAROLE, non un paramètre ; la réécrire à chaque rejeu effacerait ce qu'un utilisateur aurait
# ajouté.
#
# La section emploie donc `resolution=ignore-duplicates` pour les cinq insertions, puis deux mises
# à jour CONDITIONNÉES PAR UNE RELECTURE. La convergence est celle de la PRÉSENCE ET DE L'ÉTAT,
# non celle du contenu.
#
# Elle vient après les cards : la clé composite `(card_id, workspace_id)` exige que la card existe,
# et le trigger d'insertion lit son `workspace_id`.

echo
say "8 quinquies. Commentaires"

for ligne in "${COMMENTAIRES[@]}"; do
	IFS='|' read -r id card auteur corps <<< "$ligne"

	charge=$(jq -nc --arg id "$id" --arg card "$card" --arg auteur "$auteur" --arg corps "$corps" \
	     '{id: $id, card_id: $card, author_id: $auteur, body: $corps}')

	code=$(api POST /rest/v1/card_comments \
		-H 'Prefer: return=representation,resolution=ignore-duplicates' \
		-d "$charge")
	attendu "$code" "commentaire ${id: -2}" 200 201

	printf '  %-4s card %s  auteur %s\n' "${id: -2}" "${card: -2}" "${auteur: -2}"
done

# --- L'état « modifié », posé par le produit et non fabriqué ----------------------------------
# `edited_at` est écrite par le trigger SI ET SEULEMENT SI le corps change. Le seed ne peut donc
# pas la poser : il modifie réellement le corps, et le produit marque.
etat_d3=$(curl -s "$API/rest/v1/card_comments?id=eq.5eed0000-0000-4000-8000-0000000000d3&select=edited_at" \
	-H "apikey: $SERVICE_ROLE_KEY" -H "Authorization: Bearer $SERVICE_ROLE_KEY" | jq -r '.[0].edited_at // "null"')

if [ "$etat_d3" = 'null' ]; then
	charge=$(jq -nc --arg corps "$COMMENTAIRE_D3_MODIFIE" '{body: $corps}')
	code=$(api PATCH '/rest/v1/card_comments?id=eq.5eed0000-0000-4000-8000-0000000000d3' \
		-H 'Prefer: return=representation' -d "$charge")
	attendu "$code" "modification du commentaire d3" 200
	info "d3 modifié : edited_at posé par le trigger, non par le seed"
else
	info "d3 déjà modifié : rien à faire (convergence par état)"
fi

# --- L'état « retiré par la modération », posé par un MODÉRATEUR RÉEL --------------------------
# docs/SPEC-cards.md §13.11, docs/SPEC-seed.md §2.14, décision 376, INC-072.
#
# La date envoyée est ignorée : le trigger pose `now()` et VIDE le corps. Le seed ne fabrique donc
# aucune pierre tombale — il demande le retrait, et le produit le réalise.
#
# LE JETON RÉEL DE L'ADMINISTRATRICE, ET NON LA CLÉ DE SERVICE, ET C'EST TOUT L'INTÉRÊT DE LA
# LIGNE. La clé de service ne porte aucune revendication `sub` : `auth.uid()` y est nul, le trigger
# écrit donc `deleted_by = NULL`, et la pierre tombale démontre la destruction du corps mais JAMAIS
# la modération. Or `…d4` porte « Note interne publiée par erreur sur la mauvaise affaire », écrite
# par Driss Lemoine : c'est littéralement le propos qu'une administratrice retirerait, et le seul
# geste qui le démontre est celui qu'un modérateur ferait.
#
# Camille Aubert n'est PAS l'auteur de `…d4`. Ce `PATCH` traverse donc réellement la politique
# `card_comments_moderation` et la borne du trigger : il ne pose que `deleted_at`, et toute autre
# écriture rendrait `comment_moderation_limitee`. Le seed éprouve ainsi la règle en l'appliquant.
etat_d4=$(curl -s "$API/rest/v1/card_comments?id=eq.5eed0000-0000-4000-8000-0000000000d4&select=deleted_at" \
	-H "apikey: $SERVICE_ROLE_KEY" -H "Authorization: Bearer $SERVICE_ROLE_KEY" | jq -r '.[0].deleted_at // "null"')

if [ "$etat_d4" = 'null' ]; then
	code=$(api_admin PATCH '/rest/v1/card_comments?id=eq.5eed0000-0000-4000-8000-0000000000d4' \
		-H 'Prefer: return=representation' -d '{"body": "", "deleted_at": "2026-08-04T15:00:00Z"}')
	attendu "$code" "retrait du commentaire d4 par la modération" 200
	corps_d4=$(jq -r '.[0].body' "$CORPS")
	[ "$corps_d4" = '' ] || die "d4 retiré mais son corps n'est pas vide : « $corps_d4 »."
	auteur_du_retrait=$(jq -r '.[0].deleted_by // "null"' "$CORPS")
	[ "$auteur_du_retrait" = '5eed0000-0000-4000-8000-000000000011' ] \
		|| die "d4 retiré mais deleted_by vaut « $auteur_du_retrait » : le retrait n'a pas été fait
        par l'administratrice, et le seed ne démontre alors AUCUNE modération (INC-072)."
	info "d4 retiré par Camille Aubert : corps VIDÉ par le trigger, deleted_by relevé, date ignorée"
else
	info "d4 déjà retiré : rien à faire (convergence par état)"
fi

info "Commentaires : ${#COMMENTAIRES[@]} sur 3 cards, dont un modifié et un RETIRÉ PAR LA MODÉRATION — docs/SPEC-cards.md §13.11"
info "Celui de la card c5 porte pour auteur le viewer : témoin de la preuve de lecture (décision 50)"
info "Celui de la card c4 est retiré par un TIERS : deleted_by diffère d'author_id (INC-072, décision 376)"

# --- 8 quinquies bis. Mentions — CRM-064, docs/SPEC-notifications.md §9 ------------------------
# LES DEUX MENTIONS SONT POSÉES PAR LE VRAI CHEMIN, ET C'EST TOUT L'INTÉRÊT DE LA SECTION
# (`CLAUDE.md` §8). Un `insert` de fixture sous la clé de service prouverait que la table accepte
# des lignes ; le jeton RÉEL de l'auteur du commentaire prouve que la RÈGLE les accepte — la
# politique `card_comment_mentions_insertion` exige l'auteur ET son droit d'écriture COURANT, et le
# trigger exige que le destinataire puisse lire l'affaire.
#
# LE SECOND AUTEUR EST DRISS, ET C'EST UNE MESURE QUI L'A IMPOSÉ (docs/SPEC-notifications.md §9).
# La spécification visait d'abord `…d5`, écrit par la lectrice sur `…c5`. MESURÉ : `403` / `42501`.
# Elle n'est que `read` sur `maintenance` — son commentaire y a été posé par la clé de service —,
# et elle ne peut donc pas le compléter avec son propre jeton (INC-071). Le cas est reporté sur
# `…d2`, écrit par Driss sur `…c1`, où il est en écriture.
#
# CONVERGENTE PAR LA CLÉ PRIMAIRE `(comment_id, profile_id)`, non par une garde propre au seed :
# `resolution=ignore-duplicates` laisse un second passage sans effet.
#
# ELLE VIENT APRÈS LES COMMENTAIRES : le trigger lit le commentaire pour en dériver le workspace,
# et la clé composite exige qu'il existe.

echo
say "8 quinquies bis. Mentions"

JETON_BIZDEV_MENTIONS=$(sso_jeton_interne "$API" "$ANON_KEY" 'bizdev@p2enjoy.test' || true)
[ -n "$JETON_BIZDEV_MENTIONS" ] || die "connexion du business developer seedé impossible : la
        seconde mention ne peut pas être posée par la véritable route."

# Rend le code HTTP d'un appel effectué avec le jeton RÉEL du business developer.
api_bizdev() {
	local method=$1 chemin=$2
	shift 2
	curl -s -o "$CORPS" -w '%{http_code}' -X "$method" "$API$chemin" \
		-H "apikey: $(env_get "$ENV_FILE" ANON_KEY)" \
		-H "Authorization: Bearer $JETON_BIZDEV_MENTIONS" \
		-H 'Content-Type: application/json' \
		"$@"
}

# 1. Camille mentionne Driss sur SON commentaire `…d1` (card `…c1`, `grands-comptes`).
#    Driss y est en écriture ; la lectrice y est « none » et ne PEUT PAS y être mentionnée — la
#    ligne que le seed ne pose pas est aussi porteuse que celle qu'il pose.
code=$(api_admin POST /rest/v1/card_comment_mentions \
	-H 'Prefer: return=representation,resolution=ignore-duplicates' \
	-d '{"comment_id": "5eed0000-0000-4000-8000-0000000000d1",
	     "profile_id": "5eed0000-0000-4000-8000-000000000012"}')
attendu "$code" "mention de Driss Lemoine sur d1, par l'administratrice" 200 201

# 2. Driss mentionne Camille sur SON commentaire `…d2`, même card. Second auteur, second
#    destinataire, second JETON : la règle est exercée par deux personnes différentes.
code=$(api_bizdev POST /rest/v1/card_comment_mentions \
	-H 'Prefer: return=representation,resolution=ignore-duplicates' \
	-d '{"comment_id": "5eed0000-0000-4000-8000-0000000000d2",
	     "profile_id": "5eed0000-0000-4000-8000-000000000011"}')
attendu "$code" "mention de Camille Aubert sur d2, par le business developer" 200 201

# LA GARDE MESURE LE RÉSULTAT, ELLE NE LE SUPPOSE PAS. Deux mentions, et la lectrice n'en porte
# AUCUNE : si le trigger cessait de refuser, la troisième ligne apparaîtrait ici.
mentions_posees=$(curl -s "$API/rest/v1/card_comment_mentions?select=profile_id" \
	-H "apikey: $SERVICE_ROLE_KEY" -H "Authorization: Bearer $SERVICE_ROLE_KEY" | jq -r 'length')
[ "$mentions_posees" = '2' ] || die "le seed devait laisser DEUX mentions, il en compte
        « $mentions_posees » — docs/SPEC-notifications.md §9."

mentions_lectrice=$(curl -s "$API/rest/v1/card_comment_mentions?select=profile_id&profile_id=eq.5eed0000-0000-4000-8000-000000000013" \
	-H "apikey: $SERVICE_ROLE_KEY" -H "Authorization: Bearer $SERVICE_ROLE_KEY" | jq -r 'length')
[ "$mentions_lectrice" = '0' ] || die "la lectrice porte « $mentions_lectrice » mention(s) alors
        qu'aucune card commentée ne lui est ouverte : la règle d'éligibilité ne refuse plus
        (docs/SPEC-notifications.md §5.1)."

info "Mentions : 2, posées par le VRAI chemin avec les jetons réels de leurs deux auteurs — CRM-064"
info "La lectrice n'en porte AUCUNE : « none » sur grands-comptes, et le trigger refuse (§5.1)"

# --- 8 quinquies ter. Notifications — CRM-064 tranche 2, docs/SPEC-notifications.md §19 -------
# LE SEED NE FABRIQUE AUCUNE NOTIFICATION : IL LES PROVOQUE. Le trigger
# `notifications_apres_mention` est `AFTER INSERT` sur `card_comment_mentions` ; les deux `POST`
# de la section précédente, faits par le vrai chemin avec les jetons réels de leurs auteurs,
# produisent les deux notifications. Aucun `insert` de fixture, aucune clé de service — c'est
# exactement ce que `CLAUDE.md` §8 exige.
#
# ---------------------------------------------------------------------------------------------
# MAIS LA CONVERGENCE DE LA SECTION PRÉCÉDENTE ANNULE CELLE-CI, ET C'EST MESURÉ.
# ---------------------------------------------------------------------------------------------
# Le §19 de la spécification annonçait que ces deux notifications naîtraient « sans qu'une seule
# ligne ne soit ajoutée au seed ». MESURÉ le 2026-08-26, sur la base où les mentions
# PRÉEXISTAIENT : zéro notification, et un second passage n'en produit aucune.
#
# La cause est la convergence elle-même. `resolution=ignore-duplicates` fait rendre à PostgREST
# un `on conflict do nothing` : sur une mention déjà posée, AUCUNE LIGNE N'EST INSÉRÉE, donc le
# trigger `AFTER INSERT` NE S'EXÉCUTE PAS. La prédiction n'était vraie que sur une base neuve.
#
# LE SEED DOIT CONVERGER DANS LES DEUX CAS (`CLAUDE.md` §8) : base neuve comme base déjà seedée,
# et base seedée AVANT la migration 0064 comme après. Il ne peut donc pas se contenter de poser
# la mention et d'espérer.
#
# LE GESTE RETENU RESTE LE VRAI CHEMIN, ET IL EST CONDITIONNEL : quand la notification attendue
# MANQUE, l'auteur RETIRE sa mention puis la REPOSE, avec son propre jeton. Les deux gestes sont
# ouverts à l'auteur — `card_comment_mentions_suppression` et `card_comment_mentions_insertion`
# portent le même prédicat —, donc rien ici n'emprunte de raccourci. Et la reprise produit la
# notification, le §14.5 le disant en toutes lettres : « retirer une mention puis la reposer
# produit une seconde notification, et c'est correct — c'est un second geste ».
#
# CONVERGENT PARCE QUE CONDITIONNEL : quand la notification est déjà là, RIEN n'est touché. Sans
# la condition, chaque passage en produirait une de plus.

echo
say "8 quinquies ter. Notifications"

# Rend le nombre de notifications de type « mention » portant ce commentaire, lu avec la clé de
# service — donc hors de toute politique : la garde mesure l'état RÉEL, pas ce que l'appelant voit.
notifications_du_commentaire() {
	curl -s "$API/rest/v1/notifications?select=id&type=eq.mention&payload->>comment_id=eq.$1" \
		-H "apikey: $SERVICE_ROLE_KEY" -H "Authorization: Bearer $SERVICE_ROLE_KEY" | jq -r 'length'
}

# Réarme la production d'une mention dont la notification manque : retrait puis repose, par le
# jeton de l'AUTEUR du commentaire. Ne fait rien si la notification est déjà là.
#
#   $1 = commentaire, $2 = profil mentionné, $3 = fonction d'appel portant le jeton de l'auteur
reprovoquer_notification() {
	local commentaire=$1 profil=$2 appel=$3 deja
	deja=$(notifications_du_commentaire "$commentaire")
	if [ "$deja" != '0' ]; then
		info "notification de $commentaire déjà produite : rien à faire (convergence par état)"
		return 0
	fi

	code=$("$appel" DELETE "/rest/v1/card_comment_mentions?comment_id=eq.$commentaire&profile_id=eq.$profil")
	attendu "$code" "retrait de la mention $commentaire → $profil, par son auteur" 204

	code=$("$appel" POST /rest/v1/card_comment_mentions \
		-H 'Prefer: return=representation,resolution=ignore-duplicates' \
		-d "$(jq -nc --arg c "$commentaire" --arg p "$profil" \
		      '{comment_id: $c, profile_id: $p}')")
	attendu "$code" "repose de la mention $commentaire → $profil, qui PRODUIT sa notification" 200 201
}

reprovoquer_notification '5eed0000-0000-4000-8000-0000000000d1' \
	'5eed0000-0000-4000-8000-000000000012' api_admin
reprovoquer_notification '5eed0000-0000-4000-8000-0000000000d2' \
	'5eed0000-0000-4000-8000-000000000011' api_bizdev

# LA GARDE MESURE LE RÉSULTAT, ELLE NE LE SUPPOSE PAS. Si le trigger cessait de produire, ou s'il
# produisait pour la mauvaise personne, ou s'il produisait une notification déjà lue, chacune de
# ces trois lignes le dirait — et c'est tout l'intérêt d'une garde qui compte plutôt qu'annonce.
# RÉVISÉE par `CRM-156` T5 (décision 51 : une garde se révise, jamais ne se retire) : elle compte les notifications de CETTE
# section — les mentions d'affaire. Le §49 (un transfert de mail) et le §50 (une mention d'organisation) en produisent
# d'autres, qu'un rejeu trouve déjà là ; compter toute la table faisait échouer le seed rejoué.
FILTRE_MENTIONS_AFFAIRES='type=eq.mention&subject_card_id=not.is.null'
notifications_posees=$(curl -s "$API/rest/v1/notifications?select=id&$FILTRE_MENTIONS_AFFAIRES" \
	-H "apikey: $SERVICE_ROLE_KEY" -H "Authorization: Bearer $SERVICE_ROLE_KEY" | jq -r 'length')
[ "$notifications_posees" = '2' ] || die "le seed devait laisser DEUX notifications, il en compte
        « $notifications_posees » — docs/SPEC-notifications.md §19. Une notification se PRODUIT :
        si le compte est nul, le trigger notifications_apres_mention ne s'exécute plus."

notifications_non_lues=$(curl -s "$API/rest/v1/notifications?select=id&read_at=is.null&$FILTRE_MENTIONS_AFFAIRES" \
	-H "apikey: $SERVICE_ROLE_KEY" -H "Authorization: Bearer $SERVICE_ROLE_KEY" | jq -r 'length')
[ "$notifications_non_lues" = '2' ] || die "les deux notifications du seed doivent être NON LUES
        (« $notifications_non_lues » l'est/le sont) : une notification naît non lue, et le
        compteur de la tranche 3 s'appuie dessus — docs/SPEC-notifications.md §15.1."

notifications_lectrice=$(curl -s "$API/rest/v1/notifications?select=id&recipient_id=eq.5eed0000-0000-4000-8000-000000000013" \
	-H "apikey: $SERVICE_ROLE_KEY" -H "Authorization: Bearer $SERVICE_ROLE_KEY" | jq -r 'length')
[ "$notifications_lectrice" = '0' ] || die "la lectrice porte « $notifications_lectrice »
        notification(s) alors qu'aucune mention ne la désigne : le trigger produit pour quelqu'un
        que la règle d'éligibilité refuse — docs/SPEC-notifications.md §14.5."

info "Notifications : 2, PRODUITES par les deux mentions et non posées — CRM-064 tranche 2"
info "Toutes deux NON LUES ; la lectrice n'en porte aucune, aucune mention ne la désignant"

# --- 8 sexies. Événements de timeline — docs/SPEC-cards.md §14.11, docs/SPEC-seed.md §2.15 -----
# LE SEED N'ÉCRIT AUCUN ÉVÉNEMENT, ET IL NE LE PEUT PAS. `card_events` n'accorde le privilège
# `INSERT` à personne, `service_role` compris — MESURÉ, décision 205. Cette section est donc la
# première dont le contenu est ENTIÈREMENT DÉRIVÉ des autres actes du seed : les 14 cards
# produisent chacune un `created`, et les 23 valeurs un `field_changed` lors d'un seed froid.
#
# Restent deux familles qu'aucune écriture du seed ne produit spontanément, parce que le seed pose
# ses cards dans leur état final : `moved` et `assigned`. Elles sont démontrées par DEUX
# ALLERS-RETOURS qui laissent l'état du seed RIGOUREUSEMENT IDENTIQUE — c'est la condition pour
# qu'aucune assertion des unités précédentes ne bouge. Seule l'histoire s'allonge.
#
# LES DEUX GESTES PASSENT PAR LE JETON RÉEL DE L'ADMINISTRATRICE, non par la clé de service :
#   * `move_card` refuserait la clé de service — `auth.uid()` y est nul, donc `card_not_found` ;
#   * et l'acteur des six événements est ainsi un PROFIL RÉEL, ce qu'aucun autre événement du
#     seed ne démontre (les 35 autres portent `actor_id` nul, marque du service).
#
# CONVERGENCE : les deux gestes sont CONDITIONNÉS PAR UNE RELECTURE. Un événement ne peut être ni
# réécrit ni supprimé ; sans cette garde, chaque rejeu allongerait le fil de quatre lignes et le
# seed cesserait de converger. La lecture passe par la clé de service, qui a le droit de LIRE la
# table sans avoir celui d'y écrire.

echo
say "8 sexies. Événements de timeline"

# Nombre d'événements d'un type déjà portés par une card, lu avec la clé de service.
evenements_de() {
	curl -s "$API/rest/v1/card_events?card_id=eq.$1&type=eq.$2&select=id" \
		-H "apikey: $SERVICE_ROLE_KEY" -H "Authorization: Bearer $SERVICE_ROLE_KEY" \
		| jq -r 'length'
}

CARD_MOUVEMENT=5eed0000-0000-4000-8000-0000000000c4   # Refonte intranet Ville de Lyon, en négociation
ETAPE_NEGOCIATION=5eed0000-0000-4000-8000-000000000063
ETAPE_RELANCE=5eed0000-0000-4000-8000-000000000062
CARD_ATTRIBUTION=5eed0000-0000-4000-8000-0000000000c1 # Refonte du site vitrine
OWNER_DECLARE=5eed0000-0000-4000-8000-000000000012    # Driss Lemoine, responsable au contrat du seed
OWNER_TRANSITOIRE=5eed0000-0000-4000-8000-000000000011 # Camille Aubert, le temps de l'aller-retour

# --- Aller-retour d'étape : deux `moved`, par la VRAIE RPC -------------------------------------
# « Revenir en relance » puis « Engager la négociation » : deux transitions RÉELLEMENT DÉCLARÉES du
# workflow global. `entered_step_at` et `position` sont réécrits par `move_card` — seul effet que
# l'aller-retour ne rend pas à l'identique, et il est nommé (docs/SPEC-cards.md §14.11).
if [ "$(evenements_de "$CARD_MOUVEMENT" moved)" = '0' ]; then
	# `CRM-111` T2.3.3 : `move_card` désigne le RATTACHEMENT de l'affaire (docs/SPEC-rattachements.md §5), lu par la clé de
	# service comme toute référence du seed.
	rattachement_mouvement=$(curl -s "$API/rest/v1/card_placements?card_id=eq.$CARD_MOUVEMENT&select=id&order=created_at.asc,id.asc&limit=1" \
		-H "apikey: $SERVICE_ROLE_KEY" -H "Authorization: Bearer $SERVICE_ROLE_KEY" | jq -r '.[0].id // empty')
	[ -n "$rattachement_mouvement" ] || die "${CARD_MOUVEMENT: -2} n'a pas de rattachement : la migration 0108 est-elle appliquée ?"
	for etape in "$ETAPE_RELANCE" "$ETAPE_NEGOCIATION"; do
		code=$(api_admin POST /rest/v1/rpc/move_card \
			-d "$(jq -nc --arg p "$rattachement_mouvement" --arg e "$etape" \
			      '{p_placement: $p, to_step_id: $e}')")
		attendu "$code" "déplacement de ${CARD_MOUVEMENT: -2} vers ${etape: -2}" 200
	done
	etape_finale=$(jq -r '.current_step_id' "$CORPS")
	[ "$etape_finale" = "$ETAPE_NEGOCIATION" ] || die "l'aller-retour de ${CARD_MOUVEMENT: -2} n'a pas
        rendu la card à son étape de départ : « $etape_finale »."
	info "c4 : aller-retour d'étape par move_card — 2 événements moved, état rendu identique"
else
	info "c4 : déjà déplacée au moins une fois — rien à faire (convergence par état)"
fi

# --- Aller-retour de responsable : deux `assigned`, par un VRAI PATCH --------------------------
if [ "$(evenements_de "$CARD_ATTRIBUTION" assigned)" = '0' ]; then
	for proprietaire in "$OWNER_TRANSITOIRE" "$OWNER_DECLARE"; do
		# `CRM-111` T2.3.2 : le responsable appartient au RATTACHEMENT de l'affaire (docs/SPEC-rattachements.md §3.2).
		code=$(api_admin PATCH "/rest/v1/card_placements?card_id=eq.$CARD_ATTRIBUTION" \
			-H 'Prefer: return=representation' \
			-d "$(jq -nc --arg o "$proprietaire" '{owner_id: $o}')")
		attendu "$code" "attribution de ${CARD_ATTRIBUTION: -2} à ${proprietaire: -2}" 200
	done
	owner_final=$(jq -r '.[0].owner_id' "$CORPS")
	[ "$owner_final" = "$OWNER_DECLARE" ] || die "l'aller-retour de responsable de ${CARD_ATTRIBUTION: -2}
        n'a pas rendu la card à son responsable déclaré : « $owner_final »."
	info "c1 : aller-retour de responsable par PATCH — 2 événements assigned, état rendu identique"
else
	info "c1 : déjà réattribuée au moins une fois — rien à faire (convergence par état)"
fi

# --- Aller-retour de channel : deux `channel_changed`, par la VRAIE RPC ------------------------
# docs/SPEC-seed.md §2.16, docs/SPEC-workflow-engine.md §6.12, décision 218 — `CRM-045`.
#
# CE QUE CE GESTE DÉMONTRE, ET QU'AUCUN AUTRE DU SEED NE DÉMONTRAIT : une card qui suit RÉELLEMENT
# un workflow DÉRIVÉ. `prospection` est le seul channel du seed rattaché à la copie de portée track
# créée en section 7. Deux cards dérivées y résident déjà ; INC-046 garantit précisément que nul ne
# peut repointer ce channel sous elles. L'aller-retour ajoute temporairement une card globale par la
# vraie RPC, lui fait emprunter le graphe dérivé, puis la rend à son channel et à son workflow.
#
# `…0c5` EST CHOISIE PARCE QU'ELLE NE PORTE AUCUNE RÉPONSE DE FORMULAIRE — MESURÉ, elle est l'une
# des trois dans ce cas. Le changement de workflow n'a donc rien à détruire, `discard_field_values`
# reste à `false`, et le seed ne démontre PAS la destruction : il ne le pourrait pas sans cesser
# d'être convergent, une réponse détruite ne renaissant pas au retour. La destruction est prouvée
# par `e2e/api/move-card-to-channel.spec.ts`, sur une card qu'elle crée et qu'elle détruit.
#
# L'ÉTAPE EST FOURNIE EXPLICITEMENT DANS LES DEUX SENS, et elle le doit : les deux workflows sont
# distincts, donc `step_mapping_required` refuserait un appel sans étape (§6.4). Les identifiants
# d'étapes de la copie sont tirés au hasard par `copy_workflow_to_track` — ils ne peuvent pas être
# écrits en dur, et sont donc LUS par la clé de service.

CARD_CHANNEL=5eed0000-0000-4000-8000-0000000000c5     # Support niveau 2, sans aucune réponse
CHANNEL_MAINTENANCE=5eed0000-0000-4000-8000-000000000035
CHANNEL_PROSPECTION=5eed0000-0000-4000-8000-000000000031
ETAPE_PROSPECT_GLOBAL=5eed0000-0000-4000-8000-000000000061

if [ "$(evenements_de "$CARD_CHANNEL" channel_changed)" = '0' ]; then
	# Première étape du workflow DÉRIVÉ, lue et non devinée.
	workflow_derive=$(curl -s "$API/rest/v1/channels?id=eq.$CHANNEL_PROSPECTION&select=workflow_id" \
		-H "apikey: $SERVICE_ROLE_KEY" -H "Authorization: Bearer $SERVICE_ROLE_KEY" | jq -r '.[0].workflow_id')
	etape_derivee=$(curl -s \
		"$API/rest/v1/workflow_steps?workflow_id=eq.$workflow_derive&select=id,position&order=position.asc&limit=1" \
		-H "apikey: $SERVICE_ROLE_KEY" -H "Authorization: Bearer $SERVICE_ROLE_KEY" | jq -r '.[0].id')
	[ -n "$etape_derivee" ] && [ "$etape_derivee" != null ] \
		|| die "l'étape initiale du workflow dérivé de prospection est introuvable."

	# `CRM-111` T2.3.4 : `move_card_to_channel` désigne le RATTACHEMENT de l'affaire (docs/SPEC-rattachements.md §5), lu
	# par la clé de service comme toute référence du seed. Le même rattachement fait l'aller et le retour.
	rattachement_channel=$(curl -s "$API/rest/v1/card_placements?card_id=eq.$CARD_CHANNEL&select=id&order=created_at.asc,id.asc&limit=1" \
		-H "apikey: $SERVICE_ROLE_KEY" -H "Authorization: Bearer $SERVICE_ROLE_KEY" | jq -r '.[0].id // empty')
	[ -n "$rattachement_channel" ] || die "${CARD_CHANNEL: -2} n'a pas de rattachement : la migration 0108 est-elle appliquée ?"
	for cible in "$CHANNEL_PROSPECTION:$etape_derivee" "$CHANNEL_MAINTENANCE:$ETAPE_PROSPECT_GLOBAL"; do
		code=$(api_admin POST /rest/v1/rpc/move_card_to_channel \
			-d "$(jq -nc --arg p "$rattachement_channel" --arg ch "${cible%%:*}" --arg e "${cible##*:}" \
			      '{p_placement: $p, to_channel_id: $ch, to_step_id: $e}')")
		attendu "$code" "déplacement de ${CARD_CHANNEL: -2} vers le channel ${cible%%:*}" 200
	done
	channel_final=$(jq -r '.channel_id' "$CORPS")
	[ "$channel_final" = "$CHANNEL_MAINTENANCE" ] || die "l'aller-retour de channel de ${CARD_CHANNEL: -2}
        n'a pas rendu la card à son channel de départ : « $channel_final »."
	info "c5 : aller-retour de channel par move_card_to_channel — 2 événements channel_changed"
	info "     et AUCUN moved : une card qui change de channel ne franchit aucune arête (décision 215)"
else
	info "c5 : déjà déplacée de channel au moins une fois — rien à faire (convergence par état)"
fi

# --- 8 septies. Comptes entrants IMAP — docs/SPEC-seed.md §2.17, CRM-052 ----------------------
#
# TROIS COMPTES, POSÉS PAR LE VÉRITABLE CHEMIN D'ÉCRITURE. `upsert_mail_inbound_account` est la
# seule voie qui met le mot de passe dans Vault ; un `INSERT` direct est d'ailleurs REFUSÉ à
# `authenticated`, et la suite pgTAP le mesure. Le seed ne démontre donc pas un état que le produit
# ne saurait pas atteindre (CLAUDE.md §8).
#
# LE STATUT RESTE `pending`. Le seed n'ouvre aucune session IMAP et ne force aucun `ok` : un état
# « connecté » sans connexion réelle serait exactement la trace fabriquée que CLAUDE.md §8
# proscrit. C'est `e2e/mail/mail-inbound.spec.ts` qui l'obtient, en se connectant vraiment.
#
# `none` SUR LE PORT 143, et le motif est mesuré (docs/SPEC-mail-subsystem.md §13.6) : le
# certificat du Stalwart de développement est auto-signé, et le produit refuse à raison de lui
# faire confiance. Aucun mode dégradé de vérification TLS n'existe.

MAILBOX_PASSWORD=$(env_get "$ENV_FILE" STALWART_MAILBOX_PASSWORD)
INBOUND_DOMAIN=$(env_get "$ENV_FILE" CRM_INBOUND_DOMAIN)
PERSONAL_DOMAIN=$(env_get "$ENV_FILE" MAIL_DEV_PERSONAL_DOMAIN)
[ -n "$MAILBOX_PASSWORD" ] || die "STALWART_MAILBOX_PASSWORD est absente : les comptes entrants ne
        peuvent pas être configurés par le vrai chemin d'écriture."

# `label|owner_id|imap_username|backfill_months` — l'ordre suit celui du §2.17.
# `CRM-136` T4 (docs/SPEC-seed.md §43, docs/SPEC-mail-subsystem.md §25.8) : la boîte de Camille porte TROIS MOIS
# d'historique, pour qu'un historique non nul se voie au formulaire ; les deux autres gardent 0, le défaut de la table. Le
# reset détruit aussi le volume de Stalwart (`down -v`) : la boîte ne contient aucun courrier d'avant le seed.
COMPTES_ENTRANTS=(
	"Boîte système du workspace||systeme@$INBOUND_DOMAIN|0"
	"Boîte de Camille Aubert|5eed0000-0000-4000-8000-000000000011|admin@$PERSONAL_DOMAIN|3"
	"Boîte de Driss Lemoine|5eed0000-0000-4000-8000-000000000012|bizdev@$PERSONAL_DOMAIN|0"
)

for entree in "${COMPTES_ENTRANTS[@]}"; do
	IFS='|' read -r mc_label mc_owner mc_user mc_historique <<< "$entree"
	# LES DEUX DOSSIERS SONT SURVEILLÉS, ET LE MOTIF EST MESURÉ (docs/SPEC-mail-subsystem.md
	# §15.4) : sur cette pile, un message venant de l'extérieur sans authentification est classé
	# dans « Junk Mail », et un worker aveugle à ce dossier ne verrait jamais arriver le courrier
	# qu'il est censé relever. Le DÉFAUT de la colonne reste `{INBOX}` : c'est le seul choix qu'un
	# produit puisse faire à la place de quelqu'un, et le seed montre ce qu'un exploitant tranche.
	code=$(api_admin POST /rest/v1/rpc/upsert_mail_inbound_account \
		-d "$(jq -nc --arg ws "$WS_ID" --arg l "$mc_label" --arg u "$mc_user" \
		         --arg p "$MAILBOX_PASSWORD" --arg o "$mc_owner" --argjson h "$mc_historique" \
		      '{p_workspace_id: $ws, p_label: $l, p_imap_host: "stalwart", p_imap_port: 143,
		        p_imap_security: "none", p_imap_username: $u, p_password: $p,
		        p_owner_id: (if $o == "" then null else $o end),
		        p_watch_folders: ["INBOX", "Junk Mail"], p_backfill_months: $h}')")
	attendu "$code" "configuration du compte entrant « $mc_label »" 200
done

# `CRM-161` T2.b (§55, décision 51) : les comptes de l'espace du seed — « Studio Lumen » a les siens.
comptes_entrants=$(curl -s "$API/rest/v1/mail_inbound_accounts?select=id&workspace_id=eq.$WS_ID" \
	-H "apikey: $SERVICE_ROLE_KEY" -H "Authorization: Bearer $SERVICE_ROLE_KEY" | jq -r 'length')
[ "$comptes_entrants" = "${#COMPTES_ENTRANTS[@]}" ] || die "comptes entrants : $comptes_entrants
        lignes au lieu de ${#COMPTES_ENTRANTS[@]} — le rejeu a dupliqué ou perdu une boîte."
info "Comptes entrants : $comptes_entrants, dont la boîte système — secrets dans Vault, statut pending"

# --- 8 octies. Identités sortantes SMTP — docs/SPEC-seed.md §2.18, CRM-053 ---------------------
#
# DEUX IDENTITÉS, ET LA SECONDE EST LE CAS D'USAGE DU §2.2 : Driss REÇOIT sur bizdev@ et EXPÉDIE
# depuis contact@. Entrant et sortant divergent — c'est ce que la Definition of Done de `CRM-053`
# réclame, et le seed le DÉMONTRE au lieu de le décrire.
#
# CAMILLE A SON IDENTITÉ, DEPUIS LA DÉCISION 805 (INC-335) : l'identité de service ne s'emprunte plus, même par une
# administratrice, et l'envoi de démonstration part donc de la sienne. Elle expédie depuis sa boîte entrante, `admin@`,
# seule adresse de son principal (docs/SPEC-mail-subsystem.md §19.1). Ses réglages montrent alors trois identités, trois
# propriétaires, trois défauts : le cas même d'INC-335, devenu lisible. Le cas de lecture vide qui n'est pas un refus
# reste celui de Farida (§22.11).
#
# Le statut reste `pending` : aucune session SMTP n'est ouverte ici (même règle qu'au §2.17).

# LA SIGNATURE EST DÉMONTRÉE PAR LA DIFFÉRENCE, jamais décrite — `CRM-063` tranche 3
# (`docs/SPEC-modeles-emails.md` §10). Driss SIGNE, l'identité de service NE SIGNE PAS : le jeu de
# démonstration porte donc les deux états de la colonne, et un écran qui n'allumerait jamais sa
# pilule — ou qui l'allumerait toujours — se verrait immédiatement.
#
# La signature de Driss porte DEUX lignes : une signature d'une seule ligne ne dirait rien de la
# conservation des retours à la ligne, que le §10.3 garantit et qu'une preuve mesure.

# `label|owner_id|smtp_username|from_address|signature|daily_quota`
# `CRM-136` T4 (docs/SPEC-seed.md §43, docs/SPEC-mail-subsystem.md §25.8) : l'identité de Driss porte un PLAFOND de 200
# envois par jour, les autres aucun (vide) — les deux états se voient au formulaire. Le plafond est posé par la fonction
# d'écriture avec son drapeau (`p_daily_quota_set`, migration `0178`), et un vide y écrit « aucun plafond ».
IDENTITES_SORTANTES=(
	"Identité de service||systeme@$INBOUND_DOMAIN|systeme@$INBOUND_DOMAIN||"
	"Envoi de Driss Lemoine|5eed0000-0000-4000-8000-000000000012|bizdev@$PERSONAL_DOMAIN|contact@$PERSONAL_DOMAIN|Driss Lemoine — Business developer\\nP2Enjoy SAS|200"
	"Envoi de Camille Aubert|5eed0000-0000-4000-8000-000000000011|admin@$PERSONAL_DOMAIN|admin@$PERSONAL_DOMAIN||"
)

for entree in "${IDENTITES_SORTANTES[@]}"; do
	IFS='|' read -r mi_label mi_owner mi_user mi_from mi_signature mi_quota <<< "$entree"
	# LE RETOUR À LA LIGNE EST ÉCHAPPÉ DANS LA TABLE, ET C'EST MESURÉ : `read` s'arrête au premier
	# saut de ligne, si bien qu'une signature écrite sur deux lignes dans le tableau arrivait
	# TRONQUÉE à sa première — la garde de deux lignes plus bas l'a dénoncé. `printf %b` restitue le
	# retour à la ligne après la découpe.
	mi_signature=$(printf '%b' "$mi_signature")
	code=$(api_admin POST /rest/v1/rpc/upsert_mail_outbound_identity \
		-d "$(jq -nc --arg ws "$WS_ID" --arg l "$mi_label" --arg u "$mi_user" --arg f "$mi_from" \
		         --arg p "$MAILBOX_PASSWORD" --arg o "$mi_owner" --arg s "$mi_signature" --arg q "$mi_quota" \
		      '{p_workspace_id: $ws, p_label: $l, p_smtp_host: "stalwart", p_smtp_port: 587,
		        p_smtp_security: "none", p_smtp_username: $u, p_from_address: $f, p_password: $p,
		        p_owner_id: (if $o == "" then null else $o end), p_signature_text: $s,
		        p_is_default: true,
		        p_daily_quota: (if $q == "" then null else ($q | tonumber) end), p_daily_quota_set: true}')")
	attendu "$code" "configuration de l'identité sortante « $mi_label »" 200
done

# GARDE DE CE QUE LE JEU DOIT DÉMONTRER : exactement UNE identité signe. Une garde sur le seul
# nombre de lignes laisserait passer un jeu où les deux signent, ou aucune — c'est-à-dire un jeu qui
# ne démontre plus la différence pour laquelle il est écrit.
signatures=$(curl -s "$API/rest/v1/mail_outbound_identities?select=signature_text" \
	-H "apikey: $SERVICE_ROLE_KEY" -H "Authorization: Bearer $SERVICE_ROLE_KEY" \
	| jq -r '[.[] | select(.signature_text != null)] | length')
[ "$signatures" = "1" ] || die "signatures : $signatures identité(s) signent au lieu d'exactement
        une — le jeu ne démontre plus les deux états de la colonne (CRM-063 §10)."

# ET LA SIGNATURE EST BIEN MULTILIGNE : sans cette garde, un séparateur de champ malencontreux
# aplatirait les deux lignes en une, et la preuve de conservation des retours à la ligne mesurerait
# une donnée que le seed n'a plus.
lignes_signature=$(curl -s "$API/rest/v1/mail_outbound_identities?select=signature_text&signature_text=not.is.null" \
	-H "apikey: $SERVICE_ROLE_KEY" -H "Authorization: Bearer $SERVICE_ROLE_KEY" \
	| jq -r '.[0].signature_text | split("\n") | length')
[ "$lignes_signature" = "2" ] || die "signature de Driss : $lignes_signature ligne(s) au lieu de 2 —
        la conservation des retours à la ligne n'est plus démontrée (CRM-063 §10.3)." 

# RÉVISÉE PAR `CRM-144` T5 (décision 913), non relâchée : les deux identités de démonstration de l'outbox (§42), posées plus
# loin et présentes au rejeu, sont comptées à part — la garde dénonce toujours une duplication des trois du §22.
identites_sortantes=$(curl -s "$API/rest/v1/mail_outbound_identities?select=id&from_address=not.in.(relances@$PERSONAL_DOMAIN,factures@$PERSONAL_DOMAIN)" \
	-H "apikey: $SERVICE_ROLE_KEY" -H "Authorization: Bearer $SERVICE_ROLE_KEY" | jq -r 'length')
[ "$identites_sortantes" = "${#IDENTITES_SORTANTES[@]}" ] || die "identités sortantes :
        $identites_sortantes lignes au lieu de ${#IDENTITES_SORTANTES[@]} — le rejeu a dupliqué."
info "Identités sortantes : $identites_sortantes ; Driss reçoit sur bizdev@ et expédie depuis contact@ ; Camille expédie depuis admin@"
# `CRM-136` T4 (§43) : LES DEUX ÉTATS DU PLAFOND SONT CONSTATÉS, et non supposés — Driss à 200, les autres sans plafond.
plafonds=$(curl -s "$API/rest/v1/mail_outbound_identities?select=from_address,daily_quota&from_address=in.(contact@$PERSONAL_DOMAIN,admin@$PERSONAL_DOMAIN,systeme@$INBOUND_DOMAIN)&order=from_address" \
	-H "apikey: $SERVICE_ROLE_KEY" -H "Authorization: Bearer $SERVICE_ROLE_KEY" | jq -c '[.[].daily_quota]')
[ "$plafonds" = '[null,200,null]' ] || die "plafonds des identités : $plafonds au lieu de [null,200,null] (admin@, contact@, systeme@) — docs/SPEC-seed.md §43."
historique=$(curl -s "$API/rest/v1/mail_inbound_accounts?select=backfill_months&owner_id=eq.5eed0000-0000-4000-8000-000000000011" \
	-H "apikey: $SERVICE_ROLE_KEY" -H "Authorization: Bearer $SERVICE_ROLE_KEY" | jq -r '.[0].backfill_months')
[ "$historique" = 3 ] || die "historique de la boîte de Camille : $historique au lieu de 3 — docs/SPEC-seed.md §43."
info "Relève et plafond (CRM-136) : la boîte de Camille relève trois mois d'historique ; Driss expédie au plus 200 messages par jour"
info "Signatures : une identité signe (Driss, deux lignes), l'identité de service ne signe pas"

# --- 8 octies bis. L'ancienneté dans l'étape est RAFRAÎCHIE — CLAUDE.md §8 -------------------
#
# LE SEED EST UN CONTRAT, ET CELUI-CI DISAIT « aucune card n'atteint son seuil de relance ». Il
# était tenu le jour de son écriture, puis le calendrier l'a défait : `entered_step_at` n'est posé
# qu'à la création ou par `move_card`, si bien qu'une base seedée il y a une semaine montre des
# cards en retard que personne n'a voulues, et `e2e/api/board.spec.ts` le dénonce — à raison.
#
# LA DATE EST DONC RAMENÉE À MAINTENANT À CHAQUE PASSAGE. Ce n'est pas maquiller un état : c'est
# tenir la promesse du jeu de démonstration, qui est de montrer un pipeline SAIN. La démonstration
# d'une card en retard, quand elle sera voulue, se posera explicitement — avec une date choisie,
# non avec le temps qui passe.
#
# L'ÉCRITURE PASSE PAR LA CLÉ DE SERVICE : `entered_step_at` ne figure pas parmi les colonnes que
# `CRM-013` ouvre à `authenticated`, et c'est très bien ainsi — un client n'a pas à rajeunir une
# ancienneté.
# @spec CRM-115 (docs/BACKLOG.md) T2, docs/SPEC-pile-par-session.md §6 : le conteneur se désigne par son service.
psql_seed() { docker exec -i "$(conteneur db)" psql -U postgres -d postgres -qtA "$@"; }
# `CRM-111` T2.4.3 : l'ancienneté est celle du RATTACHEMENT (docs/SPEC-rattachements.md §6) ; la corbeille, celle de
# l'affaire. Les mises à jour portent sur `card_placements`, l'affaire jointe.
psql_seed -c "update public.card_placements p set entered_step_at = now() from public.cards c
              where c.id = p.card_id and c.id::text like '5eed%' and p.archived_at is null and c.deleted_at is null;" >/dev/null
info "Ancienneté : les cards seedées repartent à zéro dans leur étape — le pipeline reste sain"

# --- 8 octies ter. UNE card, et une seule, est VOULUE EN RETARD — docs/SPEC-seed.md §9.12 -----
# @spec CRM-046 (docs/BACKLOG.md) — tranche 3 : la bascule de la pastille d'ancienneté est
#       démontrable sur une donnée permanente (docs/SPEC-seed.md §9.12, §9.12.1 à §9.12.4 ;
#       docs/SPEC-workflow-engine.md §7.4 ; docs/DESIGN_SYSTEM.md §5.1)
#
# C'EST LA PROMESSE DE LA SECTION PRÉCÉDENTE, TENUE. Elle annonçait qu'une card en retard « se
# posera explicitement, avec une date choisie, non avec le temps qui passe » : la voici. Sans elle,
# la pastille `danger` du §5.1 n'était démontrable que contre une réponse SUBSTITUÉE, et la
# Definition of Done de `CRM-046` — « chaque fonctionnalité livrée est démontrable depuis le
# seed » — n'était pas tenue pour elle.
#
# `…0c3` EST SEULE DANS SA COLONNE, et c'est ce qui la désigne (§9.12.1) : la vieillir ne déplace
# aucun cumul et ne change aucun ordre — l'ordre d'une colonne est `position` puis `title`, jamais
# `entered_step_at`. Son seuil est de 14 jours, hérité du nœud `prospection` et non surchargé par
# l'étape ; trente jours placent le retard au double du seuil, hors d'atteinte de l'heure à
# laquelle le seed s'applique.
#
# L'ORDRE DES DEUX INSTRUCTIONS PORTE LA RÈGLE : tout repart à zéro ci-dessus, PUIS la seule card
# voulue en retard recule. Le recul part de `now()` et non de la valeur courante : un rejeu ne
# cumule donc rien, et les trente-neuf autres cards restent à zéro (§9.12.2).
CARD_EN_RETARD='5eed0000-0000-4000-8000-0000000000c3'
psql_seed -c "update public.card_placements p set entered_step_at = now() - interval '30 days' from public.cards c
              where c.id = p.card_id and c.id = '$CARD_EN_RETARD' and p.archived_at is null and c.deleted_at is null;" >/dev/null

# --- 8 octies quater. TROIS AUTRES affaires figées — CRM-062 tranche 3a ------------------------
# @spec CRM-062 (docs/BACKLOG.md) — tranche 3a : le jeu de démonstration de l'écran des affaires
#       figées (docs/SPEC-relances.md §10.2.1, §10.2.2 ; docs/SPEC-seed.md §9.12.6 ligne a révisée)
#
# LA DETTE ÉTAIT NOMMÉE DEPUIS LA TRANCHE 1, et la voici payée. Le §5 de `docs/SPEC-relances.md`
# écrit qu'« une seule ligne suffit à la tranche 1 et ne suffira PAS à la tranche 3 : un écran qui
# liste les affaires figées et n'en montre qu'une ne démontre ni son classement par retard, ni son
# regroupement ». Trois affaires rejoignent donc `…0c3`, et chacune est choisie, jamais tirée.
#
# CE QUE LES QUATRE DÉMONTRENT ENSEMBLE, ET AUCUN DE CES NOMBRES N'EST DÉCORATIF (§10.2.1) :
#
#   * QUATRE RETARDS DEUX À DEUX DISTINCTS — 35, 18, 16, 7 — donc l'ordre `retard_jours desc` du
#     §3.4 est TOTAL sur ce jeu : deux applications rendent la même suite, et une preuve peut
#     asserter la suite entière plutôt qu'un ensemble. Le départage par `title` reste écrit dans la
#     fonction et n'est simplement pas exercé — préférable : une preuve qui dépendrait d'une égalité
#     de retard casserait au premier changement de seuil ;
#   * QUATRE CHANNELS DISTINCTS, donc le regroupement a quatre groupes, et `studio-web` en porte
#     DEUX — le seul cas où un track a plus d'un dossier figé, et donc le seul qui prouve qu'on
#     regroupe par channel et non par track ;
#   * TROIS SEUILS DIFFÉRENTS — 5, 7, 14 — donc la ligne rend une donnée qui varie, et une preuve
#     ne peut pas confondre `seuil_jours` avec une constante ;
#   * TROIS PROFILS, TROIS VUES : l'admin et le business developer en lisent QUATRE, la lectrice
#     TROIS — `…0c3` vit dans `grands-comptes`, dont le track lui est fermé (`CRM-012`). Le refus
#     se mesure désormais comme une LIGNE MANQUANTE DANS UNE LISTE PEUPLÉE, forme bien plus stricte
#     que l'écran vide d'avant cette tranche.
#
# `…0c3` NE BOUGE PAS. Elle reste à trente jours pour un seuil de quatorze : tout ce que
# `docs/SPEC-seed.md` §9.12 écrit d'elle, et tout ce qu'`e2e/ui/anciennete-board.spec.ts` mesure sur
# le board de `grands-comptes`, reste vrai au caractère près. Cette section AJOUTE, elle ne déplace
# pas — c'est pourquoi elle vient après, et non à la place.
#
# LE RECUL PART DE `now()`, comme au-dessus : un rejeu ne cumule rien.
CARD_FIGEE_REFONTE='5eed0000-0000-4000-8000-0000000000c4'   # refonte / studio-web,      seuil 5
CARD_FIGEE_TMA='5eed0000-0000-4000-8000-00000000d007'       # maintenance / studio-web,  seuil 7
CARD_FIGEE_LEGACY='5eed0000-0000-4000-8000-0000000000cf'    # dossiers-2023 / legacy-2023, seuil 5
psql_seed -c "update public.card_placements p set entered_step_at = now() - interval '40 days' from public.cards c
              where c.id = p.card_id and c.id = '$CARD_FIGEE_REFONTE' and p.archived_at is null and c.deleted_at is null;" >/dev/null
psql_seed -c "update public.card_placements p set entered_step_at = now() - interval '25 days' from public.cards c
              where c.id = p.card_id and c.id = '$CARD_FIGEE_TMA' and p.archived_at is null and c.deleted_at is null;" >/dev/null
psql_seed -c "update public.card_placements p set entered_step_at = now() - interval '12 days' from public.cards c
              where c.id = p.card_id and c.id = '$CARD_FIGEE_LEGACY' and p.archived_at is null and c.deleted_at is null;" >/dev/null

au_dela=$(psql_seed -c "
	select count(*) from public.card_placements c
	join public.cards a on a.id = c.card_id
	join public.workflow_steps s on s.id = c.current_step_id
	join public.workflow_nodes_catalog n on n.id = s.node_id
	where c.archived_at is null and a.deleted_at is null
	  and coalesce(s.stale_after_days, n.default_stale_after_days) is not null
	  and now() - c.entered_step_at >=
	      make_interval(days => coalesce(s.stale_after_days, n.default_stale_after_days));")
[ "${au_dela:-0}" = "4" ] || die "ancienneté : $au_dela cards au-delà de leur seuil au lieu de
        quatre — le contrat du §9.12.6 ligne a, révisé par la tranche 3a, n'est pas tenu."

# LA SUITE EST ASSÉRÉE ENTIÈRE, ET PAS SEULEMENT SON COMPTE. Un compte de quatre serait vert même
# si les quatre étaient les mauvaises, ou dans le mauvais ordre — or c'est l'ORDRE que l'écran
# rend, et c'est lui qui doit être tenu par le jeu (§10.2.1 point 1).
suite=$(psql_seed -c "select string_agg(retard_jours::text, ',' order by retard_jours desc)
                        from public.cards_figees();")
[ "$suite" = "35,18,16,7" ] || die "ancienneté : les retards du jeu sont « $suite » au lieu de
        « 35,18,16,7 » — l'ordre total du §10.2.1 n'est pas tenu."

# Ligne e du §9.12.6 : sans une card EN DEÇÀ, « au-delà » ne serait pas un contraste mais un état
# général. Le contrôle est CONSERVÉ tel quel — la tranche 3a en change le complément, pas le sens.
en_deca=$(psql_seed -c "
	select count(*) from public.card_placements c
	join public.cards a on a.id = c.card_id
	join public.workflow_steps s on s.id = c.current_step_id
	join public.workflow_nodes_catalog n on n.id = s.node_id
	where c.archived_at is null and a.deleted_at is null
	  and coalesce(s.stale_after_days, n.default_stale_after_days) is not null
	  and now() - c.entered_step_at <
	      make_interval(days => coalesce(s.stale_after_days, n.default_stale_after_days));")
[ "${en_deca:-0}" -ge 1 ] || die "ancienneté : aucune card en deçà de son seuil — le contraste du
        §9.12.6 ligne e a disparu."
info "Ancienneté : QUATRE affaires figées, quatre dossiers, trois tracks, retards 35/18/16/7 — le
  classement et le regroupement de l'écran se démontrent sur une donnée permanente ; $en_deca cards
  restent en deçà de leur seuil"

# --- 8 octies bis. La relance de la card figée, PAR LE VRAI MÉCANISME — CRM-062 tranche 2 -------
# @spec CRM-062 (docs/BACKLOG.md) — relances automatiques, tranche 2
# @spec docs/SPEC-relances.md §9.9 (ce que le seed démontre, et par quel chemin)
#
# CLAUDE.md §8 interdit de « fabriquer artificiellement des traces censées représenter l'exécution
# d'un processus réel ». L'événement `stalled` du jeu de développement n'est donc PAS inséré par
# une fixture : le seed appelle `app.relancer_cards_figees()`, la fonction même que le job
# quotidien `p2enjoy-relances-cards-figees` appelle.
#
# POURQUOI LE SEED APPELLE PLUTÔT QUE D'ATTENDRE LE JOB. Le job s'amorce dix secondes après
# l'application des migrations, donc AVANT que ce script n'ait antidaté la card ci-dessus : son
# premier passage ne trouve rien, et le suivant n'aura lieu que le lendemain. Sans cet appel, un
# développeur qui monte la pile ne verrait aucune relance de la journée — l'écran vide que le §8
# proscrit.
#
# L'APPEL EST CONVERGENT : rejoué, il n'écrit rien de plus, l'ancre étant l'entrée dans l'étape
# (§9.4). La garde ci-dessous mesure le résultat au lieu de le supposer.
#
# RÉVISÉ PAR LA TRANCHE 3a : les gardes comptaient UNE relance, sur UNE card. Elles en comptent
# désormais QUATRE, une par affaire figée du §10.2.1, et la seconde vérifie qu'il n'en existe
# aucune AILLEURS — c'est elle qui mesure que le prédicat du §2.4 n'a pas débordé.
FIGEES_SQL="'$CARD_EN_RETARD', '$CARD_FIGEE_REFONTE', '$CARD_FIGEE_TMA', '$CARD_FIGEE_LEGACY'"
psql_seed -c "select app.relancer_cards_figees();" >/dev/null
relances=$(psql_seed -c "select count(*) from public.card_events
                          where type = 'stalled' and card_id in ($FIGEES_SQL);")
[ "${relances:-0}" = "4" ] || die "relances : $relances événements « stalled » sur les quatre cards
        figées au lieu de quatre — l'ancrage sur l'entrée dans l'étape du §9.4 n'est pas tenu."
# UNE PAR AFFAIRE, ET PAS QUATRE SUR UNE SEULE : le compte global serait vert si une card en portait
# quatre. Le compte des cards DISTINCTES est le seul qui mesure l'idempotence par affaire.
distinctes=$(psql_seed -c "select count(distinct card_id) from public.card_events
                            where type = 'stalled' and card_id in ($FIGEES_SQL);")
[ "${distinctes:-0}" = "4" ] || die "relances : les événements « stalled » portent sur $distinctes
        affaires au lieu de quatre — une affaire en porte plusieurs, contre le §9.4."
autres=$(psql_seed -c "select count(*) from public.card_events
                        where type = 'stalled' and card_id not in ($FIGEES_SQL);")
[ "${autres:-0}" = "0" ] || die "relances : $autres événements « stalled » hors des quatre cards
        figées du jeu — le prédicat du §2.4 ne tient pas."
info "Relance : les QUATRE affaires figées portent chacune UN événement « stalled », écrit par
  app.relancer_cards_figees() — la fonction que le job quotidien appelle, jamais une fixture"

# --- 8 nonies. Quatre messages RÉELLEMENT reçus — docs/SPEC-seed.md §2.19, CRM-057 -------------
# @spec CRM-060 (docs/BACKLOG.md) — sous-tranche 2 bis : le quatrième message, qui déclenche la
#       règle 3 du classement (docs/SPEC-contacts.md §8.8.8, docs/SPEC-mail-subsystem.md §11.4)
#
# L'INBOX GLOBALE NE SE DÉMONTRE PAS SUR UN ÉCRAN VIDE, et CLAUDE.md §8 interdit d'y suppléer par
# une trace fabriquée : « un e-mail de démonstration doit être envoyé par le véritable mécanisme
# d'envoi local ». Le seed n'écrit donc pas un message : il en FAIT ARRIVER un.
#
# QUATRE MESSAGES, ET CHACUN EXERCE UNE RÈGLE. Le premier vise l'adresse d'une card et sera classé
# par la règle 1 du §4.4 ; le deuxième ne vise que la boîte système et restera NON CLASSÉ ; le
# troisième répond au premier et forme un FIL ; le quatrième est expédié par un CONTACT du
# workspace et arrive non classé ET SUGGÉRÉ — c'est la règle 3, et sans lui le bloc du §5.4 ter du
# design system n'aurait jamais de quoi se rendre.
#
# LES `Message-ID` SONT FIXES : le dédoublonnage du §4.2 fait le reste, un rejeu n'ajoute rien, et
# les captures peuvent dépendre de ces deux objets.
#
# L'ORDRE EST « RELEVER, PUIS ENVOYER SI NÉCESSAIRE, PUIS RELEVER » : relever d'abord ingère ce qui
# dormait déjà dans la boîte après une remise à zéro de la base, et évite d'en déposer un doublon.

MAIL_SYNC_TOKEN=$(env_get "$ENV_FILE" MAIL_SYNC_INTERNAL_TOKEN)
[ -n "$MAIL_SYNC_TOKEN" ] || die "MAIL_SYNC_INTERNAL_TOKEN est absente : la relève ne peut pas être
        déclenchée, et les messages de démonstration ne peuvent pas exister."
command -v docker >/dev/null 2>&1 || die "docker est introuvable : l'envoi réel et la relève réelle
        passent par le conteneur mail-sync (docs/SPEC-seed.md §2.19). Aucune substitution n'est
        prévue — un message forgé en base serait la trace fabriquée que CLAUDE.md §8 proscrit."

MSGID_CLASSE='seed-inbox-classe@p2enjoy.test'
MSGID_NON_CLASSE='seed-inbox-non-classe@p2enjoy.test'
# LE QUATRIÈME MESSAGE EXISTE POUR LA RÈGLE 3 — CRM-060 sous-tranche 2 bis. Il est le SEUL à ne pas
# partir d'une boîte du produit : la règle 3 exige un expéditeur reconnu comme CONTACT du workspace
# (docs/SPEC-contacts.md §8.1), et l'adresse de Léo Marchand n'appartient à aucun compte du CRM.
# Sa boîte est provisionnée par stalwart/provision.sh (docs/SPEC-mail-subsystem.md §11.4).
MSGID_SUGGERE='seed-inbox-suggere@sogexia.example'
CORRESPONDANT=$(env_get "$ENV_FILE" MAIL_DEV_CORRESPONDENT_ADDRESS)
[ -n "$CORRESPONDANT" ] || die "MAIL_DEV_CORRESPONDENT_ADDRESS est absente : le message de
        démonstration de la règle 3 ne peut pas être expédié, et la suggestion de classement
        n'aurait aucun écran où se montrer (docs/SPEC-contacts.md §8.8.8)."
# L'AFFAIRE QUE LA RÈGLE 3 DOIT DÉSIGNER, et elle n'est pas choisie ici : c'est la seule affaire
# ACTIVE de Léo Marchand (§11, garde « exactement UNE card »). Le seed la nomme pour VÉRIFIER la
# suggestion, jamais pour l'écrire — c'est classer_message_automatiquement qui écrit, ou personne.
CARD_SUGGEREE=5eed0000-0000-4000-8000-0000000000c2
# LE TROISIÈME MESSAGE EST UNE RÉPONSE, ET IL EXISTE POUR LE GROUPEMENT — CRM-081 tranche 2 f,
# docs/SPEC-cards.md §16.16.8. MESURÉ le 2026-08-19 : les deux messages ci-dessus portent des clés
# de fil DISTINCTES, donc deux fils d'un message chacun — l'inbox groupée aurait été identique à
# l'inbox d'avant, et aucune capture n'aurait montré la fonctionnalité (CLAUDE.md §8).
MSGID_REPONSE='seed-inbox-reponse@p2enjoy.test'
CARD_COURRIER=5eed0000-0000-4000-8000-0000000000c1   # Refonte du site vitrine

compte_systeme=$(curl -s "$API/rest/v1/mail_inbound_accounts?select=id&imap_username=eq.systeme@$INBOUND_DOMAIN" \
	-H "apikey: $SERVICE_ROLE_KEY" -H "Authorization: Bearer $SERVICE_ROLE_KEY" | jq -r '.[0].id // empty')
[ -n "$compte_systeme" ] || die "la boîte système n'a pas d'identifiant : le §2.17 vient pourtant
        de la poser."

adresse_card=$(curl -s "$API/rest/v1/cards?select=email_local_part&id=eq.$CARD_COURRIER" \
	-H "apikey: $SERVICE_ROLE_KEY" -H "Authorization: Bearer $SERVICE_ROLE_KEY" \
	| jq -r '.[0].email_local_part // empty')
[ -n "$adresse_card" ] || die "la card ${CARD_COURRIER: -2} n'a pas d'adresse : le trigger de la
        migration 11 aurait dû la frapper."

# La relève, déclenchée depuis le conteneur qui la porte. `-T` : pas de pseudo-terminal, sinon la
# sortie est polluée par des retours chariot et `jq` ne lit plus rien.
relever_boite() {
	docker compose exec -T -e JETON="$MAIL_SYNC_TOKEN" -e COMPTE="$compte_systeme" mail-sync \
		python -c '
import os, urllib.error, urllib.request
requete = urllib.request.Request(
    "http://localhost:8080/internal/v1/inbound-accounts/" + os.environ["COMPTE"] + "/poll",
    data=b"", method="POST")
requete.add_header("Authorization", "Bearer " + os.environ["JETON"])
try:
    with urllib.request.urlopen(requete, timeout=300) as reponse:
        print(reponse.read().decode(), end="")
except urllib.error.HTTPError as erreur:
    print(erreur.read().decode(), end="")
' 2>/dev/null
}

messages_seedes() {
	curl -s "$API/rest/v1/mail_messages?select=rfc822_message_id&rfc822_message_id=in.(%3C$MSGID_CLASSE%3E,%3C$MSGID_NON_CLASSE%3E,%3C$MSGID_REPONSE%3E,%3C$MSGID_SUGGERE%3E)" \
		-H "apikey: $SERVICE_ROLE_KEY" -H "Authorization: Bearer $SERVICE_ROLE_KEY" | jq -r 'length'
}

if [ "$(messages_seedes)" != 4 ]; then
	releve=$(relever_boite)
	echo "$releve" | jq -e '.account_id? != null' >/dev/null 2>&1 \
		|| die "la relève n'a rien rendu d'exploitable : « $releve ». Le service mail-sync
        est-il démarré ? (./runDev.sh)"
fi

if [ "$(messages_seedes)" != 4 ]; then
	# LA SOUMISSION AUTHENTIFIÉE, seul chemin d'un message légitime (§15.4). Elle part du conteneur
	# mail-sync parce qu'il est sur le réseau Compose et joint `stalwart` par son nom ; le port
	# publié sur l'hôte servirait aussi, mais un seul mécanisme vaut mieux que deux.
	#
	# L'EXPÉDITEUR EST UNE BOÎTE LOCALE, ET C'EST MESURÉ : soumettre depuis `client.test` — ou même
	# depuis `contact@p2enjoy.test` avec le principal `bizdev@` — est refusé net par le serveur en
	# `501 5.5.4 You are not allowed to send from this address.`. Un principal n'expédie que depuis
	# ses propres adresses. Le correspondant de démonstration est donc Driss, et non un prospect
	# extérieur : le domaine `.test` n'est pas routable et aucun tiers n'existe sur cette pile.
	# La divergence promise par l'identité sortante du §2.18 est de ce fait inapplicable ici :
	# INC-087.
	# DEUX LOTS, ET L'ORDRE DE RÉCEPTION EST ALORS UN FAIT, NON UNE CHANCE — INC-267, décision 619. Envoyés dans
	# la même session, l'original et sa réponse étaient remis dans un ordre que le serveur ne garantit pas, et la
	# réponse a été reçue AVANT l'original. Le premier lot ne porte que l'original ; le second ne part qu'une fois
	# l'original relevé en base. Le contrôle d'ordre, plus bas, le vérifie à chaque passage.
	envoyer_lot() {
	envoi=$(docker compose exec -T \
		-e LOT="$1" \
		-e DEST_CARD="$adresse_card@$INBOUND_DOMAIN" \
		-e DEST_SYSTEME="systeme@$INBOUND_DOMAIN" \
		-e MDP="$MAILBOX_PASSWORD" \
		-e MSGID_CLASSE="$MSGID_CLASSE" \
		-e MSGID_NON_CLASSE="$MSGID_NON_CLASSE" \
		-e MSGID_REPONSE="$MSGID_REPONSE" \
		-e MSGID_SUGGERE="$MSGID_SUGGERE" \
		-e CORRESPONDANT="$CORRESPONDANT" \
		mail-sync python -c '
import os, smtplib
from email.message import EmailMessage

def composer(objet, destinataire, identifiant, corps, repond_a=None, expediteur="bizdev@p2enjoy.test"):
    message = EmailMessage()
    message["From"] = expediteur
    message["To"] = destinataire
    message["Subject"] = objet
    message["Message-ID"] = "<" + identifiant + ">"
    # LES DEUX EN-TÊTES, ET PAS SEULEMENT « In-Reply-To » : c est « References » que
    # `app.cle_fil` lit (docs/SPEC-cards.md §16.14.2), et un message qui ne porterait que le
    # premier resterait sa propre racine — donc un fil de plus, pas un fil de deux.
    if repond_a is not None:
        message["In-Reply-To"] = "<" + repond_a + ">"
        message["References"] = "<" + repond_a + ">"
    message.set_content(corps)
    return message

messages = [
    composer("Demande de devis — refonte", os.environ["DEST_CARD"], os.environ["MSGID_CLASSE"],
             "Bonjour,\n\nNous souhaitons un devis pour la refonte de notre site vitrine.\n\n"
             "Merci d avance,\nSolène Ferrand"),
    composer("Candidature spontanée", os.environ["DEST_SYSTEME"], os.environ["MSGID_NON_CLASSE"],
             "Bonjour,\n\nJe vous adresse ma candidature spontanée pour un poste de développeur.\n\n"
             "Cordialement,\nMalik Ferreira"),
    composer("Re: Demande de devis — refonte", os.environ["DEST_CARD"],
             os.environ["MSGID_REPONSE"],
             "Bonjour,\n\nJ ajoute une precision : le site devra rester en ligne pendant la "
             "refonte.\n\nBien a vous,\nSolène Ferrand",
             repond_a=os.environ["MSGID_CLASSE"]),
]
# LE QUATRIÈME PART D UNE AUTRE BOÎTE, ET C EST UNE SECONDE SESSION — CRM-060 sous-tranche 2 bis.
# MESURÉ : un principal n expédie que depuis SES propres adresses, et le serveur refuse tout autre
# From en « 501 5.5.4 You are not allowed to send from this address. ». Ouvrir une seconde session
# authentifiée est donc le SEUL chemin honnête : le From ne ment pas, et rien n est forgé.
suggere = composer("Point d’avancement — migration ERP", os.environ["DEST_SYSTEME"],
                   os.environ["MSGID_SUGGERE"],
                   "Bonjour,\n\nOù en sommes-nous du chantier de migration ? Le comité se réunit "
                   "vendredi et j’aimerais lui présenter un point d’étape."
                   "\n\nBien cordialement,\nLéo Marchand",
                   expediteur=os.environ["CORRESPONDANT"])

# Le premier lot : l original seul. Le second : tout le reste, dont sa réponse.
lot = messages[:1] if os.environ["LOT"] == "premier" else messages[1:]
session = smtplib.SMTP("stalwart", 587, timeout=60)
session.ehlo()
session.login("bizdev@p2enjoy.test", os.environ["MDP"])
for message in lot:
    session.send_message(message)
session.quit()

if os.environ["LOT"] != "premier":
    session_correspondant = smtplib.SMTP("stalwart", 587, timeout=60)
    session_correspondant.ehlo()
    session_correspondant.login(os.environ["CORRESPONDANT"], os.environ["MDP"])
    session_correspondant.send_message(suggere)
    session_correspondant.quit()
print("envoyes")
' 2>&1) || die "l envoi des messages de démonstration ($1) a échoué : « $envoi »"
	[ "${envoi##*$'\n'}" = "envoyes" ] || die "l envoi des messages de démonstration ($1) n a rien
        confirmé : « $envoi »"
	}

	# La remise n'est pas instantanée : le serveur accepte, puis dépose. Des tentatives espacées valent mieux
	# qu'un délai fixe, qui serait soit trop court, soit du temps perdu. `$1` : le nombre de messages attendus.
	relever_jusqua() {
		for _tentative in 1 2 3 4 5 6 7 8; do
			relever_boite >/dev/null
			[ "$(messages_seedes)" -ge "$1" ] && return 0
			sleep 3
		done
		return 0
	}

	original_present=$(curl -s "$API/rest/v1/mail_messages?select=id&rfc822_message_id=eq.%3C$MSGID_CLASSE%3E" \
		-H "apikey: $SERVICE_ROLE_KEY" -H "Authorization: Bearer $SERVICE_ROLE_KEY" | jq -r 'length')
	if [ "$original_present" = 0 ]; then
		envoyer_lot premier
		relever_jusqua 1
		original_present=$(curl -s "$API/rest/v1/mail_messages?select=id&rfc822_message_id=eq.%3C$MSGID_CLASSE%3E" \
			-H "apikey: $SERVICE_ROLE_KEY" -H "Authorization: Bearer $SERVICE_ROLE_KEY" | jq -r 'length')
		[ "$original_present" = 1 ] || die "l original du fil de démonstration n est pas arrivé en base : sa
        réponse ne part pas avant lui (INC-267)."
	fi
	envoyer_lot suite
	relever_jusqua 4
fi

[ "$(messages_seedes)" = 4 ] || die "les quatre messages de démonstration ne sont pas arrivés en base
        après relève : l inbox globale serait vide, et le §2.19 ne serait pas tenu."

# L'ORDRE DU FIL EST UN CONTRAT, ET IL EST VÉRIFIÉ À CHAQUE PASSAGE — INC-267, décision 619. La réponse doit être
# reçue APRÈS l'original : c'est elle qu'ouvre le fil, « son message le plus récent » (docs/SPEC-cards.md §16.14).
# MESURÉ le 2026-10-02 : envoyés dans la même session SMTP, la réponse avait été reçue 90 ms AVANT l'original.
ordre_fil=$(curl -s "$API/rest/v1/mail_messages?select=rfc822_message_id,received_at&rfc822_message_id=in.(%3C$MSGID_CLASSE%3E,%3C$MSGID_REPONSE%3E)" \
	-H "apikey: $SERVICE_ROLE_KEY" -H "Authorization: Bearer $SERVICE_ROLE_KEY" \
	| jq -r --arg o "<$MSGID_CLASSE>" --arg r "<$MSGID_REPONSE>" \
		'(map(select(.rfc822_message_id == $o))[0].received_at) as $ro
		 | (map(select(.rfc822_message_id == $r))[0].received_at) as $rr
		 | if ($ro != null and $rr != null and $ro < $rr) then "ordonne" else "desordre \($ro) \($rr)" end')
[ "$ordre_fil" = ordonne ] || die "le fil de démonstration est en désordre : la réponse n'est pas reçue après
        l'original ($ordre_fil). Le seed ne le répare pas en place — la boîte garde son ordre de remise :
        ./resetMe.sh le reconstruit dans l'ordre (INC-267)."
info "Fil de démonstration : l'original reçu avant sa réponse — INC-267"

etat_courrier=$(curl -s "$API/rest/v1/mail_messages?select=rfc822_message_id,classification,card_id&rfc822_message_id=in.(%3C$MSGID_CLASSE%3E,%3C$MSGID_NON_CLASSE%3E)" \
	-H "apikey: $SERVICE_ROLE_KEY" -H "Authorization: Bearer $SERVICE_ROLE_KEY")
classe=$(echo "$etat_courrier" | jq -r --arg m "<$MSGID_CLASSE>" \
	'.[] | select(.rfc822_message_id == $m) | .card_id // "aucune"')
non_classe=$(echo "$etat_courrier" | jq -r --arg m "<$MSGID_NON_CLASSE>" \
	'.[] | select(.rfc822_message_id == $m) | .classification')
[ "$classe" = "$CARD_COURRIER" ] || die "le message adressé à la card ${CARD_COURRIER: -2} n a pas
        été classé par la règle 1 : card_id = « $classe ». Le seed ne force RIEN en base — c est
        classer_message_automatiquement qui écrit, ou personne."
[ "$non_classe" = unclassified ] || die "le message adressé à la seule boîte système est « $non_classe »
        au lieu de « unclassified » : le panneau des non classés serait vide."
# LE FIL EST VÉRIFIÉ, ET NON SUPPOSÉ — CRM-081 tranche 2 f, docs/SPEC-cards.md §16.16.8.
#
# LE SEED EST UN CONTRAT, et celui-ci promet un fil de DEUX messages dans la card ${CARD_COURRIER: -2}.
# Il ne tient que si la chaîne `References` du message reçu a été PERSISTÉE : sans le correctif du
# §16.16.2, `mail-sync` composait sa charge d insertion sans `references_ids`, la colonne retombait
# sur son défaut vide, et la réponse devenait sa propre racine — deux fils au lieu d un, sans la
# moindre erreur. Un seed qui accepterait un fil coupé ne serait plus un contrat : il annoncerait
# une démonstration que l écran ne pourrait pas faire.
references_reponse=$(curl -s "$API/rest/v1/mail_messages?select=references_ids&rfc822_message_id=eq.%3C$MSGID_REPONSE%3E" \
	-H "apikey: $SERVICE_ROLE_KEY" -H "Authorization: Bearer $SERVICE_ROLE_KEY" | jq -r '.[0].references_ids | join(",")')
[ "$references_reponse" = "<$MSGID_CLASSE>" ] || die "la réponse de démonstration porte
        « $references_reponse » au lieu de « <$MSGID_CLASSE> » : la chaîne References n a pas été
        persistée à l ingestion, et le fil de la card ${CARD_COURRIER: -2} serait COUPÉ en deux. Le
        service mail-sync est-il à jour ? (docs/SPEC-cards.md §16.16.2)"

# LA CLÉ DE FIL EST RELUE EN BASE, par la fonction que le produit emploie : deux définitions
# concordantes valent mieux qu une supposition sur la forme des en-têtes.
fils_card=$(psql_seed -c "select count(distinct app.cle_fil(references_ids, rfc822_message_id))
                          from public.mail_messages where card_id = '$CARD_COURRIER';" | tr -d ' ')
[ "$fils_card" = 1 ] || die "la card ${CARD_COURRIER: -2} porte $fils_card fils au lieu d un seul :
        le groupement du §16.16.3 n aurait rien à grouper."

# LA SUGGESTION EST VÉRIFIÉE, ET NON SUPPOSÉE — CRM-060 sous-tranche 2 bis,
# docs/SPEC-contacts.md §8.8.8. Le seed est un CONTRAT, et celui-ci promet un message non classé
# PORTEUR d un indice : sans lui, le bloc de suggestion du §5.4 ter n a rien à rendre, aucune
# capture ne montre la fonctionnalité, et le parcours d interface n a pas de sujet. Les trois
# valeurs sont relues ensemble parce qu elles se tiennent : une suggestion ne vit que sur un
# message non classé (§8.3), et un message classé par erreur aurait perdu son indice sans bruit.
etat_suggere=$(curl -s "$API/rest/v1/mail_messages?select=classification,card_id,suggested_card_id&rfc822_message_id=eq.%3C$MSGID_SUGGERE%3E" \
	-H "apikey: $SERVICE_ROLE_KEY" -H "Authorization: Bearer $SERVICE_ROLE_KEY")
classement_suggere=$(echo "$etat_suggere" | jq -r '.[0].classification // "absent"')
card_suggeree=$(echo "$etat_suggere" | jq -r '.[0].suggested_card_id // "aucune"')
[ "$classement_suggere" = unclassified ] || die "le message du correspondant est « $classement_suggere »
        au lieu de « unclassified » : la règle 3 SUGGÈRE, elle ne classe pas (docs/SPEC-contacts.md
        §8.1). Le bloc de suggestion ne se rendrait sur aucun message."
[ "$card_suggeree" = "$CARD_SUGGEREE" ] || die "le message du correspondant suggère « $card_suggeree »
        au lieu de « $CARD_SUGGEREE » : la règle 3 ne s est pas déclenchée, ou Léo Marchand n est
        plus rattaché à EXACTEMENT UNE affaire active (§11). La boîte
        « $CORRESPONDANT » est-elle provisionnée, et son adresse est-elle bien celle du contact
        seedé ? (stalwart/provision.sh, docs/SPEC-mail-subsystem.md §11.4)"

info "Courrier : 4 messages réellement reçus — deux classés sur ${CARD_COURRIER: -2} par la règle 1"
info "          et réunis en UN SEUL fil, un non classé pour le panneau de tri (§16.16.8),"
info "          et un non classé MAIS SUGGÉRÉ vers ${CARD_SUGGEREE: -2} par la règle 3 (CRM-060)."
info "          Rien n a été forgé en base (§2.19)"

# --- La lecture du fil par le compte administrateur — CRM-057 tranche 2, docs/SPEC-seed.md §2.19 bis ------
# @spec CRM-057 (docs/BACKLOG.md) — tranche 2 : lu / non lu ; docs/SPEC-mail-subsystem.md §18 bis.6 ;
#       docs/SPEC-seed.md §2.19 bis ; docs/JOURNAL.md décisions 715 et 716
#
# L ÉCRAN NE DÉMONTRE L ÉTAT LU QUE S IL EN PORTE LES DEUX FACES. Le compte administrateur OUVRE le fil
# « Demande de devis — refonte » par la VRAIE fonction et avec SON jeton : ses deux messages sont lus
# pour lui, les deux non classés restent non lus. Rien n est écrit en table : `mark_messages_read` est
# la seule porte, et `authenticated` n a aucun privilège d écriture sur `mail_message_reads`.
# Idempotent : la fonction ignore une lecture déjà posée (`on conflict do nothing`).
ids_fil_lu=$(psql_seed -c "select string_agg('\"' || id || '\"', ',' order by received_at)
                           from public.mail_messages where card_id = '$CARD_COURRIER';" | tr -d ' ')
code=$(api_admin POST /rest/v1/rpc/mark_messages_read -d "{\"p_message_ids\":[$ids_fil_lu]}")
attendu "$code" "lecture du fil de ${CARD_COURRIER: -2} par le compte administrateur" 200
[ "$(cat "$CORPS")" = 2 ] || die "l ouverture du fil de ${CARD_COURRIER: -2} a rendu « $(cat "$CORPS") »
        message(s) lu(s) au lieu de 2 : le fil ne porte plus ses deux messages, ou le compte
        administrateur ne les voit plus (docs/SPEC-mail-subsystem.md §18 bis.6)."
# L ÉTAT EST RÉTABLI, PAS SEULEMENT COMPLÉTÉ : ouvrir un fil le marque lu, et les parcours d interface
# qui ouvrent les deux non classés laissent donc des lectures du compte administrateur. Rejouer le seed
# les remet non lues — par `mark_message_unread`, la vraie fonction, avec le même jeton —, sans quoi
# l état de démonstration dépendrait des preuves lancées depuis le dernier seed.
for msgid in "$MSGID_NON_CLASSE" "$MSGID_SUGGERE"; do
	id_non_lu=$(psql_seed -c "select id from public.mail_messages where rfc822_message_id = '<$msgid>';" | tr -d ' ')
	[ -n "$id_non_lu" ] || die "le message <$msgid> du seed est introuvable : il ne peut pas être remis non lu."
	code=$(api_admin POST /rest/v1/rpc/mark_message_unread -d "{\"p_message_id\":\"$id_non_lu\"}")
	attendu "$code" "remise à non lu de <$msgid> pour le compte administrateur" 200
done
# RÉVISÉ par `CRM-138` T5 (docs/SPEC-seed.md §45) : un message EN CORBEILLE n'est plus dans l'inbox (§29.4), et le
# courrier non classé que le §45 efface n'est pas compté — mesuré au second passage, où il existe déjà ici.
# RÉVISÉ par INC-359 : la garde compte les DEUX messages qu'elle vient de remettre non lus, et eux seuls. Compter tous les
# non-classés la rendait dépendante de l'ordre des sections : l'invitation HTML du §44, non classée et jamais ouverte par
# le seed, naît plus loin — absente au premier passage, comptée au rejeu (3 au lieu de 2).
non_lus_admin=$(psql_seed -c "select count(*) from public.mail_messages m
                               where m.card_id is null and m.direction = 'inbound' and m.deleted_at is null
                                 and m.rfc822_message_id in ('<$MSGID_NON_CLASSE>', '<$MSGID_SUGGERE>')
                                 and not exists (select 1 from public.mail_message_reads r
                                                  where r.message_id = m.id
                                                    and r.user_id = '5eed0000-0000-4000-8000-000000000011');" | tr -d ' ')
[ "$non_lus_admin" = 2 ] || die "le compte administrateur a $non_lus_admin non classé(s) non lu(s) au lieu de 2."
info "Lecture : le fil de ${CARD_COURRIER: -2} est lu par le compte administrateur, les deux non classés restent non lus"

# --- Un envoi avec copie cachée et pièce jointe — CRM-058 tranche 2, docs/SPEC-seed.md §2.19 ter --------------------
# @spec CRM-058 (docs/BACKLOG.md) — tranche 2 : copie cachée et pièces jointes à l'envoi ; docs/SPEC-mail-subsystem.md
#       §19 bis.6 ; docs/SPEC-seed.md §2.19 ter ; docs/JOURNAL.md décisions 719 et 720
#
# LE VRAI CHEMIN, DE BOUT EN BOUT : le fichier est déposé par l'API de stockage avec le jeton du compte administrateur,
# le message mis en file par la vraie garde, puis SOUMIS par le vrai worker. Rien n'est écrit en table à la main.
# L'AFFAIRE N'EST PAS CELLE DU COURRIER REÇU : « Refonte du monitoring — Vertuo » (Studio web) ne portait aucun message,
# et les comptes de « Refonte du site vitrine » sont figés par les preuves de l'inbox.
# IDEMPOTENT : un envoi déjà archivé sous cet objet n'est pas refait — rejouer le seed ne renvoie aucun courrier.
CARD_ENVOI_SEED=5eed0000-0000-4000-8000-00000000d012
OBJET_ENVOI_SEED='Proposition de refonte du monitoring (pièce jointe)'
deja_envoye=$(curl -s "$API/rest/v1/mail_messages?select=id&direction=eq.outbound&card_id=eq.$CARD_ENVOI_SEED&subject=eq.$(jq -rn --arg s "$OBJET_ENVOI_SEED" '$s|@uri')" \
	-H "apikey: $SERVICE_ROLE_KEY" -H "Authorization: Bearer $SERVICE_ROLE_KEY" | jq -r 'length')
if [ "$deja_envoye" = 0 ]; then
	chemin_piece="5eed0000-0000-4000-8000-000000000001/5eed0000-0000-4000-8000-000000000011/$(cat /proc/sys/kernel/random/uuid)/proposition-monitoring.txt"
	code=$(printf 'Proposition de refonte du monitoring\nVersion 1, chiffrage joint au message.\n' \
		| curl -s -o "$CORPS" -w '%{http_code}' -X POST "$API/storage/v1/object/mail-outbound-attachments/$chemin_piece" \
			-H "apikey: $ANON_KEY" -H "Authorization: Bearer $JETON_ADMIN" -H 'Content-Type: text/plain' --data-binary @-)
	attendu "$code" "dépôt de la pièce jointe de démonstration" 200
	# L'IDENTITÉ DE CAMILLE, non celle du service : la base refuse désormais celle-ci à toute personne (décision 805).
	identite_camille=$(curl -s "$API/rest/v1/mail_outbound_identities?select=id&owner_id=eq.5eed0000-0000-4000-8000-000000000011&is_default=is.true" \
		-H "apikey: $SERVICE_ROLE_KEY" -H "Authorization: Bearer $SERVICE_ROLE_KEY" | jq -r '.[0].id // empty')
	[ -n "$identite_camille" ] || die "l'identité de Camille est introuvable : l'envoi de démonstration ne peut pas partir."
	code=$(api_admin POST /rest/v1/rpc/queue_outbound_email -d "$(jq -n \
		--arg card "$CARD_ENVOI_SEED" --arg id "$identite_camille" --arg objet "$OBJET_ENVOI_SEED" \
		--arg cci "$CORRESPONDANT" --arg piece "$chemin_piece" \
		'{p_card_id: $card, p_identity_id: $id, p_to: ["bizdev@p2enjoy.test"], p_subject: $objet,
		  p_body_text: "Bonjour,\n\nVous trouverez notre proposition jointe.", p_bcc: [$cci], p_attachments: [$piece]}')")
	attendu "$code" "mise en file de l'envoi de démonstration" 200
	passe=$(docker compose exec -T -e JETON="$MAIL_SYNC_TOKEN" mail-sync python -c '
import os, urllib.error, urllib.request
r = urllib.request.Request("http://localhost:8080/internal/v1/outbox/flush", data=b"", method="POST")
r.add_header("Authorization", "Bearer " + os.environ["JETON"])
try:
    with urllib.request.urlopen(r, timeout=300) as s:
        print(s.read().decode(), end="")
except urllib.error.HTTPError as e:
    print(e.read().decode(), end="")
' 2>/dev/null)
	# `CRM-158` (docs/SPEC-mail-subsystem.md §34.7, SPEC-seed §42 révisé) : la boucle d'envoi a pu le soumettre avant cette
	# passe, qui reste un accélérateur ; le seed attend SA ligne `sent`, jamais les compteurs.
	# INC-312 (docs/SPEC-test-harness.md §3.20) : JUSQU'À 150 SECONDES, et non soixante. Juste après une reconstruction, le worker peut trouver le stockage
	# injoignable et reprogrammer l'envoi : son premier délai de reprise vaut 60 s (`mail-sync/src/mail_sync/backoff.py`, `DELAI_INITIAL_SECONDES`), plus une
	# période de la boucle d'envoi — la reprise tombait au plus tôt à la limite de l'ancienne attente, et le seed mourait sans rapport avec son sujet.
	# À l'échec, il CITE l'état de l'envoi (statut, dernière erreur, essais) : la cause se lit, elle n'est plus à deviner.
	url_envoi_seed="$API/rest/v1/mail_outbox?select=status,last_error,attempts&card_id=eq.$CARD_ENVOI_SEED&subject=eq.$(jq -rn --arg s "$OBJET_ENVOI_SEED" '$s|@uri')"
	for _ in $(seq 1 150); do
		etat_envoi_seed=$(curl -s "$url_envoi_seed" \
			-H "apikey: $SERVICE_ROLE_KEY" -H "Authorization: Bearer $SERVICE_ROLE_KEY" | jq -r '.[0].status // empty')
		[ "$etat_envoi_seed" = sent ] && break
		sleep 1
	done
	[ "$etat_envoi_seed" = sent ] || die "le worker n'a pas soumis l'envoi de démonstration en 150 s (« $etat_envoi_seed ») : $passe
        état de l'envoi : $(curl -s "$url_envoi_seed" -H "apikey: $SERVICE_ROLE_KEY" -H "Authorization: Bearer $SERVICE_ROLE_KEY" | jq -c '.[0] // "aucune ligne"')"
fi
archive_envoi=$(curl -s "$API/rest/v1/mail_messages?select=bcc_addresses,mail_attachments(filename)&direction=eq.outbound&card_id=eq.$CARD_ENVOI_SEED&subject=eq.$(jq -rn --arg s "$OBJET_ENVOI_SEED" '$s|@uri')" \
	-H "apikey: $SERVICE_ROLE_KEY" -H "Authorization: Bearer $SERVICE_ROLE_KEY")
[ "$(echo "$archive_envoi" | jq -r '.[0].bcc_addresses[0] // empty')" = "$CORRESPONDANT" ] \
	&& [ "$(echo "$archive_envoi" | jq -r '.[0].mail_attachments | length')" = 1 ] \
	|| die "l'envoi de démonstration n'est pas archivé avec sa copie cachée et sa pièce : $archive_envoi"
info "Envoi : « $OBJET_ENVOI_SEED » soumis par le worker, copie cachée et pièce jointe archivées sur ${CARD_ENVOI_SEED: -4}"

# --- L'outbox : un envoi en file après une panne, un échec, un annulé — CRM-144 T5, docs/SPEC-seed.md §42 ----------------
# @spec CRM-144 (docs/BACKLOG.md) — tranche T5 : les trois dossiers de l'outbox peuplés par les vrais chemins
#       (docs/SPEC-seed.md §42 ; docs/SPEC-mail-subsystem.md §28.10 ; décision 913)
#
# RIEN N'EST ÉCRIT DANS `mail_outbox` À LA MAIN : deux identités de Camille posées par la vraie fonction, trois envois mis
# en file par la vraie garde sous son jeton, une annulation par la vraie fonction, puis une passe du vrai worker, qui
# rencontre deux vraies pannes — une connexion refusée (rien n'écoute sur le port 1 de `stalwart`), un mot de passe refusé.
# REJOUABLE : un envoi déjà présent sous son objet n'est pas refait, et le rejeu ne fait rien partir.
OBJET_OUTBOX_FILE='Relance du devis de monitoring'
OBJET_OUTBOX_ECHEC="Facture d'acompte — monitoring"
OBJET_OUTBOX_ANNULE='Proposition à retirer'
CAMILLE_ID=5eed0000-0000-4000-8000-000000000011
envoi_outbox() { # envoi_outbox <objet> → l'état et le motif de l'envoi de cet objet sur l'affaire, s'il existe
	curl -s "$API/rest/v1/mail_outbox?select=id,status,last_error,attempts&card_id=eq.$CARD_ENVOI_SEED&subject=eq.$(jq -rn --arg s "$1" '$s|@uri')" \
		-H "apikey: $SERVICE_ROLE_KEY" -H "Authorization: Bearer $SERVICE_ROLE_KEY"
}
identite_demo() { # identite_demo <libellé> <adresse> <port> <mot de passe>
	code=$(api_admin POST /rest/v1/rpc/upsert_mail_outbound_identity \
		-d "$(jq -nc --arg ws "$WS_ID" --arg l "$1" --arg f "$2" --arg u "admin@$PERSONAL_DOMAIN" --argjson port "$3" \
		         --arg p "$4" --arg o "$CAMILLE_ID" \
		      '{p_workspace_id: $ws, p_label: $l, p_smtp_host: "stalwart", p_smtp_port: $port, p_smtp_security: "none",
		        p_smtp_username: $u, p_from_address: $f, p_password: $p, p_owner_id: $o, p_is_default: false}')")
	attendu "$code" "configuration de l'identité de démonstration « $1 »" 200
	curl -s "$API/rest/v1/mail_outbound_identities?select=id&from_address=eq.$(jq -rn --arg s "$2" '$s|@uri')" \
		-H "apikey: $SERVICE_ROLE_KEY" -H "Authorization: Bearer $SERVICE_ROLE_KEY" | jq -r '.[0].id // empty'
}
mettre_en_file() { # mettre_en_file <identité> <objet> → l'identifiant de l'envoi
	code=$(api_admin POST /rest/v1/rpc/queue_outbound_email -d "$(jq -n \
		--arg card "$CARD_ENVOI_SEED" --arg id "$1" --arg objet "$2" \
		'{p_card_id: $card, p_identity_id: $id, p_to: ["bizdev@p2enjoy.test"], p_subject: $objet,
		  p_body_text: "Bonjour,\n\nCe message illustre l’outbox du CRM."}')")
	attendu "$code" "mise en file de « $2 »" 200
	jq -r '.' "$CORPS"
}
IDENTITE_INJOIGNABLE=$(identite_demo 'Relances — serveur injoignable' "relances@$PERSONAL_DOMAIN" 1 "$MAILBOX_PASSWORD")
IDENTITE_REFUSEE=$(identite_demo 'Factures — mot de passe refusé' "factures@$PERSONAL_DOMAIN" 587 'mot-de-passe-refuse')
[ -n "$IDENTITE_INJOIGNABLE" ] && [ -n "$IDENTITE_REFUSEE" ] || die "les identités de démonstration de l'outbox sont introuvables."
OUTBOX_CREEE=false
if [ "$(envoi_outbox "$OBJET_OUTBOX_FILE" | jq -r 'length')" = 0 ]; then
	OUTBOX_CREEE=true
	# L'ANNULÉ D'ABORD, avant toute passe : il est mis en file puis annulé sous le jeton de son autrice. Si le worker local
	# l'a pris entre-temps, la connexion refusée le rend aussitôt à la file, et l'annulation est retentée.
	id_annule=$(mettre_en_file "$IDENTITE_INJOIGNABLE" "$OBJET_OUTBOX_ANNULE")
	for essai in 1 2 3 4 5; do
		code=$(api_admin POST /rest/v1/rpc/cancel_outbound_email -d "$(jq -nc --arg id "$id_annule" '{p_outbox_id: $id}')")
		[ "$code" = 200 ] && break
		grep -q 'outbox_sending' "$CORPS" || die "annulation de « $OBJET_OUTBOX_ANNULE » refusée : $(cat "$CORPS")"
		sleep 2
	done
	attendu "$code" "annulation de « $OBJET_OUTBOX_ANNULE »" 200
	mettre_en_file "$IDENTITE_INJOIGNABLE" "$OBJET_OUTBOX_FILE" >/dev/null
	mettre_en_file "$IDENTITE_REFUSEE" "$OBJET_OUTBOX_ECHEC" >/dev/null
	passe=$(docker compose exec -T -e JETON="$MAIL_SYNC_TOKEN" mail-sync python -c '
import os, urllib.error, urllib.request
r = urllib.request.Request("http://localhost:8080/internal/v1/outbox/flush", data=b"", method="POST")
r.add_header("Authorization", "Bearer " + os.environ["JETON"])
try:
    with urllib.request.urlopen(r, timeout=300) as s:
        print(s.read().decode(), end="")
except urllib.error.HTTPError as e:
    print(e.read().decode(), end="")
' 2>/dev/null)
	info "Outbox : passe du worker — $passe"
fi
# `CRM-158` (§34.7) : la boucle d'envoi a pu traiter les deux envois avant la passe du seed — ou les tenir `sending` à cet
# instant. Le seed attend que chacun porte son motif (soixante secondes au plus) avant de constater.
if [ "$OUTBOX_CREEE" = true ]; then
	for _ in $(seq 1 60); do
		etat_file=$(envoi_outbox "$OBJET_OUTBOX_FILE" | jq -r '.[0] | "\(.status):\(.last_error)"')
		etat_echec=$(envoi_outbox "$OBJET_OUTBOX_ECHEC" | jq -r '.[0] | "\(.status):\(.last_error)"')
		case "$etat_file:$etat_echec" in *:null:* | *:null) sleep 1 ;; *) break ;; esac
	done
fi
# LE SEED CONSTATE les trois états QU'IL VIENT DE CRÉER. Au rejeu, les envois sont ceux d'une démonstration vivante : les
# passes du worker ont pu rejouer l'envoi en file jusqu'à l'échec (cinq essais, §42), une personne a pu l'annuler ou
# réessayer l'échec depuis l'écran. Le rejeu ne les juge donc pas ; il dit ce qu'il trouve.
etat_file=$(envoi_outbox "$OBJET_OUTBOX_FILE" | jq -r '.[0] | "\(.status):\(.last_error)"')
etat_echec=$(envoi_outbox "$OBJET_OUTBOX_ECHEC" | jq -r '.[0] | "\(.status):\(.last_error)"')
if [ "$OUTBOX_CREEE" = false ]; then
	info "Outbox : déjà présente — « $OBJET_OUTBOX_FILE » ($etat_file), « $OBJET_OUTBOX_ECHEC » ($etat_echec)"
else
case "$etat_file" in
	queued:connection_refused | sending:connection_refused) ;;
	*) die "l'envoi « $OBJET_OUTBOX_FILE » est « $etat_file » au lieu d'être en file après une connexion refusée.
        Le port 1 de stalwart écoute-t-il ? Le worker a-t-il fait sa passe ?" ;;
esac
[ "$etat_echec" = 'failed:auth_failed' ] \
	|| die "l'envoi « $OBJET_OUTBOX_ECHEC » est « $etat_echec » au lieu de « failed:auth_failed »."
id_annule=$(envoi_outbox "$OBJET_OUTBOX_ANNULE" | jq -r '.[0].id // empty')
[ "$(envoi_outbox "$OBJET_OUTBOX_ANNULE" | jq -r '.[0].status')" = cancelled ] \
	|| die "l'envoi « $OBJET_OUTBOX_ANNULE » n'est pas annulé."
evenement_annule=$(curl -s "$API/rest/v1/card_events?select=actor_id&type=eq.mail_cancelled&payload->>outbox_id=eq.$id_annule" \
	-H "apikey: $SERVICE_ROLE_KEY" -H "Authorization: Bearer $SERVICE_ROLE_KEY" | jq -r '.[0].actor_id // empty')
[ "$evenement_annule" = "$CAMILLE_ID" ] \
	|| die "le fil de l'affaire ne porte pas « Envoi annulé » par Camille pour « $OBJET_OUTBOX_ANNULE »."
info "Outbox : « $OBJET_OUTBOX_FILE » ($etat_file), « $OBJET_OUTBOX_ECHEC » ($etat_echec), « $OBJET_OUTBOX_ANNULE » annulé par Camille"
fi

# --- Un courrier reçu avec cinq pièces jointes — CRM-074 T3, docs/SPEC-seed.md §35 ------------------------------------
# @spec CRM-074 (docs/BACKLOG.md) — tranche T3 : l'aperçu des pièces jointes et leur texte extrait se démontrent sur un
#       courrier RÉELLEMENT reçu — soumis en SMTP authentifié, relevé par mail-sync, analysé par l'antivirus local, classé
#       par la règle 1, son texte extrait par la vraie boucle (docs/SPEC-pieces-jointes.md §8, CLAUDE.md §8)
#
# Les cinq fichiers sont ceux de `supabase/seed/pieces-jointes/`, reproductibles (`generer.py`). Driss les adresse à
# l'affaire « Refonte du monitoring — Vertuo » : un PDF avec texte, un PDF numérisé sans texte, une image, un document Word
# et un classeur Excel. `Message-ID` fixe : rejouer le seed n'envoie rien de plus. L'extraction est déclenchée par la route
# interne, comme l'envoi l'est par la sienne, pour que l'état soit FINAL quand le seed s'achève : la boucle de trente
# secondes ferait la même chose, plus tard.
MSGID_PIECES='seed-pieces-jointes@p2enjoy.test'
OBJET_PIECES='Dossier de consultation — monitoring Vertuo'
DOSSIER_PIECES="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/pieces-jointes"

message_pieces() {
	curl -s "$API/rest/v1/mail_messages?select=id,card_id&rfc822_message_id=eq.%3C$MSGID_PIECES%3E" \
		-H "apikey: $SERVICE_ROLE_KEY" -H "Authorization: Bearer $SERVICE_ROLE_KEY"
}

if [ "$(message_pieces | jq -r 'length')" = 0 ]; then
	adresse_monitoring=$(curl -s "$API/rest/v1/cards?select=email_local_part&id=eq.$CARD_ENVOI_SEED" \
		-H "apikey: $SERVICE_ROLE_KEY" -H "Authorization: Bearer $SERVICE_ROLE_KEY" | jq -r '.[0].email_local_part // empty')
	[ -n "$adresse_monitoring" ] || die "l'affaire ${CARD_ENVOI_SEED: -4} n'a pas d'adresse : le courrier aux pièces jointes ne peut pas lui être adressé."
	envoi_pieces=$(docker compose exec -T \
		-e DEST="$adresse_monitoring@$INBOUND_DOMAIN" -e MDP="$MAILBOX_PASSWORD" -e MSGID="$MSGID_PIECES" -e OBJET="$OBJET_PIECES" \
		-e PDF="$(base64 -w0 "$DOSSIER_PIECES/devis-refonte-vertuo.pdf")" \
		-e SCAN="$(base64 -w0 "$DOSSIER_PIECES/plan-signe-scanne.pdf")" \
		-e PNG="$(base64 -w0 "$DOSSIER_PIECES/maquette-accueil.png")" \
		-e DOCX="$(base64 -w0 "$DOSSIER_PIECES/cahier-des-charges.docx")" \
		-e XLSX="$(base64 -w0 "$DOSSIER_PIECES/budget-previsionnel.xlsx")" \
		mail-sync python -c '
import base64, os, smtplib
from email.message import EmailMessage

message = EmailMessage()
message["From"] = "bizdev@p2enjoy.test"
message["To"] = os.environ["DEST"]
message["Subject"] = os.environ["OBJET"]
message["Message-ID"] = "<" + os.environ["MSGID"] + ">"
message.set_content("Bonjour,\n\nVoici le dossier de consultation : le devis, le plan signé, la maquette de la page "
                    "d accueil, le cahier des charges et le budget prévisionnel.\n\nBien à vous,\nDriss Lemoine")
for variable, nom, genre, sous_genre in (
    ("PDF", "devis-refonte-vertuo.pdf", "application", "pdf"),
    ("SCAN", "plan-signe-scanne.pdf", "application", "pdf"),
    ("PNG", "maquette-accueil.png", "image", "png"),
    ("DOCX", "cahier-des-charges.docx", "application", "vnd.openxmlformats-officedocument.wordprocessingml.document"),
    ("XLSX", "budget-previsionnel.xlsx", "application", "vnd.openxmlformats-officedocument.spreadsheetml.sheet"),
):
    message.add_attachment(base64.b64decode(os.environ[variable]), maintype=genre, subtype=sous_genre, filename=nom)
session = smtplib.SMTP("stalwart", 587, timeout=60)
session.ehlo()
session.login("bizdev@p2enjoy.test", os.environ["MDP"])
session.send_message(message)
session.quit()
print("envoye")
' 2>&1) || die "l'envoi du courrier aux pièces jointes a échoué : « $envoi_pieces »"
	[ "${envoi_pieces##*$'\n'}" = "envoye" ] || die "l'envoi du courrier aux pièces jointes n'a rien confirmé : « $envoi_pieces »"
	for _tentative in 1 2 3 4 5 6 7 8 9 10; do
		relever_boite >/dev/null
		[ "$(message_pieces | jq -r 'length')" = 1 ] && break
		sleep 3
	done
fi
[ "$(message_pieces | jq -r '.[0].card_id // empty')" = "$CARD_ENVOI_SEED" ] \
	|| die "le courrier « $OBJET_PIECES » n'est pas classé dans l'affaire ${CARD_ENVOI_SEED: -4} : $(message_pieces)"

# L'extraction, déclenchée tant qu'il reste une pièce à extraire (la boucle du service peut en avoir pris une avant).
for _tentative in 1 2 3 4 5 6 7 8 9 10; do
	restantes=$(curl -s "$API/rest/v1/mail_attachments?select=id&message_id=eq.$(message_pieces | jq -r '.[0].id')&text_status=eq.pending" \
		-H "apikey: $SERVICE_ROLE_KEY" -H "Authorization: Bearer $SERVICE_ROLE_KEY" | jq -r 'length')
	[ "$restantes" = 0 ] && break
	docker compose exec -T -e JETON="$MAIL_SYNC_TOKEN" mail-sync python -c '
import os, urllib.request
r = urllib.request.Request("http://localhost:8080/internal/v1/attachments/extract?limit=20", data=b"", method="POST")
r.add_header("Authorization", "Bearer " + os.environ["JETON"])
urllib.request.urlopen(r, timeout=180).read()
' >/dev/null 2>&1 || true
	sleep 2
done
etat_pieces=$(curl -s "$API/rest/v1/mail_attachments?select=filename,av_status,text_status&message_id=eq.$(message_pieces | jq -r '.[0].id')&order=filename" \
	-H "apikey: $SERVICE_ROLE_KEY" -H "Authorization: Bearer $SERVICE_ROLE_KEY" \
	| jq -r 'map(.filename + ":" + .av_status + ":" + (.text_status // "-")) | join(" ")')
attendu_pieces='budget-previsionnel.xlsx:clean:extracted cahier-des-charges.docx:clean:extracted devis-refonte-vertuo.pdf:clean:extracted maquette-accueil.png:clean:- plan-signe-scanne.pdf:clean:empty'
[ "$etat_pieces" = "$attendu_pieces" ] \
	|| die "les pièces du courrier « $OBJET_PIECES » ne sont pas dans l'état attendu : « $etat_pieces » (attendu « $attendu_pieces »). L'antivirus local et la boucle d'extraction de mail-sync sont-ils démarrés ?"
info "Pièces jointes : « $OBJET_PIECES » reçu sur ${CARD_ENVOI_SEED: -4}, cinq pièces saines, quatre textes extraits ou constatés"

# --- Une pièce par statut : l'infectée et la trop volumineuse — CRM-143 T6, docs/SPEC-seed.md §40 ----------------------
# @spec CRM-143 (docs/BACKLOG.md) — tranche T6 : les statuts `infected` et `skipped` (`too_large`) se démontrent sur un
#       courrier RÉELLEMENT reçu, par le chemin du §35 — l'infectée jugée par l'antivirus local, la trop volumineuse écartée
#       par la borne d'ingestion (docs/SPEC-pieces-jointes.md §17.8 ; docs/SPEC-seed.md §40 ; CLAUDE.md §8)
#
# L'échantillon EICAR est le fichier de test standard, inoffensif. La pièce lourde est faite d'octets nuls, engendrés dans le
# conteneur à la borne `MAIL_MAX_ATTACHMENT_MB` de son environnement plus un kilo-octet : aucun fichier n'est versionné.
# Aucune pièce `skipped` faute d'antivirus n'est seedée : la reprise la rendrait saine dans le quart d'heure (§40.2).
MSGID_STATUTS='seed-pieces-statuts@p2enjoy.test'
OBJET_STATUTS='Pièces à vérifier — monitoring Vertuo'
EICAR_SEED='X5O!P%@AP[4\PZX54(P^)7CC)7}$EICAR-STANDARD-ANTIVIRUS-TEST-FILE!$H+H*'

message_statuts() {
	curl -s "$API/rest/v1/mail_messages?select=id,card_id&rfc822_message_id=eq.%3C$MSGID_STATUTS%3E" \
		-H "apikey: $SERVICE_ROLE_KEY" -H "Authorization: Bearer $SERVICE_ROLE_KEY"
}

if [ "$(message_statuts | jq -r 'length')" = 0 ]; then
	adresse_statuts=$(curl -s "$API/rest/v1/cards?select=email_local_part&id=eq.$CARD_ENVOI_SEED" \
		-H "apikey: $SERVICE_ROLE_KEY" -H "Authorization: Bearer $SERVICE_ROLE_KEY" | jq -r '.[0].email_local_part // empty')
	[ -n "$adresse_statuts" ] || die "l'affaire ${CARD_ENVOI_SEED: -4} n'a pas d'adresse : le courrier aux pièces à vérifier ne peut pas lui être adressé."
	envoi_statuts=$(docker compose exec -T \
		-e DEST="$adresse_statuts@$INBOUND_DOMAIN" -e MDP="$MAILBOX_PASSWORD" -e MSGID="$MSGID_STATUTS" \
		-e OBJET="$OBJET_STATUTS" -e EICAR="$EICAR_SEED" \
		mail-sync python -c '
import os, smtplib
from email.message import EmailMessage

borne = int(os.environ.get("MAIL_MAX_ATTACHMENT_MB", "25")) * 1024 * 1024
message = EmailMessage()
message["From"] = "bizdev@p2enjoy.test"
message["To"] = os.environ["DEST"]
message["Subject"] = os.environ["OBJET"]
message["Message-ID"] = "<" + os.environ["MSGID"] + ">"
message.set_content("Bonjour,\n\nDeux fichiers reçus d un partenaire, à vérifier avant de les ouvrir : un fichier de test "
                    "et l enregistrement de la réunion.\n\nBien à vous,\nDriss Lemoine")
message.add_attachment(os.environ["EICAR"].encode(), maintype="text", subtype="plain", filename="eicar-test.txt")
message.add_attachment(bytes(borne + 1024), maintype="video", subtype="quicktime", filename="enregistrement-reunion.mov")
session = smtplib.SMTP("stalwart", 587, timeout=120)
session.ehlo()
session.login("bizdev@p2enjoy.test", os.environ["MDP"])
session.send_message(message)
session.quit()
print("envoye")
' 2>&1) || die "l'envoi du courrier aux pièces à vérifier a échoué : « $envoi_statuts »"
	[ "${envoi_statuts##*$'\n'}" = "envoye" ] || die "l'envoi du courrier aux pièces à vérifier n'a rien confirmé : « $envoi_statuts »"
	for _tentative in 1 2 3 4 5 6 7 8 9 10; do
		relever_boite >/dev/null
		[ "$(message_statuts | jq -r 'length')" = 1 ] && break
		sleep 3
	done
fi
[ "$(message_statuts | jq -r '.[0].card_id // empty')" = "$CARD_ENVOI_SEED" ] \
	|| die "le courrier « $OBJET_STATUTS » n'est pas classé dans l'affaire ${CARD_ENVOI_SEED: -4} : $(message_statuts)"
etat_statuts=$(curl -s "$API/rest/v1/mail_attachments?select=filename,av_status,av_skip_reason&message_id=eq.$(message_statuts | jq -r '.[0].id')&order=filename" \
	-H "apikey: $SERVICE_ROLE_KEY" -H "Authorization: Bearer $SERVICE_ROLE_KEY" \
	| jq -r 'map(.filename + ":" + .av_status + ":" + (.av_skip_reason // "-")) | join(" ")')
attendu_statuts='eicar-test.txt:infected:- enregistrement-reunion.mov:skipped:too_large'
[ "$etat_statuts" = "$attendu_statuts" ] \
	|| die "les pièces du courrier « $OBJET_STATUTS » ne sont pas dans l'état attendu : « $etat_statuts » (attendu « $attendu_statuts »). L'antivirus local est-il démarré ?"
info "Pièces jointes : « $OBJET_STATUTS » reçu sur ${CARD_ENVOI_SEED: -4}, une pièce infectée, une trop volumineuse"

# --- Un courrier HTML : un lien, une image distante, une image intégrée, trois pièges — CRM-140 T4, docs/SPEC-seed.md §44 --
# @spec CRM-140 (docs/BACKLOG.md) — tranche T4 : le corps HTML se démontre sur un courrier RÉELLEMENT soumis puis relevé —
#       un lien `https://`, une image distante sur un hôte réservé aux tests, une image intégrée `cid:` analysée par
#       l'antivirus, et un lien `javascript:`, un `onclick` et un `<script>` que le nettoyage retire
#       (docs/SPEC-mail-subsystem.md §30.9 ; docs/SPEC-seed.md §44 ; CLAUDE.md §8)
#
# L'EXPÉDITEUR EST LÉO MARCHAND, LE CORRESPONDANT LOCAL DU §2.19 : un principal n'expédie que depuis ses propres adresses
# (§18.7). Le destinataire est la boîte système : le courrier reste NON CLASSÉ, lisible par l'administratrice, et ne touche
# le fil d'aucune affaire. L'hôte `images.partenaire-demo.test` ne se résout pas (RFC 2606) : même après « Afficher les
# images », l'image distante reste absente sur la pile de développement ; l'E2E le remplace par l'interception réseau.
MSGID_HTML='seed-corps-html@p2enjoy.test'
OBJET_HTML='Invitation — journée partenaires Sogexia'
CID_LOGO_HTML='logo-sogexia@sogexia.example'

message_html() {
	curl -s "$API/rest/v1/mail_messages?select=id,card_id,body_html&rfc822_message_id=eq.%3C$MSGID_HTML%3E" \
		-H "apikey: $SERVICE_ROLE_KEY" -H "Authorization: Bearer $SERVICE_ROLE_KEY"
}

if [ "$(message_html | jq -r 'length')" = 0 ]; then
	envoi_html=$(docker compose exec -T \
		-e DEST="systeme@$INBOUND_DOMAIN" -e MDP="$MAILBOX_PASSWORD" -e MSGID="$MSGID_HTML" -e OBJET="$OBJET_HTML" \
		-e EXPEDITEUR="$CORRESPONDANT" -e CID="$CID_LOGO_HTML" \
		-e LOGO="$(base64 -w0 "$DOSSIER_PIECES/logo-sogexia.png")" \
		mail-sync python -c '
import base64, os, smtplib
from email.message import EmailMessage
from email.utils import formataddr

message = EmailMessage()
message["From"] = formataddr(("Léo Marchand", os.environ["EXPEDITEUR"]))
message["To"] = os.environ["DEST"]
message["Subject"] = os.environ["OBJET"]
message["Message-ID"] = "<" + os.environ["MSGID"] + ">"
message.set_content(
    "Bonjour,\n\nNous serions ravis de vous accueillir à notre journée partenaires, le jeudi 26 novembre. Le programme "
    "et l’inscription sont en ligne : https://sogexia.example/journee-partenaires\n\nBien cordialement,\nLéo Marchand")
message.add_alternative(
    "<html><head><style>.titre{color:navy;font-size:20px}</style></head><body>"
    "<h1 class=\"titre\">Journée partenaires Sogexia — jeudi 26 novembre</h1>"
    "<p>Bonjour,</p>"
    "<p>Nous serions ravis de vous accueillir à notre journée partenaires. Le programme et l’inscription sont en ligne : "
    "<a href=\"https://sogexia.example/journee-partenaires\">programme et inscription</a>.</p>"
    "<p><img src=\"https://images.partenaire-demo.test/journee-partenaires.png\" alt=\"Affiche de la journée partenaires\" "
    "width=\"480\"></p>"
    "<p onclick=\"alert(1)\">Pour confirmer votre venue, <a href=\"javascript:alert(1)\">répondez ici</a> ou écrivez-nous.</p>"
    "<script>document.title = \"piège\"</script>"
    "<p>Bien cordialement,<br>Léo Marchand<br><img src=\"cid:" + os.environ["CID"] + "\" alt=\"Sogexia\"></p>"
    "</body></html>",
    subtype="html")
message.get_payload()[1].add_related(
    base64.b64decode(os.environ["LOGO"]), maintype="image", subtype="png", cid="<" + os.environ["CID"] + ">",
    filename="logo-sogexia.png")
session = smtplib.SMTP("stalwart", 587, timeout=60)
session.ehlo()
session.login(os.environ["EXPEDITEUR"], os.environ["MDP"])
session.send_message(message)
session.quit()
print("envoye")
' 2>&1) || die "l'envoi du courrier HTML a échoué : « $envoi_html »"
	[ "${envoi_html##*$'\n'}" = "envoye" ] || die "l'envoi du courrier HTML n'a rien confirmé : « $envoi_html »"
	for _tentative in 1 2 3 4 5 6 7 8 9 10; do
		relever_boite >/dev/null
		[ "$(message_html | jq -r 'length')" = 1 ] && break
		sleep 3
	done
fi
# LES GARDES : non classé ; le HTML relevé tel qu'envoyé, pièges compris (c'est l'ÉCRAN qui nettoie, jamais la base) ; la
# pièce intégrée saine, avec son `Content-ID` sans chevrons.
[ "$(message_html | jq -r 'length')" = 1 ] || die "le courrier « $OBJET_HTML » n'est pas arrivé en base : la boîte système a-t-elle été relevée ?"
[ "$(message_html | jq -r '.[0].card_id // "aucune"')" = "aucune" ] \
	|| die "le courrier « $OBJET_HTML » devait rester non classé : $(message_html | jq -c '.[0].card_id')"
corps_html=$(message_html | jq -r '.[0].body_html // empty')
for fragment in 'https://sogexia.example/journee-partenaires' 'https://images.partenaire-demo.test/journee-partenaires.png' \
	"cid:$CID_LOGO_HTML" 'javascript:alert(1)' '<script>'; do
	case "$corps_html" in *"$fragment"*) ;; *) die "le HTML du courrier « $OBJET_HTML » ne porte pas « $fragment » (docs/SPEC-seed.md §44)." ;; esac
done
etat_html=$(curl -s "$API/rest/v1/mail_attachments?select=filename,content_id,av_status&message_id=eq.$(message_html | jq -r '.[0].id')" \
	-H "apikey: $SERVICE_ROLE_KEY" -H "Authorization: Bearer $SERVICE_ROLE_KEY" \
	| jq -r 'map(.filename + ":" + (.content_id // "-") + ":" + .av_status) | join(" ")')
[ "$etat_html" = "logo-sogexia.png:$CID_LOGO_HTML:clean" ] \
	|| die "l'image intégrée du courrier « $OBJET_HTML » n'est pas dans l'état attendu : « $etat_html » (attendu « logo-sogexia.png:$CID_LOGO_HTML:clean »). La migration de content_id est-elle appliquée, mail-sync reconstruit, l'antivirus démarré ?"
info "Courrier HTML : « $OBJET_HTML », non classé, un lien, une image distante, une image intégrée saine — CRM-140, docs/SPEC-seed.md §44"

# --- Un message trop volumineux : ses seuls en-têtes sont gardés — INC-393 T2, docs/SPEC-seed.md §60 -------------------------
# @spec INC-393 (docs/BACKLOG.md « Correctifs — INC-393 et INC-394 ») — tranche T2 : un message annoncé au-dessus de la borne d'import se démontre sur un courrier RÉELLEMENT soumis par SMTP, puis relevé par le vrai service,
#       qui n'en lit que les en-têtes (docs/SPEC-mail-subsystem.md §38.7, §38.10 ; docs/SPEC-seed.md §60 ; CLAUDE.md §8)
#
# Le corps est un texte de la borne `MAIL_MAX_MESSAGE_MB` (40 Mio par défaut) PLUS UN mébioctet, fabriqué à l'exécution dans un conteneur à usage unique — `compose run`, son propre plafond de mémoire : le fabriquer dans
# le service même (`compose exec`) lui disputerait les 512 Mio qu'il garde pour ses relèves. Aucun fichier n'est versionné. Le message reste NON CLASSÉ : lisible par l'administratrice, il ne touche le fil d'aucune affaire.
MSGID_GROS='seed-message-trop-volumineux@p2enjoy.test'
BORNE_MESSAGE_MIO=$(env_get "$ENV_FILE" MAIL_MAX_MESSAGE_MB); BORNE_MESSAGE_MIO=${BORNE_MESSAGE_MIO:-40}
OBJET_GROS='Export complet de la boîte — archive trop volumineuse'

message_gros() {
	curl -s "$API/rest/v1/mail_messages?select=id,card_id,subject,body_text,body_html,body_skip_reason,raw_size_bytes,mail_attachments(id)&rfc822_message_id=eq.%3C$MSGID_GROS%3E" \
		-H "apikey: $SERVICE_ROLE_KEY" -H "Authorization: Bearer $SERVICE_ROLE_KEY"
}

if [ "$(message_gros | jq -r 'length')" = 0 ]; then
	envoi_gros=$(docker compose run --rm -T --no-deps \
		-e DEST="systeme@$INBOUND_DOMAIN" -e MDP="$MAILBOX_PASSWORD" -e MSGID="$MSGID_GROS" -e OBJET="$OBJET_GROS" -e EXPEDITEUR="$CORRESPONDANT" \
		mail-sync python -c '
import os, smtplib
from email.message import EmailMessage
from email.utils import formataddr

borne = int(os.environ.get("MAIL_MAX_MESSAGE_MB", "40")) * 1024 * 1024
ligne = "Export de la boite de reception : une ligne de soixante-seize caracteres sans accent.\n"[:75] + "\n"
message = EmailMessage()
message["From"] = formataddr(("Léo Marchand", os.environ["EXPEDITEUR"]))
message["To"] = os.environ["DEST"]
message["Subject"] = os.environ["OBJET"]
message["Message-ID"] = "<" + os.environ["MSGID"] + ">"
message.set_content("Bonjour,\n\nVoici l archive complete de la boite, comme convenu.\n\n" + ligne * ((borne + 1024 * 1024) // len(ligne)))
session = smtplib.SMTP("stalwart", 587, timeout=300)
session.ehlo()
session.login(os.environ["EXPEDITEUR"], os.environ["MDP"])
session.send_message(message)
session.quit()
print("envoye")
' 2>&1) || die "l'envoi du courrier trop volumineux a échoué : « $envoi_gros ». Le serveur de développement refuse-t-il un message de cette taille (docs/SPEC-mail-subsystem.md §38.10) ?"
	[ "${envoi_gros##*$'\n'}" = "envoye" ] || die "l'envoi du courrier trop volumineux n'a rien confirmé : « $envoi_gros »"
	for _tentative in 1 2 3 4 5 6 7 8 9 10 11 12 13 14 15 16 17 18 19 20; do
		relever_boite >/dev/null
		[ "$(message_gros | jq -r 'length')" = 1 ] && break
		sleep 3
	done
fi
# LES GARDES : non classé ; la raison et la taille annoncée écrites ; ni corps ni pièce ; les en-têtes (l'objet) présents.
[ "$(message_gros | jq -r 'length')" = 1 ] || die "le courrier « $OBJET_GROS » n'est pas arrivé en base : la boîte système a-t-elle été relevée par le service reconstruit (INC-393 T1) ?"
[ "$(message_gros | jq -r '.[0].card_id // "aucune"')" = "aucune" ] || die "le courrier « $OBJET_GROS » devait rester non classé : $(message_gros | jq -c '.[0].card_id')"
[ "$(message_gros | jq -r '.[0].body_skip_reason // "aucune"')" = "too_large" ] \
	|| die "le courrier « $OBJET_GROS » n'est pas enregistré « trop volumineux » : $(message_gros | jq -c '.[0] | {body_skip_reason, raw_size_bytes}'). La migration 0215 est-elle appliquée, mail-sync reconstruit ?"
[ "$(message_gros | jq -r '.[0].raw_size_bytes')" -gt $(( BORNE_MESSAGE_MIO * 1024 * 1024 )) ] \
	|| die "la taille annoncée du courrier « $OBJET_GROS » ne dépasse pas la borne : $(message_gros | jq -c '.[0].raw_size_bytes')"
[ "$(message_gros | jq -r '[.[0].body_text, .[0].body_html] | map(. // "") | join("")')" = "" ] || die "le courrier « $OBJET_GROS » porte un corps : il devait n'en avoir aucun."
[ "$(message_gros | jq -r '.[0].mail_attachments | length')" = 0 ] || die "le courrier « $OBJET_GROS » porte des pièces : il devait n'en avoir aucune."
info "Courrier trop volumineux : « $OBJET_GROS », non classé, ses seuls en-têtes gardés, la taille annoncée écrite — INC-393, docs/SPEC-seed.md §60"

total_evenements=$(curl -s "$API/rest/v1/card_events?select=id" \
	-H "apikey: $SERVICE_ROLE_KEY" -H "Authorization: Bearer $SERVICE_ROLE_KEY" | jq -r 'length')
info "Événements : $total_evenements, tous écrits par les triggers — le seed ne peut PAS en forger un"

# --- 8 decies. La corbeille, posée par un GESTE RÉEL — docs/SPEC-seed.md §10, CRM-077 ----------
# @spec CRM-077 (docs/BACKLOG.md), docs/SPEC-corbeille.md §3.1 (les trois états), §3.3 (la mise en
#       corbeille d'un parent ne descend pas), §3.4 (la restauration refuse plutôt que de deviner),
#       §5 (ligne « Seed ») ; docs/SPEC-seed.md §10 ; docs/JOURNAL.md décision 403
#
# CE QUE CETTE SECTION COMBLE. Les migrations 37 et 38 ont livré la corbeille et sa garde de
# restauration, et AUCUNE donnée du seed ne les exerçait : la corbeille ne contenait qu'une card, si
# bien que le refus `parent_en_corbeille` n'avait aucun cas de démonstration et que l'écran du §4
# n'aurait rien eu à afficher.
#
# POURQUOI UN GESTE, ET NON UNE DÉCLARATION DANS LA CHARGE DE CRÉATION. `app.corbeille_avant_ecriture()`
# écrit `deleted_by` depuis `auth.uid()`. LA CLÉ DE SERVICE NE PORTE AUCUNE REVENDICATION `sub` :
# un objet créé avec `deleted_at` déjà renseigné par elle naît en corbeille avec un `deleted_by`
# **NUL**, et le trigger FIGE ensuite cette valeur tant que la ligne reste en corbeille — l'objet ne
# retrouvera donc jamais son auteur. C'est vérifiable sur la donnée existante : la card
# `Saisie erronée`, née en corbeille en section 8 ter, porte `deleted_by` nul.
#
# Les trois objets naissent donc ACTIFS dans les sections 3 et 4, et sont mis en corbeille ici avec
# LE JETON RÉEL DE L'ADMINISTRATRICE. C'est le patron exact de la décision 376 pour le commentaire
# retiré par la modération (INC-072) : le seed ne fabrique pas la trace d'un geste, il FAIT le geste
# et laisse le produit la produire (`CLAUDE.md` §8).
#
# ET C'EST AUSSI LA SEULE FORME QUI CONVERGE. Les charges des sections 3 et 4 n'envoient pas
# `deleted_at`, et `Prefer: resolution=merge-duplicates` ne met à jour que les colonnes présentes :
# un rejeu laisse donc l'état de corbeille intact. Une charge qui enverrait `deleted_at: null`
# demanderait au contraire la RESTAURATION de l'objet à chaque passage — et pour `annexes-2023`,
# dont le parent est en corbeille, cette restauration est REFUSÉE par la garde de la migration 38 :
# le seed échouerait à son second passage.
#
# CETTE SECTION VIENT EN DERNIER parce qu'elle applique un geste à des objets que les sections
# précédentes ont créés, et qu'aucune section ne doit les rouvrir après elle. Elle exige `api_admin`,
# définie en section 7.
#
# L'ORDRE EST ENFANT D'ABORD, PARENT ENSUITE. Il n'est imposé par aucune garde — seule la
# restauration en pose une —, mais il est le MIROIR de l'ordre qu'un script de reprise devra suivre,
# consigné au contrat de déploiement : remonter l'arborescence des parents avant les enfants.

echo
say "8 decies. La corbeille"

# LA DATE ENVOYÉE N'EST PLUS CELLE QUI EST GARDÉE (docs/SPEC-corbeille.md §8.1, CRM-077 dixième tranche) : le
# déclencheur pose `now()` à la mise en corbeille, la rétention en dépendant. Les objets prennent donc la date du
# seed, et rien n'y a trente jours — la purge se prouve par pgTAP, jamais par le seed (§8.6). La valeur reste
# envoyée parce que seule sa nullité compte.
CORBEILLE_LE='2026-07-20T14:30:00Z'
ADMINISTRATRICE='5eed0000-0000-4000-8000-000000000011'

# table | id | libellé
OBJETS_CORBEILLE=(
	"channels|5eed0000-0000-4000-8000-000000000038|le channel « Annexes 2023 »"
	"tracks|5eed0000-0000-4000-8000-000000000025|le track « Legacy 2023 »"
)

for ligne in "${OBJETS_CORBEILLE[@]}"; do
	IFS='|' read -r table id libelle <<< "$ligne"

	# CONVERGENCE PAR ÉTAT, comme les allers-retours de la section 8 sexies : l'état réel est relu
	# AVANT d'écrire. Sans cette relecture, chaque rejeu récrirait `deleted_at` — sans dommage pour
	# l'audit, que le trigger fige, mais en déplaçant `updated_at` sans qu'aucune décision n'ait
	# été prise.
	etat=$(curl -s "$API/rest/v1/$table?id=eq.$id&select=deleted_at,deleted_by" \
		-H "apikey: $SERVICE_ROLE_KEY" -H "Authorization: Bearer $SERVICE_ROLE_KEY")
	deja=$(printf '%s' "$etat" | jq -r '.[0].deleted_at // "null"')

	if [ "$deja" = 'null' ]; then
		code=$(api_admin PATCH "/rest/v1/$table?id=eq.$id" \
			-H 'Prefer: return=representation' \
			-d "$(jq -nc --arg d "$CORBEILLE_LE" '{deleted_at: $d}')")
		attendu "$code" "mise en corbeille de $libelle" 200
		auteur=$(jq -r '.[0].deleted_by // "null"' "$CORPS")
		info "$libelle mis en corbeille par Camille Aubert"
	else
		auteur=$(printf '%s' "$etat" | jq -r '.[0].deleted_by // "null"')
		info "$libelle déjà en corbeille : rien à faire (convergence par état)"
	fi

	# L'AUDIT EST VÉRIFIÉ, ET NON SUPPOSÉ. Sans ce contrôle, une régression du trigger rendrait un
	# seed vert et un audit muet : l'écran de corbeille afficherait « retiré par — », et le seed
	# n'aurait rien démontré de ce qu'il est censé démontrer.
	[ "$auteur" = "$ADMINISTRATRICE" ] || die "$libelle est en corbeille, mais deleted_by vaut
        « $auteur » au lieu de l'administratrice. Le seed ne démontre alors AUCUN audit de
        suppression (docs/SPEC-seed.md §10.2). La cause la plus probable est une mise en corbeille
        effectuée avec la CLÉ DE SERVICE, qui ne porte aucune revendication « sub »."
done

# L'ENFANT DU §3.3 N'EST PAS HORODATÉ, et c'est une propriété qu'il faut ÉPROUVER plutôt que
# croire : c'est elle qui garde la restauration non ambiguë. Si une tranche future descendait
# l'horodatage sur les enfants, cette assertion serait la première à le dire.
enfant_vivant=$(curl -s "$API/rest/v1/channels?id=eq.5eed0000-0000-4000-8000-000000000037&select=deleted_at" \
	-H "apikey: $SERVICE_ROLE_KEY" -H "Authorization: Bearer $SERVICE_ROLE_KEY" \
	| jq -r '.[0].deleted_at // "null"')
[ "$enfant_vivant" = 'null' ] || die "le channel « Dossiers 2023 » porte deleted_at = « $enfant_vivant »
        alors qu'il doit rester VIVANT sous un parent en corbeille (docs/SPEC-corbeille.md §3.3).
        La mise en corbeille d'un parent ne descend PAS sur ses enfants : descendre l'horodatage
        rendrait la restauration ambiguë."

info "Dossiers 2023 reste ACTIF sous un parent en corbeille : aucun deleted_at, injoignable"
info "          du seul fait que son track ne se résout plus — docs/SPEC-corbeille.md §3.3"
info "Corbeille : 1 track, 1 channel, 1 card — et 1 enfant vivant sous parent en corbeille (§10)"

# LA CORBEILLE PERSONNELLE EST VÉRIFIÉE AVEC LES JETONS RÉELS (docs/SPEC-corbeille.md §8.4, §8.6 ; CRM-077 dixième
# tranche). Une ligne en corbeille n'est lisible que par un administrateur de l'espace ou par l'auteur du retrait :
# Camille lit les trois objets, Farida — qui n'en a retiré aucun — n'en lit aucun. La clé de service traversant la
# RLS, elle ne prouverait rien ici.
JETON_ADMIN_CORBEILLE=$(sso_jeton_interne "$API" "$ANON_KEY" 'admin@p2enjoy.test' || true)
JETON_VIEWER_CORBEILLE=$(sso_jeton_interne "$API" "$ANON_KEY" 'viewer@p2enjoy.test' || true)
[ -n "$JETON_ADMIN_CORBEILLE" ] && [ -n "$JETON_VIEWER_CORBEILLE" ] || die "connexion d'un compte seedé impossible :
        la corbeille personnelle ne peut pas être vérifiée avec un jeton réel (docs/SPEC-corbeille.md §8.6)."
compter_corbeille() { # $1 = jeton ; rend le nombre de tracks, channels et affaires en corbeille lisibles
	local jeton=$1 total=0 table n
	for table in tracks channels cards; do
		n=$(curl -s "$API/rest/v1/$table?deleted_at=not.is.null&select=id" \
			-H "apikey: $ANON_KEY" -H "Authorization: Bearer $jeton" | jq -r 'length')
		total=$((total + ${n:-0}))
	done
	echo "$total"
}
vus_admin=$(compter_corbeille "$JETON_ADMIN_CORBEILLE")
vus_viewer=$(compter_corbeille "$JETON_VIEWER_CORBEILLE")
[ "$vus_admin" -eq 3 ] || die "l'administratrice doit lire les TROIS objets en corbeille du seed, mais elle en lit
        « $vus_admin » (docs/SPEC-corbeille.md §8.4)."
[ "$vus_viewer" -eq 0 ] || die "la lectrice ne doit lire AUCUN objet en corbeille — elle n'en a retiré aucun —, mais
        elle en lit « $vus_viewer ». La politique de lecture de la corbeille personnelle ne s'applique pas
        (docs/SPEC-corbeille.md §8.4)."
info "Corbeille personnelle : Camille lit 3 objets en corbeille, Farida aucun (§8.4)"

# --- 8 nonies. Une version publiée du workflow par défaut ---------------------------------------
# @spec CRM-078 (docs/BACKLOG.md) — versionnement des workflows, première tranche
# @spec docs/SPEC-workflow-engine.md §7 ter.8 (ce que le seed livre)
#
# Sans elle, `workflow_versions` resterait vide et aucune preuve de lecture n'aurait de ligne à
# montrer : « l'API rend [] » serait vrai que la politique refuse ou qu'elle autorise tout, donc
# sans valeur probante (décision 50).
#
# Publiée par la VÉRITABLE RPC et avec le jeton réel de l'administratrice, jamais par une insertion
# directe — que les privilèges refusent de toute façon (`CLAUDE.md` §8). `published_by` porte donc
# une personne réelle, ce qu'une écriture à la clé de service ne produirait pas.
#
# CONVERGENCE, et non simple idempotence : un second passage ne publie PAS de seconde version, la
# composition étant inchangée. Ce n'est pas une garde propre au seed — c'est la cinquième
# vérification de la RPC (§7 ter.5) qui l'assure, et le seed se contente de l'observer. Le refus
# « composition inchangee » est donc un SUCCÈS attendu au rejeu, et toute autre erreur est fatale.
#
# Cette section vient APRÈS les étapes, les transitions, les champs, les règles et les exigences :
# la photographie doit porter la composition complète, pas un état intermédiaire.
say "Version publiée du workflow par défaut"

reponse_version=$(curl -s -X POST "$API/rest/v1/rpc/publish_workflow_version" \
	-H "apikey: $(env_get "$ENV_FILE" ANON_KEY)" \
	-H "Authorization: Bearer $JETON_ADMIN" \
	-H 'Content-Type: application/json' \
	-d "$(jq -nc --arg wf "$WF_ID" \
	      '{target_workflow_id: $wf, note: "Composition de référence livrée par le seed"}')")

if [ "$(printf '%s' "$reponse_version" | jq -r '.version_number // empty')" != '' ]; then
	info "Version $(printf '%s' "$reponse_version" | jq -r '.version_number') publiée par Camille Aubert"
elif [ "$(printf '%s' "$reponse_version" | jq -r '.message // empty')" = 'composition inchangee' ]; then
	info "Version déjà publiée et composition inchangée : rien à faire (seed convergent)"
else
	die "la publication d'une version du workflow par défaut a échoué : $reponse_version"
fi

# L'AUTEUR EST VÉRIFIÉ, ET NON SUPPOSÉ, pour la même raison que la corbeille au §10 : une version
# publiée avec la clé de service porterait `published_by = null` et ne démontrerait aucun audit.
auteur_version=$(curl -s "$API/rest/v1/workflow_versions?workflow_id=eq.$WF_ID&select=published_by&order=version_number.desc&limit=1" \
	-H "apikey: $SERVICE_ROLE_KEY" -H "Authorization: Bearer $SERVICE_ROLE_KEY" \
	| jq -r '.[0].published_by // "null"')
[ "$auteur_version" = "$ADMINISTRATRICE" ] || die "la dernière version du workflow par défaut porte
        published_by = « $auteur_version » au lieu de l'administratrice. Le seed ne démontre alors
        AUCUN auteur de publication (docs/SPEC-workflow-engine.md §7 ter.8). La cause la plus
        probable est une publication effectuée avec la CLÉ DE SERVICE, qui ne porte aucune
        revendication « sub »."

# --- 8 duodecies. Sommeil de démonstration — docs/SPEC-cards.md §16.11.6 ------------------------
# @spec CRM-081 (docs/BACKLOG.md) — mise en sommeil d'une affaire, tranche 2 a
#
# Deux affaires portent une échéance de sommeil, faute de quoi l'écran de la tranche 2 a ne serait
# démontrable ni dans un état, ni dans l'autre : une base où toutes les cards ont `snoozed_until`
# nulle ne montre jamais la pastille.
#
# LES ÉCHÉANCES SONT RELATIVES À L'INSTANT DU SEED, jamais des dates fixes (§16.11.6) : une date
# fixe cesserait d'être future au bout de quelques semaines, et la première affaire cesserait de
# démontrer quoi que ce soit.
#
# L'ÉCRITURE PASSE PAR LA CLÉ DE SERVICE, et c'est la démonstration même du §16.5 : la trace est
# posée par un trigger de TABLE, si bien que même une écriture de service laisse ses `snoozed` au
# fil de l'affaire. Un seed qui appellerait `snooze_card` avec un jeton d'administratrice
# prouverait la fonction ; celui-ci prouve que la trace ne dépend pas du chemin.
#
# CONVERGENCE PAR ÉTAT, comme la corbeille de la section 8 decies : l'état réel est relu AVANT
# d'écrire, et n'est réécrit que s'il ne correspond plus à ce que la ligne doit démontrer. Sans
# cette relecture, chaque rejeu poserait une échéance neuve, donc un `snoozed` de plus au fil —
# le seed cesserait d'être convergent, et les empreintes d'événements dériveraient à chaque
# application.
#
# id | état voulu | décalage en jours | libellé
SOMMEILS=(
	"5eed0000-0000-4000-8000-0000000000ca|endormie|10|« Cadrage data — Groupe Vallier », en sommeil"
	"5eed0000-0000-4000-8000-0000000000c1|echue|-2|« Refonte du site vitrine », sommeil échu"
)

echo
say "8 duodecies. Sommeil de démonstration"

for ligne in "${SOMMEILS[@]}"; do
	IFS='|' read -r id etat jours libelle <<< "$ligne"

	# `CRM-111` T2.4.3 : le sommeil est celui du rattachement (docs/SPEC-rattachements.md §5) ; la clé de service le lit
	# et le réarme sur `card_placements` (décision 746, migration 124).
	actuel=$(curl -s "$API/rest/v1/card_placements?card_id=eq.$id&select=snoozed_until" 		-H "apikey: $SERVICE_ROLE_KEY" -H "Authorization: Bearer $SERVICE_ROLE_KEY" 		| jq -r '.[0].snoozed_until // "null"')

	# Le prédicat est celui du §16.2, appliqué ici plutôt que déduit : « en sommeil » vaut
	# « non nulle ET future ». Une ligne déjà dans l'état voulu n'est pas réécrite.
	if [ "$actuel" = 'null' ]; then
		conforme='non'
	elif [ "$(date -u -d "$actuel" +%s 2>/dev/null || echo 0)" -gt "$(date -u +%s)" ]; then
		conforme=$([ "$etat" = 'endormie' ] && echo 'oui' || echo 'non')
	else
		conforme=$([ "$etat" = 'echue' ] && echo 'oui' || echo 'non')
	fi

	if [ "$conforme" = 'oui' ]; then
		info "$libelle : déjà dans l'état voulu, rien à faire (convergence par état)"
		continue
	fi

	echeance=$(date -u -d "$jours days" +%Y-%m-%dT%H:%M:%SZ)
	code=$(api PATCH "/rest/v1/card_placements?card_id=eq.$id" 		-H 'Prefer: return=representation' 		-d "$(jq -nc --arg d "$echeance" '{snoozed_until: $d}')")
	attendu "$code" "sommeil de $libelle" 200
	info "$libelle jusqu'au $echeance"
done

# LA TRACE EST VÉRIFIÉE, ET NON SUPPOSÉE, pour la même raison que l'audit de la corbeille : sans ce
# contrôle, une régression du trigger de la migration 44 rendrait un seed vert et un fil muet, et
# la timeline de la tranche 2 a n'aurait rien à nommer.
traces=$(curl -s "$API/rest/v1/card_events?type=eq.snoozed&select=id" 	-H "apikey: $SERVICE_ROLE_KEY" -H "Authorization: Bearer $SERVICE_ROLE_KEY" | jq -r 'length')
[ "${traces:-0}" -ge 2 ] || die "les deux affaires portent une échéance de sommeil, mais card_events
        ne compte que « ${traces:-0} » événement(s) « snoozed ». Le trigger de table de la migration
        44 est la seule source de cette trace (docs/SPEC-cards.md §16.5) : le seed ne démontre alors
        AUCUNE trace de sommeil."

info "Sommeil : 2 affaires — une endormie, une dont l'échéance est échue — docs/SPEC-cards.md §16.11.6"


# --- 8 duodecies bis. Les ÉCHÉANCES suivent le calendrier — docs/SPEC-seed.md §13 ------------
# @spec CRM-061 (docs/BACKLOG.md) — tranche 1 : la vue « Ma journée » doit être démontrable depuis
#       le seed quel que soit le jour où il s'applique (docs/SPEC-seed.md §13, §13.1 à §13.6 ;
#       docs/SPEC-cards.md §17.12 ; docs/DESIGN_SYSTEM.md §5.36)
# @spec docs/BACKLOG.md « Correctifs arbitrés », INC-248 ; docs/SPEC-seed.md §13.2 bis ;
#       docs/JOURNAL.md décisions 592 et 595 — le jour courant est le jour LOCAL du fuseau du seed
#
# MÊME DÉFAUT QUE LA SECTION 8 OCTIES BIS, SUR UNE AUTRE COLONNE. Le §9 pose les échéances en dates
# LITTÉRALES ; elles étaient justes le jour où le contrat a été écrit, et le calendrier les défait
# ensuite. MESURÉ le 2026-08-21 sur les 26 affaires actives portant une échéance : cinq « en
# retard » qu'aucun contrat n'avait voulues, ZÉRO dans le jour courant, une seule dans les sept
# jours à venir. La section centrale de « Ma journée » n'avait aucune donnée pour l'exercer.
#
# LE CONTRAT DU §9 N'EST PAS RÉÉCRIT. Une seule instruction translate toutes les échéances de
# l'ANCRE du contrat — 2026-08-21, la journée pour laquelle ses dates ont été choisies — vers le
# jour courant. Le jour de l'ancre le décalage vaut zéro ; un mois plus tard il vaut trente et un
# jours, et TOUTE LA DISTRIBUTION est préservée à la journée près : écarts, ordre, regroupements.
#
# ELLE EST CONVERGENTE, ET C'EST L'ORDRE QUI LE GARANTIT (§13.3) : les sections 8 ter, 8 ter bis et
# 8 ter ter réécrivent `next_action_at` depuis les littéraux à chaque passage. La translation part
# donc toujours du littéral, jamais d'une valeur déjà translatée — deux rejeux successifs laissent
# la même base. Elle vient APRÈS ces trois sections, et APRÈS le sommeil de la section 8 duodecies :
# le contrôle de la ligne e du §13.5 lit `snoozed_until`, qui n'est posée que là. Les deux sections
# sont par ailleurs indépendantes — le sommeil ne lit aucune échéance, et la translation n'écrit
# aucun sommeil.
#
# L'ÉCRITURE PASSE PAR LA CLÉ DE SERVICE, comme la section 8 octies bis : `next_action_at` est bien
# ouverte à `authenticated` (CRM-013), mais le seed n'a pas à se connecter pour poser un état de
# démonstration.
#
# LE JOUR EST CELUI DU LECTEUR, PAS CELUI DE LA BASE — INC-248, décisions 592 et 595,
# docs/SPEC-seed.md §13.2 bis. MESURÉ le 2026-09-24 à 00:43 CEST : la translation partait du jour UTC
# de la base (`2026-09-23`) quand l'écran rangeait selon le jour local du navigateur (`2026-09-24`), et
# « Aujourd'hui » restait vide deux heures par nuit. Elle part désormais du DÉBUT DU JOUR LOCAL dans
# le fuseau du seed, et rejoue depuis lui l'écart de chaque littéral au minuit UTC de l'ancre : les
# littéraux du §9 étant écrits en UTC, un simple nombre de jours laisserait « aujourd'hui 09:00 UTC »
# tomber la veille dans un fuseau à onze heures de retard.
echo
say "8 duodecies bis. Échéances"

# Le fuseau du seed : `TZ` si elle est posée, sinon celui de l'hôte — le seed tourne sur l'hôte, là
# où tourne le navigateur des preuves —, sinon UTC (`scripts/lib/fuseau.sh`). PostgreSQL le valide :
# un fuseau inconnu fait échouer le seed.
FUSEAU_SEED=$(fuseau_local)
fuseau_forme_sure "$FUSEAU_SEED" || die "échéances : le fuseau « $FUSEAU_SEED » n'a pas la forme d'un
        nom IANA (Europe/Paris, UTC…) ; posez TZ explicitement."
psql_seed -c "select now() at time zone '$FUSEAU_SEED';" >/dev/null 2>&1 \
	|| die "échéances : PostgreSQL ne reconnaît pas le fuseau « $FUSEAU_SEED » ; posez TZ explicitement."

# Les bornes du jour LOCAL, calculées en heure murale — `+ interval '1 day'` sur l'heure locale, et non
# sur l'instant : un jour de changement d'heure dure 23 ou 25 heures, et l'écran compte en jours locaux.
JOUR_LOCAL="date_trunc('day', now() at time zone '$FUSEAU_SEED')"
DEBUT_JOUR="($JOUR_LOCAL at time zone '$FUSEAU_SEED')"
DEBUT_LENDEMAIN="(($JOUR_LOCAL + interval '1 day') at time zone '$FUSEAU_SEED')"
HORIZON_JOURNEE="(($JOUR_LOCAL + interval '8 days') at time zone '$FUSEAU_SEED')"

ANCRE_ECHEANCES='2026-08-21 00:00:00+00'
# `CRM-111` T2.4.3 : la prochaine action est celle du RATTACHEMENT (docs/SPEC-rattachements.md §3.2).
psql_seed -c "update public.card_placements
              set next_action_at = $DEBUT_JOUR + (next_action_at - timestamptz '$ANCRE_ECHEANCES')
              where card_id::text like '5eed%' and next_action_at is not null;" >/dev/null

# LE CONTRAT DU §13.5 EST VÉRIFIÉ, ET NON SUPPOSÉ. Un jeu de démonstration qui ne démontre plus est
# un contrat rompu, pas un détail cosmétique (CLAUDE.md §8). Les prédicats sont EXACTEMENT ceux de
# l'écran (docs/SPEC-cards.md §17.4 et §17.5) : affaires actives, non endormies, échéance non nulle,
# horizon de sept jours, bornes prises sur le début du jour courant.
CAMILLE='5eed0000-0000-4000-8000-000000000011'
lire_sections() { # $1 = clause de responsable, vide pour tout l'espace de travail
	psql_seed -c "
		select count(*) filter (where c.next_action_at < $DEBUT_JOUR)
		    || '|' || count(*) filter (where c.next_action_at >= $DEBUT_JOUR
		                                 and c.next_action_at <  $DEBUT_LENDEMAIN)
		    || '|' || count(*) filter (where c.next_action_at >= $DEBUT_LENDEMAIN
		                                 and c.next_action_at <  $HORIZON_JOURNEE)
		from public.card_placements c
		join public.cards a on a.id = c.card_id
		where c.archived_at is null and a.deleted_at is null
		  and c.next_action_at is not null
		  and (c.snoozed_until is null or c.snoozed_until <= now())
		  and c.next_action_at < $HORIZON_JOURNEE
		  $1;"
}

IFS='|' read -r retard aujourdhui avenir <<< "$(lire_sections "and c.owner_id = '$CAMILLE'")"
[ "${retard:-0}"     -ge 1 ] || die "échéances : Camille Aubert n'a AUCUNE affaire en retard —
        le contrat du §13.5 ligne a n'est pas tenu, et la section « En retard » de « Ma journée »
        n'aurait rien à montrer."
[ "${aujourdhui:-0}" -ge 1 ] || die "échéances : Camille Aubert n'a AUCUNE affaire due aujourd'hui —
        le contrat du §13.5 ligne b n'est pas tenu, et la section qui donne son nom à l'écran
        n'aurait rien à montrer."
[ "${avenir:-0}"     -ge 1 ] || die "échéances : Camille Aubert n'a AUCUNE affaire dans les sept
        jours à venir — le contrat du §13.5 ligne c n'est pas tenu."

IFS='|' read -r r_tous a_tous v_tous <<< "$(lire_sections "")"
mien=$(( retard + aujourdhui + avenir ))
tous=$(( r_tous + a_tous + v_tous ))
[ "$tous" -gt "$mien" ] || die "échéances : la portée « tout l'espace de travail » rend $tous ligne(s)
        contre $mien pour Camille Aubert — le contrat du §13.5 ligne d exige STRICTEMENT plus, sans
        quoi la bascule de portée de docs/SPEC-cards.md §17.2 ne démontrerait rien."

# LIGNE e : une affaire endormie porte une échéance DANS l'horizon, et c'est ce qui prouve que le
# filtre d'exclusion du §17.4 mord — sans elle, son absence de l'écran ne dirait rien.
endormies=$(psql_seed -c "
	select count(*) from public.card_placements c
	join public.cards a on a.id = c.card_id
	where c.archived_at is null and a.deleted_at is null
	  and c.next_action_at is not null
	  and c.next_action_at < $HORIZON_JOURNEE
	  and c.snoozed_until is not null and c.snoozed_until > now();")
[ "${endormies:-0}" -ge 1 ] || die "échéances : AUCUNE affaire endormie ne porte d'échéance dans
        l'horizon de sept jours — le contrat du §13.5 ligne e n'est pas tenu, et l'exclusion des
        affaires en sommeil ne serait démontrée par rien."

info "Échéances : translatées de l'ancre 2026-08-21 vers le jour courant du fuseau $FUSEAU_SEED —
  la distribution du §9 est préservée, et « Ma journée » se démontre quel que soit le jour"
info "  Camille Aubert : $retard en retard, $aujourdhui aujourd'hui, $avenir à venir ;
  tout l'espace de travail : $tous lignes, dont $endormies endormie(s) écartée(s)"

# --- 8 duodecies ter. Surcharge de probabilité d'une AFFAIRE — CRM-066 tranche 2 c -------------
# @spec CRM-066 (docs/BACKLOG.md) — analytique de conversion, tranche 2 c : le seed
# @spec docs/SPEC-analytique.md §9 (ce que le seed doit porter), §3 (la résolution à trois niveaux)
#
# LE TROISIÈME ET DERNIER NIVEAU DE LA RÉSOLUTION. Le catalogue (section 5) donne 50 % à
# `negociation` ; l'étape du workflow par défaut (section 6) porte 65 % ; il manquait l'affaire.
# Sans elle, `public.entonnoir_conversion()` n'exercerait jamais le niveau le plus spécifique sur
# les données de développement, et `CLAUDE.md` §8 exige qu'une règle métier neuve soit démontrable
# sur le seed, non sur des valeurs qu'une preuve écrit puis retire.
#
# « Reprise du dossier Marchand » ET PAS UNE AUTRE : elle est la SEULE affaire active du channel
# `dossiers-2023` au nœud `negociation`, si bien que la ligne de l'entonnoir qui la porte est
# exactement son montant et sa probabilité — 22 000,00 × 30 % = 6 600,00 —, sans qu'aucune autre
# affaire ne s'y mêle. C'est le même isolement qui rend « Cadrage data » lisible pour les preuves
# des lignes *k*, *m* et *n* du contrat d'API.
#
# TRENTE POUR CENT, EN DESSOUS DES DEUX AUTRES NIVEAUX, et le sens compte : un dossier repris se
# renégocie depuis moins loin que la moyenne des négociations de l'équipe. L'encadrement
# 30 < 50 < 65 est ce qui rend la règle du §3 OPPOSABLE : une résolution écrite à l'envers rendrait
# 50, un `greatest` rendrait 65, et un `least` rendrait 50 sur les huit autres affaires du nœud.
# Seul « le plus spécifique gagne » rend 30 ici et 65 ailleurs.
#
# CONVERGENCE PAR REMISE À L'ÉTAT DÉCLARÉ, comme le catalogue de la section 5 : le seed est un
# contrat opposable, et il doit ramener la colonne à son état déclaré Y COMPRIS POUR EFFACER. La
# seconde écriture ne vise donc que les affaires qui portent une surcharge sans être déclarées ici
# — une valeur posée à la main par une preuve interrompue, par exemple —, et elle ne touche aucune
# ligne quand il n'y en a pas. `probability_override` n'est pas une colonne surveillée par le
# trigger de la migration 16 : réécrire la même valeur ne produit AUCUN événement de fil.
#
# L'ÉCRITURE PASSE PAR LE JETON RÉEL DE L'ADMINISTRATRICE, et non par la clé de service : la
# migration 14 accorde `update (probability_override)` à `authenticated`, et le seed exerce donc le
# privilège tel qu'un membre l'a. Une écriture de service ne dirait rien de ce droit.
#
# id | probabilité | libellé
SURCHARGES_PROBABILITE=(
	'5eed0000-0000-4000-8000-0000000000cf|30|« Reprise du dossier Marchand », négociation reprise'
)

echo
say "8 duodecies ter. Surcharge de probabilité d'une affaire"

declarees=''
for ligne in "${SURCHARGES_PROBABILITE[@]}"; do
	IFS='|' read -r id proba libelle <<< "$ligne"
	declarees="${declarees:+$declarees,}$id"

	# `CRM-111` T2.3.2 : la surcharge de probabilité appartient au RATTACHEMENT de l'affaire.
	code=$(api_admin PATCH "/rest/v1/card_placements?card_id=eq.$id" \
		-H 'Prefer: return=representation' \
		-d "$(jq -nc --argjson p "$proba" '{probability_override: $p}')")
	attendu "$code" "surcharge de probabilité de $libelle" 200

	pose=$(jq -r '.[0].probability_override // "null"' "$CORPS")
	[ "$(printf '%s' "$pose" | cut -d. -f1)" = "$proba" ] || die "la surcharge de probabilité de
        $libelle vaut « $pose » au lieu de « $proba ». Le niveau le plus spécifique de la résolution
        de docs/SPEC-analytique.md §3 n'est alors exercé par AUCUNE donnée du seed."
	info "$libelle : $proba % — l'affaire l'emporte sur son étape (65 %) et sur le catalogue (50 %)"
done

# LA REMISE À L'ÉTAT DÉCLARÉ, et le compte de ce qu'elle a effacé est DIT plutôt que supposé.
code=$(api_admin PATCH "/rest/v1/card_placements?probability_override=not.is.null&card_id=not.in.($declarees)" \
	-H 'Prefer: return=representation' \
	-d '{"probability_override": null}')
attendu "$code" 'remise à null des surcharges de probabilité non déclarées' 200
effacees=$(jq -r 'length' "$CORPS")
[ "${effacees:-0}" -eq 0 ] \
	&& info "Aucune autre affaire ne portait de surcharge : l'état déclaré était déjà celui de la base" \
	|| info "$effacees surcharge(s) non déclarée(s) effacée(s) — le seed ramène la colonne à son contrat"

# --- 8 terdecies. Tableau d'objectifs de démonstration — docs/SPEC-goals.md §5, CRM-082 ---------
# @spec CRM-082 (docs/BACKLOG.md) — objectifs : modèle, RLS et API
# @spec docs/SPEC-goals.md §2 (objets), §4.1 (le bloc invisible), §5.4 (états de l'écran)
# @spec docs/SCHEMA.md §9 bis.1 à §9 bis.3
#
# Un tableau, SIX blocs et QUATRE flèches, posés par la véritable API REST avec la clé de service,
# comme les tracks (décision 32) : le seed ne parle jamais SQL à la place du produit.
#
# CE QUE CE JEU DOIT DÉMONTRER, ET POURQUOI CHAQUE LIGNE EXISTE.
#
#   * UN BLOC LIÉ À UN CHANNEL FERMÉ À LA LECTRICE. « Gagner un grand compte » vise
#     « Grands comptes », que Farida ne lit pas — MESURÉ : elle lit six channels sur huit, ni
#     « Grands comptes » ni « Appels d'offres ». Sans ce bloc, la règle du §4.1 ne serait
#     démontrable sur AUCUN écran : les deux profils verraient le même dessin, et le canevas de
#     `CRM-083` n'aurait jamais l'occasion de rendre son bloc absent.
#
#   * UNE FLÈCHE PARTANT DE CE BLOC. Elle est lisible par tout le monde — la lecture d'un lien ne
#     dépend que du tableau (§9 bis.7) —, si bien que Farida voit une flèche dont l'origine
#     n'existe pas pour elle. C'est l'état « pointillés vers le vide » du §5.4, et il ne se
#     démontre qu'avec cette paire.
#
#   * LES TROIS DIRECTIONS, sur quatre flèches. Une seule direction manquante et le rendu des
#     pointes ne serait éprouvé qu'à moitié.
#
#   * DES REMPLISSAGES DISTINCTS, dont les DEUX BORNES : 0 et 100. Une jauge n'est fausse qu'aux
#     bords, et un jeu où tous les blocs seraient à 50 ne montrerait ni la jauge vide, ni la
#     jauge pleine.
#
# `resolution=merge-duplicates` sur la clé primaire : l'écriture est CONVERGENTE. Un bloc déplacé
# à la main pendant une session de développement est rétabli au contrat, pas dupliqué.
#
# AUCUN REMPLISSAGE N'EST CALCULÉ ICI, et ce n'est pas un oubli : `docs/SPEC-goals.md` §1 interdit
# de dériver `fill_percent` des cards du channel lié. Les valeurs ci-dessous sont SAISIES, comme
# celles d'un utilisateur.

GOAL_BOARD_ID='5eed0000-0000-4000-8000-0000000000e1'

# id | titre | remplissage | channel | x | y | couleur
GOAL_BLOCS=(
	"5eed0000-0000-4000-8000-0000000000e1|Doubler le pipeline commercial|25|-|40|40|brand"
	"5eed0000-0000-4000-8000-0000000000e2|Livrer la refonte du site vitrine|60|5eed0000-0000-4000-8000-000000000034|360|40|success"
	"5eed0000-0000-4000-8000-0000000000e3|Gagner un grand compte|40|5eed0000-0000-4000-8000-000000000032|680|40|accent"
	"5eed0000-0000-4000-8000-0000000000e4|Industrialiser la maintenance|0|5eed0000-0000-4000-8000-000000000035|360|240|neutral"
	"5eed0000-0000-4000-8000-0000000000e5|Former cinquante personnes|80|-|40|240|success"
	"5eed0000-0000-4000-8000-0000000000e6|Solder les dossiers 2023|100|-|680|240|neutral"
)

# id | source | cible | direction | libellé
GOAL_FLECHES=(
	"5eed0000-0000-4000-8000-0000000000f1|5eed0000-0000-4000-8000-0000000000e1|5eed0000-0000-4000-8000-0000000000e2|forward|nourrit"
	"5eed0000-0000-4000-8000-0000000000f2|5eed0000-0000-4000-8000-0000000000e2|5eed0000-0000-4000-8000-0000000000e5|backward|dépend de"
	"5eed0000-0000-4000-8000-0000000000f3|5eed0000-0000-4000-8000-0000000000e1|5eed0000-0000-4000-8000-0000000000e6|both|-"
	"5eed0000-0000-4000-8000-0000000000f4|5eed0000-0000-4000-8000-0000000000e3|5eed0000-0000-4000-8000-0000000000e4|forward|-"
)

echo
say "8 terdecies. Tableau d'objectifs de démonstration"

charge=$(jq -nc --arg id "$GOAL_BOARD_ID" --arg ws "$WS_ID" \
                --arg auteur '5eed0000-0000-4000-8000-000000000011' \
     '{id: $id, workspace_id: $ws, name: "Objectifs du trimestre",
       description: "Tableau blanc des objectifs de l’équipe. Les remplissages sont saisis à la main.",
       position: 1, archived_at: null, created_by: $auteur}')
code=$(api POST /rest/v1/goal_boards \
	-H 'Prefer: return=representation,resolution=merge-duplicates' \
	-d "$charge")
attendu "$code" "création du tableau d'objectifs" 200 201

for ligne in "${GOAL_BLOCS[@]}"; do
	IFS='|' read -r id titre remplissage channel x y couleur <<< "$ligne"

	if [ "$channel" = '-' ]; then
		charge=$(jq -nc --arg id "$id" --arg board "$GOAL_BOARD_ID" --arg titre "$titre" \
		                --argjson f "$remplissage" --argjson x "$x" --argjson y "$y" \
		                --arg couleur "$couleur" \
		                --arg auteur '5eed0000-0000-4000-8000-000000000011' \
		     '{id: $id, board_id: $board, title: $titre, fill_percent: $f, channel_id: null,
		       pos_x: $x, pos_y: $y, width: 260, height: 140, color: $couleur,
		       created_by: $auteur}')
	else
		charge=$(jq -nc --arg id "$id" --arg board "$GOAL_BOARD_ID" --arg titre "$titre" \
		                --argjson f "$remplissage" --argjson x "$x" --argjson y "$y" \
		                --arg couleur "$couleur" --arg ch "$channel" \
		                --arg auteur '5eed0000-0000-4000-8000-000000000011' \
		     '{id: $id, board_id: $board, title: $titre, fill_percent: $f, channel_id: $ch,
		       pos_x: $x, pos_y: $y, width: 260, height: 140, color: $couleur,
		       created_by: $auteur}')
	fi

	code=$(api POST /rest/v1/goal_blocks \
		-H 'Prefer: return=representation,resolution=merge-duplicates' \
		-d "$charge")
	attendu "$code" "création du bloc « $titre »" 200 201

	if [ "$channel" = '-' ]; then lien='sans lien'; else lien="lié"; fi
	printf '  %-34s %3d%%  %-10s %s\n' "${titre:0:34}" "$remplissage" "$couleur" "$lien"
done

for ligne in "${GOAL_FLECHES[@]}"; do
	IFS='|' read -r id source cible direction libelle <<< "$ligne"

	if [ "$libelle" = '-' ]; then
		charge=$(jq -nc --arg id "$id" --arg board "$GOAL_BOARD_ID" --arg s "$source" \
		                --arg c "$cible" --arg d "$direction" \
		     '{id: $id, board_id: $board, source_block_id: $s, target_block_id: $c,
		       direction: $d, label: null}')
	else
		charge=$(jq -nc --arg id "$id" --arg board "$GOAL_BOARD_ID" --arg s "$source" \
		                --arg c "$cible" --arg d "$direction" --arg l "$libelle" \
		     '{id: $id, board_id: $board, source_block_id: $s, target_block_id: $c,
		       direction: $d, label: $l}')
	fi

	code=$(api POST /rest/v1/goal_links \
		-H 'Prefer: return=representation,resolution=merge-duplicates' \
		-d "$charge")
	attendu "$code" "création de la flèche $direction" 200 201
done

# --- UN SECOND TABLEAU, ARCHIVÉ — docs/SPEC-goals.md §5.6, CRM-083 tranche 2 h ----------------
# @spec CRM-083 (docs/BACKLOG.md) — tranche 2 h, la reprise d'un tableau archivé
# @spec docs/SPEC-goals.md §5.6.2 lignes b, c, d et i ; docs/SPEC-seed.md §2.20
#
# SANS CE TABLEAU, LA CASE « AFFICHER LES ARCHIVÉS » COCHÉE NE MONTRERAIT RIEN, et une
# fonctionnalité livrée serait indémontrable sur le jeu de démonstration — ce que `CLAUDE.md` §8
# refuse. C'est le même motif qui a fait poser une card archivée et une card en corbeille à la
# section 8 ter : un état du cycle de vie que le seed ne porte pas est un état que personne ne peut
# regarder.
#
# IL PORTE UN BLOC, ET CE N'EST PAS DÉCORATIF : la ligne d'un tableau archivé rend son compte de
# blocs LISIBLES comme toute autre ligne (§5.6.2, ligne i). À zéro bloc, « Aucun objectif » et
# « 1 objectif » seraient indistinguables, et la ligne ne prouverait pas que le compte suit.
#
# `archived_at` EST UNE VALEUR FIXE, jamais `now()` : un seed doit être reproductible (`CLAUDE.md`
# §8), et un horodatage tiré à l'exécution rendrait la ligne différente à chaque rejeu. La colonne
# sert à masquer, jamais à ordonner ni à mesurer une durée — seule sa nullité compte
# (`webapp/src/lib/objectifs-ecriture.ts`, `archiverTableau`).
#
# SA POSITION EST 2, ET ELLE EST CONSERVÉE PAR LA REPRISE (§5.6.1, mesure 5) : désarchivé, il se
# range APRÈS « Objectifs du trimestre » plutôt qu'en tête, et une preuve peut le constater.
GOAL_BOARD_ARCHIVE_ID='5eed0000-0000-4000-8000-0000000000e2'

charge=$(jq -nc --arg id "$GOAL_BOARD_ARCHIVE_ID" --arg ws "$WS_ID" \
                --arg auteur '5eed0000-0000-4000-8000-000000000011' \
     '{id: $id, workspace_id: $ws, name: "Objectifs 2025 (clos)",
       description: "Tableau de l’exercice précédent, archivé. Il quitte la liste sans rien perdre.",
       position: 2, archived_at: "2026-01-15T09:00:00Z", created_by: $auteur}')
code=$(api POST /rest/v1/goal_boards \
	-H 'Prefer: return=representation,resolution=merge-duplicates' \
	-d "$charge")
attendu "$code" "création du tableau d'objectifs ARCHIVÉ" 200 201

charge=$(jq -nc --arg id '5eed0000-0000-4000-8000-0000000000e7' \
                --arg board "$GOAL_BOARD_ARCHIVE_ID" \
                --arg auteur '5eed0000-0000-4000-8000-000000000011' \
     '{id: $id, board_id: $board, title: "Clôturer l’exercice 2025", fill_percent: 100,
       channel_id: null, pos_x: 40, pos_y: 40, width: 260, height: 140, color: "neutral",
       created_by: $auteur}')
code=$(api POST /rest/v1/goal_blocks \
	-H 'Prefer: return=representation,resolution=merge-duplicates' \
	-d "$charge")
attendu "$code" "création du bloc du tableau archivé" 200 201

# L'ÉTAT EST VÉRIFIÉ, ET NON SUPPOSÉ. Un rejeu convergent qui aurait rendu `archived_at` à null
# — par exemple parce qu'une preuve a désarchivé le tableau sans le remettre — laisserait le seed
# vert et la case « Afficher les archivés » vide, sans que rien ne le dise.
archives=$(curl -s "$API/rest/v1/goal_boards?workspace_id=eq.$WS_ID&archived_at=not.is.null&select=id" \
	-H "apikey: $SERVICE_ROLE_KEY" -H "Authorization: Bearer $SERVICE_ROLE_KEY" \
	| jq -r 'length')
[ "${archives:-0}" -ge 1 ] || die "le jeu de démonstration doit porter au moins UN tableau
        d'objectifs archivé (docs/SPEC-goals.md §5.6), sinon la case « Afficher les archivés »
        reste vide et la reprise d'un tableau n'est démontrable sur aucun écran."
printf '  %-34s %s\n' 'Objectifs 2025 (clos)' 'archivé, 1 bloc'

# LES TROIS DIRECTIONS SONT VÉRIFIÉES, ET NON SUPPOSÉES. Sans ce contrôle, une flèche recopiée
# avec la mauvaise direction rendrait un seed vert et un canevas qui ne montre jamais sa pointe
# double — et `CRM-083` n'aurait rien à capturer pour deux de ses trois cas.
directions=$(curl -s "$API/rest/v1/goal_links?board_id=eq.$GOAL_BOARD_ID&select=direction" \
	-H "apikey: $SERVICE_ROLE_KEY" -H "Authorization: Bearer $SERVICE_ROLE_KEY" \
	| jq -r '[.[].direction] | unique | length')
[ "${directions:-0}" -eq 3 ] || die "le tableau d'objectifs doit porter les TROIS directions de
        flèche (forward, backward, both — docs/SPEC-goals.md §2.3), mais n'en compte que
        « ${directions:-0} ». Le canevas de CRM-083 ne pourrait alors éprouver son rendu des
        pointes qu'à moitié."

# LE BLOC INVISIBLE EST VÉRIFIÉ AVEC LE VRAI JETON DE LA LECTRICE, jamais déduit du seul modèle.
# C'est le contrôle qui distingue « la donnée est posée » de « la règle s'applique » : un bloc
# lié à un channel fermé qui resterait visible à Farida serait une FUITE, et le seed la
# révélerait ici plutôt qu'en production.
#
# LE JETON EST OBTENU PAR LA VRAIE ROUTE DE CONNEXION, comme celui de l'administratrice à la
# section 7 : un contrôle qui s'appuierait sur la clé de service ne prouverait rien, la clé de
# service traversant la RLS.
JETON_VIEWER=$(sso_jeton_interne "$API" "$ANON_KEY" 'viewer@p2enjoy.test' || true)
[ -n "$JETON_VIEWER" ] || die "connexion de la lectrice seedée impossible : la visibilité des blocs
        d'objectifs ne peut pas être vérifiée avec un jeton réel (docs/SPEC-goals.md §4.1)."

vus=$(curl -s "$API/rest/v1/goal_blocks?board_id=eq.$GOAL_BOARD_ID&select=id" \
	-H "apikey: $ANON_KEY" -H "Authorization: Bearer $JETON_VIEWER" | jq -r 'length')
[ "${vus:-0}" -eq 5 ] || die "la lectrice doit voir CINQ des six blocs du tableau d'objectifs —
        « Gagner un grand compte » vise « Grands comptes », qu'elle ne lit pas (docs/SPEC-goals.md
        §4.1) —, mais elle en voit « ${vus:-0} ». Soit la règle de visibilité ne s'applique pas,
        soit le seed ne la démontre plus."

# ET SA FLÈCHE, ELLE, RESTE LISIBLE. La lecture d'un lien ne dépend que du tableau (§9 bis.7) :
# les QUATRE flèches sont rendues à la lectrice, dont celle qui part du bloc qu'elle ne voit pas.
# C'est l'état « pointillés vers le vide » du §5.4, et c'est ici qu'il devient démontrable.
fleches_vues=$(curl -s "$API/rest/v1/goal_links?board_id=eq.$GOAL_BOARD_ID&select=id" \
	-H "apikey: $ANON_KEY" -H "Authorization: Bearer $JETON_VIEWER" | jq -r 'length')
[ "${fleches_vues:-0}" -eq 4 ] || die "la lectrice doit voir les QUATRE flèches du tableau, la
        lecture d'un lien ne dépendant que du tableau (docs/SCHEMA.md §9 bis.7), mais elle en voit
        « ${fleches_vues:-0} ». L'état « pointillés vers le vide » du §5.4 cesse alors d'être
        démontrable."

info "Vérifié avec le jeton réel de la lectrice : 5 blocs sur 6, et les 4 flèches"

info "Objectifs : 1 tableau, 6 blocs dont 3 liés et 1 fermé à la lectrice, 4 flèches couvrant les
      trois directions — docs/SPEC-goals.md §5"

# --- 8 quaterdecies. Budgets de démonstration — docs/SPEC-costs.md §2, CRM-084 ------------------
# @spec CRM-084 (docs/BACKLOG.md) — budgets, occurrences et clôture
# @spec docs/SPEC-costs.md §2.1 (budgets), §2.2 (occurrences), §3.1 (lecture par le track),
#       §4.1 (administration), §4.5 (regroupement par devise), §4.7 (états)
# @spec docs/SCHEMA.md §9 bis.4, §9 bis.5
#
# QUATRE budgets et DEUX occurrences, posés par la véritable API REST avec la clé de service,
# comme les tracks (décision 32) : le seed ne parle jamais SQL à la place du produit.
#
# CE QUE CE JEU DOIT DÉMONTRER, ET POURQUOI CHAQUE LIGNE EXISTE.
#
#   * UN BUDGET SUR UN TRACK FERMÉ À LA LECTRICE. « Prospection sortante » vit sur
#     « Conseil & IA », que Farida ne lit pas — MESURÉ sur la pile : `app.can_read_track` lui rend
#     faux pour ce track, son droit fin `none` n'étant pas rouvert au niveau du TRACK par son
#     `channel_members` sur « Prospection ». Sans ce budget, la règle du §3.1 ne serait
#     démontrable sur AUCUN écran : les trois profils verraient la même liste, et l'écran de
#     `CRM-086` n'aurait jamais l'occasion de rendre un cumul qui diffère selon le lecteur.
#
#   * UN BUDGET RÉCURRENT À DEUX OCCURRENCES, DONT UNE CLÔTURÉE. C'est le seul jeu qui permette à
#     `CRM-086` de rendre ses deux vues sur la MÊME donnée : agrégé dans la vue du track (§4.2),
#     détaillé par occurrence dans sa fiche (§4.3). Avec une seule occurrence, les deux vues
#     seraient indistinguables et la règle ne serait pas éprouvée.
#
#   * UN BUDGET CLÔTURÉ, qui n'apparaît pas dans l'histogramme du track (§4.2) et se cache
#     derrière l'interrupteur de l'administration (§4.1). Sans lui, l'état « clôturé » serait
#     documenté sans être démontrable, ce que `CLAUDE.md` §8 refuse.
#
#   * UNE SECONDE DEVISE. Le §4.5 pose que « les devises ne se mélangent pas » et impose un
#     histogramme PAR devise présente. Un jeu entièrement en euros rendrait cette règle
#     indémontrable, et la contrainte `^[A-Z]{3}$` de la migration resterait décorative. « Suisse
#     romande » est donc en `CHF`.
#
# LES DEUX CLÔTURES SONT DES GESTES, PAS DES COLONNES POSÉES À LA CRÉATION. Le budget « Salon du
# web 2025 » et l'occurrence « Janvier 2026 » naissent OUVERTS, puis sont clôturés par un vrai
# `PATCH`, comme un administrateur le ferait. `CLAUDE.md` §8 interdit de fabriquer la trace d'un
# processus au lieu de l'exécuter, et une clôture posée à l'insertion ne prouverait pas que la
# clôture fonctionne.
#
# AUCUNE OCCURRENCE N'EST ENGENDRÉE, et ce n'est pas un oubli : `docs/SPEC-costs.md` §2.2 interdit
# toute génération automatique. Il y a « Janvier » et « Février », il n'y a PAS « Mars » — il ne
# s'est rien passé en mars, et c'est une information.
#
# `resolution=merge-duplicates` sur la clé primaire : l'écriture est CONVERGENTE. Un budget doté à
# la main pendant une session de développement est rétabli au contrat, pas dupliqué.

# LES TROIS ÉTATS DU SEUIL D'ANCIENNETÉ SONT PORTÉS ICI, ET LES TROIS SONT NÉCESSAIRES
# (`docs/SPEC-costs.md` §2.1 bis, arbitrage d'INC-183). Le seuil décide si la colonne
# « Ancienneté » de l'onglet « À saisir » passe en danger ; sans les trois, une régression qui
# confondrait « aucun seuil » et « seuil non franchi » passerait inaperçue, les deux rendant la
# même chose à l'écran :
#   * « Prospection sortante » — seuil 30, et sa ligne sans réel est ANTIDATÉE de 120 jours plus
#     bas : c'est le seul cas OÙ LE SIGNAL S'ALLUME ;
#   * « Publicité 2026 » — seuil 90, jamais franchi par une ligne née à l'exécution du seed ;
#   * « Salon du web 2025 » et « Suisse romande » — AUCUN seuil : leurs lignes ne seront jamais
#     signalées, fussent-elles vieilles de mille jours.

# id | track | nom | devise | enveloppe | récurrent | position | seuil d'ancienneté
BUDGETS_SEED=(
	"5eed0000-0000-4000-8000-0000000000c1|5eed0000-0000-4000-8000-000000000021|Prospection sortante|EUR|12000.00|false|1|30"
	"5eed0000-0000-4000-8000-0000000000c2|5eed0000-0000-4000-8000-000000000022|Publicité 2026|EUR|24000.00|true|1|90"
	"5eed0000-0000-4000-8000-0000000000c3|5eed0000-0000-4000-8000-000000000022|Salon du web 2025|EUR|8000.00|false|2|"
	"5eed0000-0000-4000-8000-0000000000c4|5eed0000-0000-4000-8000-000000000023|Suisse romande|CHF|15000.00|false|1|"
)

# id | budget | libellé | début | fin | enveloppe
OCCURRENCES_SEED=(
	"5eed0000-0000-4000-8000-0000000000d1|5eed0000-0000-4000-8000-0000000000c2|Janvier 2026|2026-01-01|2026-01-31|2000.00"
	"5eed0000-0000-4000-8000-0000000000d2|5eed0000-0000-4000-8000-0000000000c2|Février 2026|2026-02-01|2026-02-28|2500.00"
)

BUDGET_CLOTURE='5eed0000-0000-4000-8000-0000000000c3'
OCCURRENCE_CLOTUREE='5eed0000-0000-4000-8000-0000000000d1'

echo
say "8 quaterdecies. Budgets de démonstration"

for ligne in "${BUDGETS_SEED[@]}"; do
	IFS='|' read -r id track nom devise enveloppe recurrent position seuil <<< "$ligne"

	# `null` EXPLICITE ET NON CHAÎNE VIDE pour un seuil non décidé, exactement comme le réel d'une
	# ligne de coût plus bas : un `0` y dirait « toute ligne est en retard dès sa naissance », et la
	# contrainte `budgets_stale_check` le refuserait de toute façon (§2.1 bis).
	charge=$(jq -nc --arg id "$id" --arg track "$track" --arg nom "$nom" --arg devise "$devise" \
	                --argjson enveloppe "$enveloppe" --argjson recurrent "$recurrent" \
	                --argjson position "$position" --argjson seuil "${seuil:-null}" \
	                --arg auteur '5eed0000-0000-4000-8000-000000000011' \
	     '{id: $id, track_id: $track, name: $nom, currency: $devise,
	       planned_amount: $enveloppe, is_recurrent: $recurrent, closed_at: null,
	       position: $position, stale_after_days: $seuil, created_by: $auteur}')

	code=$(api POST /rest/v1/budgets \
		-H 'Prefer: return=representation,resolution=merge-duplicates' \
		-d "$charge")
	attendu "$code" "création du budget « $nom »" 200 201

	if [ "$recurrent" = 'true' ]; then nature='récurrent'; else nature='simple'; fi
	printf '  %-24s %-4s %10s  %-10s seuil %s\n' \
	       "${nom:0:24}" "$devise" "$enveloppe" "$nature" "${seuil:-aucun}"
done

for ligne in "${OCCURRENCES_SEED[@]}"; do
	IFS='|' read -r id budget libelle debut fin enveloppe <<< "$ligne"

	charge=$(jq -nc --arg id "$id" --arg budget "$budget" --arg l "$libelle" \
	                --arg debut "$debut" --arg fin "$fin" --argjson enveloppe "$enveloppe" \
	     '{id: $id, budget_id: $budget, label: $l, period_start: $debut, period_end: $fin,
	       planned_amount: $enveloppe, closed_at: null}')

	code=$(api POST /rest/v1/budget_occurrences \
		-H 'Prefer: return=representation,resolution=merge-duplicates' \
		-d "$charge")
	attendu "$code" "création de l'occurrence « $libelle »" 200 201

	printf '  %-24s %s → %s\n' "  ↳ ${libelle:0:22}" "$debut" "$fin"
done

# --- 8 quindecies. Lignes de coût de démonstration — docs/SPEC-costs.md §2.3, CRM-085 -----------
# @spec CRM-085 (docs/BACKLOG.md) — lignes de coût d'une affaire : modèle
# @spec docs/SPEC-costs.md §1 (le cas qui a motivé la demande), §2.3 (card_costs), §3.1 (double
#       condition de lecture), §4.4 (le réel inconnu), §4.6 (section de la fiche), §4.8 (à saisir)
# @spec docs/SCHEMA.md §9 bis.6
#
# ELLES SONT POSÉES *AVANT* LES CLÔTURES DE LA SECTION PRÉCÉDENTE, ET CE N'EST PAS UN DÉTAIL
# D'ORDONNANCEMENT. Le trigger `app.card_costs_verifier_rattachement` refuse toute ligne neuve sur
# un budget ou une occurrence clôturés, y compris à la clé de service — une garde qui ne vivrait
# que dans la politique serait franchissable par elle. Poser la ligne PUIS clôturer est donc le
# seul chemin, et c'est aussi le vrai geste du §2.3 : « on clôt une campagne PUIS les factures
# arrivent ». Le seed raconte cette histoire dans son ordre réel plutôt que de la fabriquer.
#
# CE QUE CE JEU DOIT DÉMONTRER, ET POURQUOI CHAQUE LIGNE EXISTE.
#
#   * LE CAS DU RESPONSABLE, MOT POUR MOT (§1). « Refonte intranet Ville de Lyon » porte DEUX
#     lignes de nature différente : « Publicité — estimé 100, réel INCONNU » et « Production —
#     estimé 350, réel 375 ». Une affectation unique par affaire ne rendrait pas ce cas, et c'est
#     la raison d'être du modèle. La première ligne est aussi le seul jeu qui rende démontrable la
#     mention du §4.4 — « n lignes sans coût réel saisi » — et le badge de l'onglet du §4.8.
#
#   * UNE LIGNE SUR UN BUDGET RÉCURRENT, DANS CHACUNE DE SES DEUX OCCURRENCES. « Publicité » vit
#     dans « Février 2026 », « Portail adhérents — MGEN Loire » dans « Janvier 2026 ». Sans deux
#     occurrences PEUPLÉES, la vue agrégée du §4.2 et la vue détaillée du §4.3 rendraient le même
#     dessin et la règle ne serait pas éprouvée.
#
#   * UNE LIGNE QUI SURVIT À LA CLÔTURE DE SON BUDGET, et une autre à celle de son occurrence.
#     « Production » est rattachée à « Salon du web 2025 » et « Portail adhérents » à
#     « Janvier 2026 », toutes deux clôturées juste après. Elles prouvent que clôturer n'efface pas
#     l'histoire (§2.3).
#
#   * UNE LIGNE SANS RÉEL SUR UN BUDGET CLÔTURÉ — « Impression plaquettes », ajoutée le 2026-08-20
#     par `CRM-086` tranche 6a. C'EST LE SEUL JEU QUI PEUPLE RÉELLEMENT L'ONGLET « À SAISIR » DU
#     §4.8 AVEC UNE LIGNE CLOSE, et son absence était un défaut du contrat : les deux lignes
#     ci-dessus survivent bien à leur clôture, mais leur réel est DÉJÀ saisi — elles ne paraissent
#     donc pas dans un onglet qui ne liste que les réels manquants. La Definition of Done de
#     `CRM-086` exige explicitement qu'« une ligne d'un budget clôturé soit présente et
#     saisissable » ; sans cette ligne, cette preuve ne pouvait porter sur rien.
#
#     ELLE REND AUSSI MESURABLE LA DIVERGENCE D'INC-182 : l'histogramme du §4.2 exclut les budgets
#     clos, donc la mention du §4.4 compte UNE ligne sans réel sur « Studio web » là où le badge de
#     l'onglet en compte DEUX. Le registre attend l'arbitrage ; le jeu de données rend l'écart
#     observable au lieu de le laisser théorique.
#
#     ELLE EST POSÉE SUR « Portail adhérents — MGEN Loire » (…0cc), ET **PAS** SUR « Refonte
#     intranet Ville de Lyon », ET C'EST UNE CORRECTION FAITE À SA CAUSE. Écrite d'abord sur …0c4,
#     elle a fait rougir SIX scénarios de `e2e/ui/card-costs.spec.ts` — et ces scénarios avaient
#     raison : la première puce de ce commentaire promet que cette affaire porte « le cas du
#     responsable, MOT POUR MOT (§1) », c'est-à-dire DEUX lignes et deux seulement. Une troisième y
#     aurait cassé le contrat que ce seed s'est donné, et réviser six preuves pour l'accommoder
#     aurait été corriger le symptôme. …0cc porte déjà « Achat d'espace » sur le budget récurrent,
#     et aucune preuve n'y compte de lignes.
#
#     Elle est posée AVANT la clôture du budget, comme toutes les autres : le trigger refuserait une
#     ligne neuve sur un budget clos, y compris à la clé de service.
#
#   * LA LIGNE QUI MOTIVE LA DOUBLE CONDITION DE LECTURE (§3.1), ET ELLE SEULE LA REND
#     DÉMONTRABLE. « Formation Data & IA — promo 2026 » vit sur « Formation », que Farida LIT ;
#     elle est rattachée à « Prospection sortante », qui vit sur « Conseil & IA », que Farida ne
#     lit PAS. Farida voit donc l'affaire et ne voit AUCUNE de ses lignes. Sans ce cas, la double
#     condition serait indistinguable d'une condition simple sur la card, et une régression qui
#     supprimerait `app.can_read_budget` de la politique passerait inaperçue.
#
#     Le rattachement croisé — une card d'un track, un budget d'un autre — n'est PAS un défaut du
#     jeu de données : le §3.1 le nomme explicitement comme le cas que la règle existe pour
#     traiter. La base l'autorise ; c'est le sélecteur du §4.6 qui ne propose que les budgets du
#     track de la card, et cette restriction est d'interface.
#
# `resolution=merge-duplicates` sur la clé primaire : l'écriture est CONVERGENTE. Une ligne dont le
# réel a été saisi à la main pendant une session de développement est rétablie au contrat.

# UNE LIGNE EST ANTIDATÉE, ET C'EST UNE MESURE QUI L'IMPOSE (`docs/SPEC-costs.md` §2.1 bis).
# Toutes les lignes de ce tableau naissent à l'exécution du seed : leur ancienneté est de ZÉRO
# jour, mesuré le 2026-08-29. Aucune ne franchirait donc jamais aucun seuil, et la variante de
# danger de la colonne « Ancienneté » (§5.31 du design system) serait livrée INDÉMONTRABLE —
# `CLAUDE.md` §8 exige que le seed démontre chaque fonctionnalité livrée.
#
# « Prospection terrain » naît donc à J-120 sur un budget dont le seuil est 30 : c'est la seule
# ligne du jeu qui s'allume. L'antidatage passe par le MÊME chemin d'API que le reste — un
# `created_at` explicite au `POST`, accepté et conservé tel quel, MESURÉ le même jour (mesure M5).
# Ce n'est pas une trace fabriquée au sens de `CLAUDE.md` §8 : la ligne est réellement créée par le
# vrai mécanisme, seule sa date de naissance est choisie, comme les deux clôtures plus bas
# choisissent la leur.
#
# Depuis la migration 0104 (`CRM-013`, INC-238, docs/SPEC-permissions-rls.md §4.4.7), seule la clé de service — celle
# de `api` — pose cette date : un jeton ordinaire reçoit `403`. L'antidatage d'ici en dépend.
ANTIDATAGE_JOURS=120
COUT_ANTIDATE='5eed0000-0000-4000-8000-0000000000e4'

# id | card | budget | occurrence | libellé | estimé | réels (séparés par des espaces) | soldée
#
# DEPUIS `CRM-099` (docs/SPEC-costs.md §2.3 bis), UNE LIGNE PORTE SES RÉELS, et le réel de la ligne est leur somme,
# tenue par la base. « Achat d'espace » reçoit DEUX réels puis est SOLDÉE — elle quitte l'onglet « À saisir » ;
# « Production » reçoit le sien du business developer APRÈS la clôture de son budget (plus bas) et reste OUVERTE.
COUTS_SEED=(
	"5eed0000-0000-4000-8000-0000000000e1|5eed0000-0000-4000-8000-0000000000c4|5eed0000-0000-4000-8000-0000000000c2|5eed0000-0000-4000-8000-0000000000d2|Publicité|100.00||"
	"5eed0000-0000-4000-8000-0000000000e2|5eed0000-0000-4000-8000-0000000000c4|5eed0000-0000-4000-8000-0000000000c3||Production|350.00||"
	"5eed0000-0000-4000-8000-0000000000e3|5eed0000-0000-4000-8000-0000000000cc|5eed0000-0000-4000-8000-0000000000c2|5eed0000-0000-4000-8000-0000000000d1|Achat d'espace|900.00|500.00 380.00|oui"
	"5eed0000-0000-4000-8000-0000000000e4|5eed0000-0000-4000-8000-0000000000c7|5eed0000-0000-4000-8000-0000000000c1||Prospection terrain|800.00||"
	"5eed0000-0000-4000-8000-0000000000e5|5eed0000-0000-4000-8000-0000000000cc|5eed0000-0000-4000-8000-0000000000c3||Impression plaquettes|1200.00||"
)

echo
say "8 quindecies. Lignes de coût de démonstration"

for ligne in "${COUTS_SEED[@]}"; do
	IFS='|' read -r id card budget occurrence libelle estime reels soldee <<< "$ligne"

	# `null` EXPLICITE ET NON CHAÎNE VIDE pour le réel inconnu : `actual_cost` nul n'est pas zéro
	# (§2.3), et une coercition qui écrirait `0` détruirait la seule distinction que cette
	# spécification défend. Même traitement pour `occurrence_id`, exigée si et seulement si le
	# budget est récurrent.
	# LA NAISSANCE EST CALCULÉE À CHAQUE EXÉCUTION, jamais figée dans une constante : une date en
	# dur vieillirait toute seule et finirait par franchir n'importe quel seuil, y compris ceux que
	# le jeu veut voir NON franchis. Les autres lignes n'envoient rien et naissent à `now()`.
	if [ "$id" = "$COUT_ANTIDATE" ]; then
		naissance=$(date -u -d "-${ANTIDATAGE_JOURS} days" '+%Y-%m-%dT%H:%M:%SZ')
	else
		naissance=''
	fi

	charge=$(jq -nc --arg id "$id" --arg card "$card" --arg budget "$budget" \
	                --arg occurrence "$occurrence" --arg l "$libelle" \
	                --argjson estime "$estime" \
	                --arg naissance "$naissance" \
	                --arg auteur '5eed0000-0000-4000-8000-000000000011' \
	     '{id: $id, card_id: $card, budget_id: $budget,
	       occurrence_id: (if $occurrence == "" then null else $occurrence end),
	       label: $l, estimated_cost: $estime, created_by: $auteur}
	      + (if $naissance == "" then {} else {created_at: $naissance} end)')

	code=$(api POST /rest/v1/card_costs \
		-H 'Prefer: return=representation,resolution=merge-duplicates' \
		-d "$charge")
	attendu "$code" "création de la ligne de coût « $libelle »" 200 201

	# LES RÉELS, PAR LA TABLE QUI LES PORTE (CRM-099). CONVERGENT : une ligne qui en a déjà, ou qui est soldée, n'en
	# reçoit pas d'autres — un rejeu doublerait sinon la dépense. Puis « Soldé », par le vrai geste de la ligne.
	code=$(api GET "/rest/v1/card_cost_actuals?select=id&card_cost_id=eq.$id")
	attendu "$code" "lecture des réels de « $libelle »" 200
	poses='déjà présents, non réécrits'
	[ "$(jq -r 'length' "$CORPS")" = "0" ] && poses='— aucun'
	if [ "$(jq -r 'length' "$CORPS")" = "0" ] && [ -n "$reels" ]; then
		poses="$reels"
		for montant in $reels; do
			code=$(api POST /rest/v1/card_cost_actuals \
				-d "$(jq -nc --arg ligne "$id" --argjson m "$montant" --arg auteur '5eed0000-0000-4000-8000-000000000011' \
					'{card_cost_id: $ligne, amount: $m, created_by: $auteur}')")
			attendu "$code" "réel de « $libelle »" 201
		done
	fi
	if [ "$soldee" = "oui" ]; then
		code=$(api PATCH "/rest/v1/card_costs?id=eq.$id&settled_at=is.null" \
			-d "$(jq -nc --arg maintenant "$(date -u '+%Y-%m-%dT%H:%M:%SZ')" '{settled_at: $maintenant}')")
		attendu "$code" "soldé de « $libelle »" 200 204
	fi

	printf '  %-22s estimé %8s   réels %s%s\n' "${libelle:0:22}" "$estime" "$poses" "${soldee:+ — soldée}"
done

info "Lignes de coût : ${#COUTS_SEED[@]} dont 3 sans réel, 2 sur un budget récurrent, 1 sans réel sur
      un budget clôturé ; « Achat d'espace » porte DEUX réels et est SOLDÉE — docs/SPEC-costs.md §2.3,
      §2.3 bis et §4.8
      « Prospection terrain » naît à J-${ANTIDATAGE_JOURS} sur un budget de seuil 30 : c'est la
      SEULE ligne en retard du jeu, et la seule qui allume la variante de danger du §5.31"

# LES DEUX CLÔTURES, PAR LE VRAI GESTE. Un `PATCH` qui pose `closed_at`, exactement ce que
# l'administration des budgets enverra (§4.1). Convergent : rejouer le seed sur une base déjà
# clôturée réécrit la même valeur sans erreur.
code=$(api PATCH "/rest/v1/budgets?id=eq.$BUDGET_CLOTURE" \
	-H 'Prefer: return=representation' \
	-d "$(jq -nc '{closed_at: "2026-06-30T17:00:00Z"}')")
attendu "$code" "clôture du budget « Salon du web 2025 »" 200

code=$(api PATCH "/rest/v1/budget_occurrences?id=eq.$OCCURRENCE_CLOTUREE" \
	-H 'Prefer: return=representation' \
	-d "$(jq -nc '{closed_at: "2026-02-05T17:00:00Z"}')")
attendu "$code" "clôture de l'occurrence « Janvier 2026 »" 200

info "Clôtures posées par un vrai PATCH : 1 budget et 1 occurrence sur 2"

# LA VISIBILITÉ EST VÉRIFIÉE AVEC LE VRAI JETON DE LA LECTRICE, jamais déduite du seul modèle.
# C'est le contrôle qui distingue « la donnée est posée » de « la règle s'applique » : un budget
# d'un track fermé qui resterait visible à Farida serait une FUITE — le nom d'une enveloppe et son
# montant —, et le seed la révélerait ici plutôt qu'en production.
#
# LE JETON EST OBTENU PAR LA VRAIE ROUTE DE CONNEXION, comme celui de l'administratrice à la
# section 7 : un contrôle qui s'appuierait sur la clé de service ne prouverait rien, la clé de
# service traversant la RLS.
JETON_VIEWER=$(sso_jeton_interne "$API" "$ANON_KEY" 'viewer@p2enjoy.test' || true)
[ -n "$JETON_VIEWER" ] || die "connexion de la lectrice seedée impossible : la visibilité des
        budgets ne peut pas être vérifiée avec un jeton réel (docs/SPEC-costs.md §3.1)."

vus=$(curl -s "$API/rest/v1/budgets?select=id" \
	-H "apikey: $ANON_KEY" -H "Authorization: Bearer $JETON_VIEWER" | jq -r 'length')
[ "${vus:-0}" -eq 3 ] || die "la lectrice doit voir TROIS des quatre budgets — « Prospection
        sortante » vit sur « Conseil & IA », qu'elle ne lit pas (docs/SPEC-costs.md §3.1) —, mais
        elle en voit « ${vus:-0} ». Soit la règle de lecture ne s'applique pas, soit le seed ne la
        démontre plus."

# ET L'ÉCRITURE EST REFUSÉE AU BUSINESS DEVELOPER, qui pourtant ÉCRIT les affaires de ce track.
# C'est la ligne de partage du §3 — « le budget est un cadre, l'affectation est un geste » —, et
# c'est la seule règle du sous-système qu'un jeu de données ne peut pas montrer : elle ne se voit
# qu'en essayant. Le refus attendu est un 403 rendu par la politique, pas une absence de ligne.
JETON_BIZDEV=$(sso_jeton_interne "$API" "$ANON_KEY" 'bizdev@p2enjoy.test' || true)
[ -n "$JETON_BIZDEV" ] || die "connexion du business developer seedé impossible : le refus
        d'écriture d'un budget ne peut pas être vérifié avec un jeton réel."

refus=$(curl -s -o /dev/null -w '%{http_code}' -X POST "$API/rest/v1/budgets" \
	-H "apikey: $ANON_KEY" -H "Authorization: Bearer $JETON_BIZDEV" \
	-H 'Content-Type: application/json' \
	-d "$(jq -nc --arg track '5eed0000-0000-4000-8000-000000000022' \
	      '{track_id: $track, name: "Budget refusé au bizdev", position: 99}')")
[ "$refus" = '403' ] || die "le business developer doit se voir REFUSER la création d'un budget
        avec le code 403 (docs/SPEC-costs.md §3.2), mais l'API a rendu « $refus ». Si c'est un
        201, la ligne de partage entre le cadre et le geste n'est plus tenue et un budget vient
        d'être créé par un non-administrateur."

info "Vérifié avec les jetons réels : la lectrice voit 3 budgets sur 4, le bizdev en crée 0 (403)"

# LA DOUBLE CONDITION DE LECTURE DE `card_costs`, VÉRIFIÉE PAR LE CAS QUI LA MOTIVE (§3.1).
# C'est le contrôle central de `CRM-085`, et il ne se déduit d'aucun modèle : Farida LIT l'affaire
# « Formation Data & IA — promo 2026 » — c'est vérifié ici même, sans quoi zéro ligne ne prouverait
# rien —, et ne voit AUCUNE de ses lignes de coût, la seule qu'elle porte étant rattachée à un
# budget d'un track qui lui est fermé. Une politique qui n'exigerait que `app.can_read_card`
# rendrait ici UNE ligne, et divulguerait le nom et le montant d'une enveloppe interdite.
CARD_LISIBLE_BUDGET_FERME='5eed0000-0000-4000-8000-0000000000c7'

affaire_vue=$(curl -s "$API/rest/v1/cards?select=id&id=eq.$CARD_LISIBLE_BUDGET_FERME" \
	-H "apikey: $ANON_KEY" -H "Authorization: Bearer $JETON_VIEWER" | jq -r 'length')
[ "${affaire_vue:-0}" -eq 1 ] || die "la lectrice doit LIRE l'affaire « Formation Data & IA — promo
        2026 », sans quoi l'absence de ses lignes de coût ne prouverait rien de la double condition
        du §3.1 : elle ne prouverait que le droit manquant sur la card."

lignes_vues=$(curl -s "$API/rest/v1/card_costs?select=id&card_id=eq.$CARD_LISIBLE_BUDGET_FERME" \
	-H "apikey: $ANON_KEY" -H "Authorization: Bearer $JETON_VIEWER" | jq -r 'length')
[ "${lignes_vues:-0}" -eq 0 ] || die "la lectrice lit cette affaire mais NE DOIT VOIR AUCUNE de ses
        lignes de coût : la seule qu'elle porte est rattachée à « Prospection sortante », budget du
        track « Conseil & IA » qui lui est fermé (docs/SPEC-costs.md §3.1). L'API lui en rend
        « ${lignes_vues:-0} », donc la double condition de lecture n'est plus tenue et le nom d'une
        enveloppe interdite fuit."

# ET LA MÊME LIGNE EST BIEN LÀ POUR QUI LIT LES DEUX. Sans cette contre-épreuve, une table
# `card_costs` VIDE satisferait le contrôle ci-dessus et le seed se féliciterait de rien.
lignes_totales=$(curl -s "$API/rest/v1/card_costs?select=id" \
	-H "apikey: $SERVICE_ROLE_KEY" -H "Authorization: Bearer $SERVICE_ROLE_KEY" | jq -r 'length')
[ "${lignes_totales:-0}" -eq "${#COUTS_SEED[@]}" ] || die "la base doit porter ${#COUTS_SEED[@]}
        lignes de coût, elle en porte « ${lignes_totales:-0} »."

# LE REFUS D'INSERTION SUR UN BUDGET CLÔTURÉ, AVEC UN JETON RÉEL, ET C'EST LE *TRIGGER* QUI PARLE.
# MESURÉ le 2026-08-19 : PostgreSQL exécute les triggers `BEFORE INSERT` **avant** d'appliquer le
# `WITH CHECK` de la politique, si bien que l'appelant reçoit `400 / 23514` — le message du trigger,
# qui NOMME la clôture — et non le `403 / 42501` d'un refus de politique. La politique porte la même
# règle et reste utile ; elle n'est simplement pas celle que le client entend sur ce chemin.
#
# La distinction n'est pas cosmétique : `CRM-086` devra classer ce refus pour en tirer un message,
# et un module qui guetterait un `403` ici ne le reconnaîtrait jamais.
refus_clos=$(curl -s -o /dev/null -w '%{http_code}' -X POST "$API/rest/v1/card_costs" \
	-H "apikey: $ANON_KEY" -H "Authorization: Bearer $JETON_BIZDEV" \
	-H 'Content-Type: application/json' \
	-d "$(jq -nc --arg card '5eed0000-0000-4000-8000-0000000000c4' \
	             --arg budget "$BUDGET_CLOTURE" \
	      '{card_id: $card, budget_id: $budget, label: "Refusée", estimated_cost: 10}')")
[ "$refus_clos" = '400' ] || die "une ligne de coût sur le budget CLÔTURÉ « Salon du web 2025 »
        doit être refusée avec le code 400 rendu par le trigger (docs/SPEC-costs.md §2.3 et §3.2),
        mais l'API a rendu « $refus_clos ». Si c'est un 201, un budget clos accepte de nouveau des
        dépenses et la comparaison prévisionnel/réel de tout budget arrêté devient réécrivable ; si
        c'est un 403, c'est la politique qui a parlé et le trigger a cessé de garder les écrivains
        qui traversent la RLS."

# ET UN RÉEL SE SAISIT ENCORE SUR CE MÊME BUDGET CLOS — c'est la frontière EXACTE du §2.3, et les
# deux résultats doivent différer. Le business developer écrit l'affaire ; il saisit donc la
# facture qui arrive après la clôture, sans rouvrir l'enveloppe. Depuis `CRM-099`, la facture est un
# RÉEL de la ligne (§2.3 bis), posé une fois : un rejeu qui la retrouverait n'en ajoute pas une seconde.
code=$(api GET "/rest/v1/card_cost_actuals?select=id&card_cost_id=eq.5eed0000-0000-4000-8000-0000000000e2")
attendu "$code" "lecture des réels de « Production »" 200
if [ "$(jq -r 'length' "$CORPS")" = "0" ]; then
	maj_clos=$(curl -s -o /dev/null -w '%{http_code}' -X POST "$API/rest/v1/card_cost_actuals" \
		-H "apikey: $ANON_KEY" -H "Authorization: Bearer $JETON_BIZDEV" \
		-H 'Content-Type: application/json' -H 'Prefer: return=representation' \
		-d "$(jq -nc '{card_cost_id: "5eed0000-0000-4000-8000-0000000000e2", amount: 375.00, label: "Facture imprimeur"}')")
else
	maj_clos='201'
fi
[ "$maj_clos" = '201' ] || die "le coût RÉEL d'une ligne rattachée à un budget clôturé doit rester
        saisissable (docs/SPEC-costs.md §2.3, « on clôt une campagne puis les factures arrivent »),
        mais l'API a rendu « $maj_clos ». Si le refus est symétrique de celui de l'insertion, la
        frontière du §2.3 n'est plus tenue et il faudrait rouvrir un budget pour saisir une
        facture."

# LA POPULATION DE L'ONGLET « À SAISIR » DU §4.8, ET LE DROIT D'ÉCRITURE QUE LA BASE EN REND.
# Ajouté le 2026-08-20 par `CRM-086` tranche 6a. Le contrôle vérifie la lecture EXACTE que l'onglet
# émet — `settled_at is null` depuis `CRM-099` (`actual_cost is null` avant lui), plus la colonne calculée
# `reel_saisissable` de la migration 52 — avec
# les jetons réels des deux profils, et il porte sur les deux propriétés qu'aucun modèle ne donne :
#
#   1. LA LIGNE D'UN BUDGET CLÔTURÉ EST BIEN LÀ. C'est ce que la Definition of Done de `CRM-086`
#      exige, et c'est ce que ce seed vient d'ajouter. Si elle disparaissait — un `closed_at is null`
#      posé par erreur dans la lecture de l'onglet —, l'onglet perdrait sa raison d'être sans qu'un
#      seul test unitaire ne s'en aperçoive.
#
#   2. LE DROIT D'ÉCRITURE EST RENDU PAR LA BASE, ET IL DIFFÈRE SELON L'APPELANT. Le business
#      developer écrit ces affaires et reçoit « true » ; la lectrice reçoit « false » sur la seule
#      ligne qu'elle lit. Une fonction posée par erreur en `SECURITY DEFINER` rendrait « true » aux
#      deux — c'est le seul défaut que la migration 52 peut introduire, et il se voit ici.
A_SAISIR_SELECT='id,created_at,reel_saisissable,budgets!inner(name,closed_at,stale_after_days)'

a_saisir_bizdev=$(curl -s -G "$API/rest/v1/card_costs" \
	--data-urlencode "select=$A_SAISIR_SELECT" --data-urlencode 'settled_at=is.null' \
	-H "apikey: $ANON_KEY" -H "Authorization: Bearer $JETON_BIZDEV")

nb_bizdev=$(printf '%s' "$a_saisir_bizdev" | jq -r 'length')
[ "${nb_bizdev:-0}" -eq 4 ] || die "l'onglet « À saisir » doit rendre QUATRE lignes NON SOLDÉES au
        business developer — « Publicité », « Production » (un réel saisi, ligne ouverte), « Prospection
        terrain » et « Impression plaquettes », les deux du milieu-fin sur le budget CLÔTURÉ « Salon du web
        2025 » ; « Achat d'espace », soldée, n'y est plus (docs/SPEC-costs.md §4.8, §2.3 bis) —, mais l'API
        lui en rend « ${nb_bizdev:-0} »."

clos_present=$(printf '%s' "$a_saisir_bizdev" \
	| jq -r '[.[] | select(.budgets.closed_at != null)] | length')
[ "${clos_present:-0}" -eq 2 ] || die "l'onglet « À saisir » doit lister la ligne d'un budget
        CLÔTURÉ : « c'est précisément après la clôture que les factures arrivent, et les exclure
        viderait l'onglet de son usage » (docs/SPEC-costs.md §4.8). Il en liste « ${clos_present:-0} »."

non_saisissables=$(printf '%s' "$a_saisir_bizdev" \
	| jq -r '[.[] | select(.reel_saisissable != true)] | length')
[ "${non_saisissables:-0}" -eq 0 ] || die "le business developer ÉCRIT ces trois affaires : la
        colonne calculée « reel_saisissable » de la migration 52 doit rendre « true » sur chacune
        (docs/SPEC-costs.md §4.8.1). Elle rend autre chose sur « ${non_saisissables:-0} » d'entre
        elles."

a_saisir_viewer=$(curl -s -G "$API/rest/v1/card_costs" \
	--data-urlencode "select=$A_SAISIR_SELECT" --data-urlencode 'settled_at=is.null' \
	-H "apikey: $ANON_KEY" -H "Authorization: Bearer $JETON_VIEWER")

saisissables_viewer=$(printf '%s' "$a_saisir_viewer" \
	| jq -r '[.[] | select(.reel_saisissable == true)] | length')
[ "${saisissables_viewer:-0}" -eq 0 ] || die "la lectrice n'écrit AUCUNE affaire : « reel_saisissable »
        doit rendre « false » sur toutes les lignes qu'elle lit (docs/SPEC-costs.md §4.8.1). Elle en
        obtient « ${saisissables_viewer:-0} » à « true », ce qui signifie que
        « public.reel_saisissable » a été posée en SECURITY DEFINER et répond pour le propriétaire de
        la fonction au lieu de l'appelant — l'onglet rendrait alors des champs de saisie dont chaque
        envoi serait refusé (docs/PROD_MIGRATIONS.md §3, migration 52)."

lignes_viewer=$(printf '%s' "$a_saisir_viewer" | jq -r 'length')
[ "${lignes_viewer:-0}" -ge 1 ] || die "la lectrice doit LIRE au moins une ligne en attente, sans
        quoi le contrôle ci-dessus serait satisfait par une réponse vide et ne prouverait rien de la
        colonne calculée."

# LES TROIS ÉTATS DU SEUIL D'ANCIENNETÉ, VÉRIFIÉS SUR LA RÉPONSE RÉELLE DE L'API — §2.1 bis.
# Le contrôle est écrit ici plutôt que laissé à une preuve d'interface parce que ce qu'il garde est
# le CONTRAT DU JEU DE DONNÉES : si un jour les trois états ne sont plus portés, l'onglet
# continuera de s'afficher sans erreur et la variante de danger cessera simplement d'être
# démontrable. C'est exactement ce qui a manqué pendant les neuf jours d'INC-183.
etats_seuil=$(printf '%s' "$a_saisir_bizdev" | jq -r '
	[ .[]
	  | { seuil: .budgets.stale_after_days,
	      jours: (((now - (.created_at
	                       | sub("\\.[0-9]+"; "")
	                       | sub("\\+00:00$"; "Z")
	                       | fromdateiso8601)) / 86400) | floor) }
	  | if .seuil == null then "sans-seuil"
	    elif .jours > .seuil then "en-retard"
	    else "dans-les-temps" end ]
	| unique | join(",")')
[ "$etats_seuil" = 'dans-les-temps,en-retard,sans-seuil' ] || die "le jeu de démonstration doit
        porter les TROIS états du seuil d'ancienneté — une ligne en retard, une dans les temps, une
        sur un budget sans seuil (docs/SPEC-costs.md §2.1 bis). Sans les trois, « aucun seuil » et
        « seuil non franchi » rendent la même chose à l'écran et une régression qui les confondrait
        passerait inaperçue. L'API rend « ${etats_seuil:-aucun} »."

info "Vérifié avec les jetons réels : 0 ligne pour la lectrice sur une affaire qu'elle LIT,
      400/23514 à l'insertion sur un budget clos, 201 à la saisie d'un réel sur ce même budget,
      4 lignes non soldées pour le bizdev dont 2 sur un budget clos, « reel_saisissable » vrai
      pour lui et faux pour la lectrice, et les TROIS états du seuil d'ancienneté présents"

info "Budgets : ${#BUDGETS_SEED[@]} dont 1 récurrent à ${#OCCURRENCES_SEED[@]} occurrences, 1 clôturé,
      1 fermé à la lectrice et 1 en CHF — docs/SPEC-costs.md §2 et §4.7"

# --- 8 sexdecies. Modèles d'email de démonstration — docs/SPEC-modeles-emails.md §2.8, CRM-063 ---
# @spec CRM-063 (docs/BACKLOG.md) — modèles d'emails, tranche 1
# @spec docs/SPEC-modeles-emails.md §2.4 (les douze variables), §2.8 (le jeu de démonstration)
# @spec docs/SCHEMA.md §7 (`mail_templates`)
#
# DEUX MODÈLES, ET DEUX SUFFISENT PARCE QU'ILS SONT DIFFÉRENTS PAR CONSTRUCTION (§2.8).
#
#   * « Relance sans réponse » porte des variables dans l'OBJET **et** dans le corps, dont une
#     variable pouvant être NULLE — `{{card.amount}}`. C'est le cas que le rendu de la tranche 2
#     devra trancher : ce qu'un trou dont la source est vide devient.
#
#   * « Prise de contact » porte des variables UNIQUEMENT dans le corps, son objet étant un texte
#     fixe. Sans ce second cas, aucune preuve ne distinguerait « les deux colonnes sont examinées »
#     de « la première l'est » : une contrainte posée sur le seul `subject` passerait le premier
#     modèle et tous les contrôles.
#
# LES DEUX SONT CRÉÉS PAR L'API REST AVEC LE JETON RÉEL DE L'ADMINISTRATRICE, jamais par un INSERT
# direct ni par la clé de service : `CLAUDE.md` §8 exige que les données de démonstration empruntent
# le chemin du produit, et ce chemin-ci EXERCE au passage la politique d'insertion du §2.6 — un seed
# qui passerait par `service_role` serait vert même si la politique était cassée.

MODELES_MAIL=(
	"7e11a7e0-0000-4000-8000-000000000001|Relance sans réponse|Où en est {{card.title}} ?|Bonjour {{contact.full_name}},\n\nje me permets de revenir vers vous au sujet de {{card.title}} ({{card.amount}} {{card.currency}}), actuellement à l'étape « {{card.step}} ».\n\nAvez-vous pu avancer de votre côté ?\n\nBien à vous,\n{{identity.from_name}}"
	"7e11a7e0-0000-4000-8000-000000000002|Prise de contact|Prise de contact|Bonjour {{contact.full_name}},\n\nnous accompagnons {{contact.organization}} sur des sujets proches de {{card.channel}}.\n\nSeriez-vous disponible pour en échanger ?\n\nBien à vous,\n{{identity.from_name}}\n{{identity.from_address}}"
)

for entree in "${MODELES_MAIL[@]}"; do
	IFS='|' read -r mt_id mt_nom mt_objet mt_corps <<< "$entree"

	# `created_by` est posé EXPLICITEMENT sur l'administratrice : la colonne est une trace, aucune
	# politique ne la lit (§2.7 point 14), et un écran qui rendrait « créé par » sur une colonne
	# toujours nulle ne démontrerait rien.
	charge=$(jq -nc --arg id "$mt_id" --arg ws "$WS_ID" --arg n "$mt_nom" \
	                --arg o "$mt_objet" --arg c "$mt_corps" --arg par '5eed0000-0000-4000-8000-000000000011' \
	     '{id: $id, workspace_id: $ws, name: $n, subject: $o, created_by: $par,
	       body_text: ($c | gsub("\\\\n"; "\n"))}')

	code=$(api_admin POST /rest/v1/mail_templates \
		-H 'Prefer: return=representation,resolution=merge-duplicates' \
		-d "$charge")
	attendu "$code" "création du modèle d'email « $mt_nom »" 200 201
done

# GARDE DE CONVERGENCE, comme celle des identités sortantes : un rejeu ne doit RIEN dupliquer.
# `resolution=merge-duplicates` s'appuie sur la clé primaire, et les identifiants sont stables.
# `CRM-112` T8 (docs/SPEC-seed.md §38) : la section « 8 tertricies » pose un troisième modèle, qui cite un champ de
# l'affaire et ne peut donc naître qu'après lui ; la garde compte les seuls modèles de CETTE section, par leur identifiant.
ids_modeles_mail=$(printf '%s\n' "${MODELES_MAIL[@]}" | cut -d'|' -f1 | paste -sd, -)
modeles_mail=$(curl -s "$API/rest/v1/mail_templates?select=id&id=in.($ids_modeles_mail)" \
	-H "apikey: $SERVICE_ROLE_KEY" -H "Authorization: Bearer $SERVICE_ROLE_KEY" | jq -r 'length')
[ "$modeles_mail" = "${#MODELES_MAIL[@]}" ] || die "modèles d'email : $modeles_mail lignes au lieu
        de ${#MODELES_MAIL[@]} — le rejeu a dupliqué, ou une écriture a été refusée."

# LE JEU EST VÉRIFIÉ SUR CE QU'IL DOIT DÉMONTRER, et non sur son seul compte : le premier modèle
# porte des variables dans les DEUX colonnes, le second dans le corps SEUL. Un jeu qui perdrait
# cette différence laisserait passer une contrainte posée sur une seule colonne.
objet_avec_variable=$(curl -s "$API/rest/v1/mail_templates?select=subject&id=eq.7e11a7e0-0000-4000-8000-000000000001" \
	-H "apikey: $SERVICE_ROLE_KEY" -H "Authorization: Bearer $SERVICE_ROLE_KEY" | jq -r '.[0].subject')
case "$objet_avec_variable" in
	*'{{'*) : ;;
	*) die "« Relance sans réponse » doit porter une variable dans son OBJET (docs/SPEC-modeles-emails.md
        §2.8) : sans elle, aucune preuve ne distingue les deux colonnes validées." ;;
esac

objet_fixe=$(curl -s "$API/rest/v1/mail_templates?select=subject&id=eq.7e11a7e0-0000-4000-8000-000000000002" \
	-H "apikey: $SERVICE_ROLE_KEY" -H "Authorization: Bearer $SERVICE_ROLE_KEY" | jq -r '.[0].subject')
case "$objet_fixe" in
	*'{{'*) die "« Prise de contact » doit porter un objet FIXE (docs/SPEC-modeles-emails.md §2.8) :
        c'est le seul cas qui prouve qu'un modèle sans variable dans l'objet est légitime." ;;
	*) : ;;
esac

info "Modèles d'email : $modeles_mail — variables dans l'objet ET le corps pour l'un, dans le corps
      seul pour l'autre — CRM-063, docs/SPEC-modeles-emails.md §2.8"

# --- 8 septdecies. Séquence de relance de démonstration — docs/SPEC-modeles-emails.md §11.9 ------
# @spec CRM-063 (docs/BACKLOG.md) — modèles d'emails, tranche 4, sous-tranche 4a
# @spec docs/SPEC-modeles-emails.md §11.4 (le délai est compté depuis le palier précédent),
#       §11.9 (le jeu de démonstration et ses deux gardes)
# @spec docs/SCHEMA.md §7 (`mail_sequences`, `mail_sequence_steps`)
#
# UNE SÉQUENCE, « Relance en trois temps », ET TROIS PALIERS. Trois sont NÉCESSAIRES, et deux ne
# suffiraient pas (§11.9) :
#
#   * le palier 3 RÉEMPLOIE le modèle du palier 1 : c'est le seul jeu qui démontre qu'un modèle
#     sert plusieurs paliers, et qu'aucune unicité n'est posée sur `template_id` ;
#   * les trois délais sont DISTINCTS et croissants : un jeu à délais égaux laisserait passer une
#     contrainte qui les confondrait ;
#   * trois positions donnent un ÉCHANGE à prouver, que deux paliers rendraient indiscernable
#     d'une permutation triviale.
#
# LES DÉLAIS SONT COMPTÉS DEPUIS LE PALIER PRÉCÉDENT (§11.4), et le premier depuis l'armement :
# 3, puis 7, puis 14 — soit J+3, J+10 et J+24 en absolu. Le décalage absolu reste DÉRIVABLE, c'est
# la somme des délais des paliers de position inférieure ou égale ; l'inverse n'est pas vrai.
#
# CRÉÉES PAR L'API REST AVEC LE JETON RÉEL DE L'ADMINISTRATRICE, jamais par un INSERT direct ni par
# la clé de service : `CLAUDE.md` §8 exige que les données de démonstration empruntent le chemin du
# produit, et ce chemin-ci EXERCE au passage les politiques d'insertion du §11.7 — un seed qui
# passerait par `service_role` serait vert même si elles étaient cassées.

SEQ_ID='5e900000-0000-4000-8000-000000000001'
MODELE_RELANCE='7e11a7e0-0000-4000-8000-000000000001'
MODELE_CONTACT='7e11a7e0-0000-4000-8000-000000000002'

charge=$(jq -nc --arg id "$SEQ_ID" --arg ws "$WS_ID" \
                --arg par '5eed0000-0000-4000-8000-000000000011' \
     '{id: $id, workspace_id: $ws, name: "Relance en trois temps", created_by: $par}')
code=$(api_admin POST /rest/v1/mail_sequences \
	-H 'Prefer: return=representation,resolution=merge-duplicates' \
	-d "$charge")
attendu "$code" "création de la séquence « Relance en trois temps »" 200 201

# position|délai|modèle — le palier 3 réemploie DÉLIBÉRÉMENT le modèle du palier 1.
PALIERS_MAIL=(
	"5e900000-0000-4000-8000-0000000000a1|1|3|$MODELE_RELANCE"
	"5e900000-0000-4000-8000-0000000000a2|2|7|$MODELE_CONTACT"
	"5e900000-0000-4000-8000-0000000000a3|3|14|$MODELE_RELANCE"
)

for entree in "${PALIERS_MAIL[@]}"; do
	IFS='|' read -r pa_id pa_pos pa_delai pa_modele <<< "$entree"
	charge=$(jq -nc --arg id "$pa_id" --arg ws "$WS_ID" --arg seq "$SEQ_ID" \
	                --argjson pos "$pa_pos" --argjson delai "$pa_delai" --arg tpl "$pa_modele" \
	     '{id: $id, workspace_id: $ws, sequence_id: $seq, position: $pos,
	       delai_jours: $delai, template_id: $tpl}')
	code=$(api_admin POST /rest/v1/mail_sequence_steps \
		-H 'Prefer: return=representation,resolution=merge-duplicates' \
		-d "$charge")
	attendu "$code" "création du palier $pa_pos de « Relance en trois temps »" 200 201
done

# PREMIÈRE GARDE — LA CONVERGENCE. Un rejeu ne doit RIEN dupliquer.
# `resolution=merge-duplicates` s'appuie sur la clé primaire, et les identifiants sont stables.
sequences_mail=$(curl -s "$API/rest/v1/mail_sequences?select=id" \
	-H "apikey: $SERVICE_ROLE_KEY" -H "Authorization: Bearer $SERVICE_ROLE_KEY" | jq -r 'length')
[ "$sequences_mail" = "1" ] || die "séquences de relance : $sequences_mail lignes au lieu de 1 —
        le rejeu a dupliqué, ou une écriture a été refusée."

paliers_mail=$(curl -s "$API/rest/v1/mail_sequence_steps?select=id" \
	-H "apikey: $SERVICE_ROLE_KEY" -H "Authorization: Bearer $SERVICE_ROLE_KEY" | jq -r 'length')
[ "$paliers_mail" = "${#PALIERS_MAIL[@]}" ] || die "paliers de séquence : $paliers_mail lignes au
        lieu de ${#PALIERS_MAIL[@]} — le rejeu a dupliqué, ou une écriture a été refusée."

# SECONDE GARDE — CE QUE LE JEU DOIT DÉMONTRER, et non son seul compte. Le palier 3 réemploie le
# modèle du palier 1 ; un jeu qui perdrait cette égalité ne prouverait plus qu'un modèle sert
# PLUSIEURS paliers, et une unicité posée par erreur sur `template_id` passerait inaperçue.
modele_p1=$(curl -s "$API/rest/v1/mail_sequence_steps?select=template_id&sequence_id=eq.$SEQ_ID&position=eq.1" \
	-H "apikey: $SERVICE_ROLE_KEY" -H "Authorization: Bearer $SERVICE_ROLE_KEY" | jq -r '.[0].template_id')
modele_p3=$(curl -s "$API/rest/v1/mail_sequence_steps?select=template_id&sequence_id=eq.$SEQ_ID&position=eq.3" \
	-H "apikey: $SERVICE_ROLE_KEY" -H "Authorization: Bearer $SERVICE_ROLE_KEY" | jq -r '.[0].template_id')
[ "$modele_p1" = "$modele_p3" ] || die "les paliers 1 et 3 de « Relance en trois temps » doivent
        porter le MÊME modèle (docs/SPEC-modeles-emails.md §11.9) : sans cette égalité, aucune
        preuve ne démontre qu'un modèle sert plusieurs paliers."

info "Séquence de relance : $sequences_mail — $paliers_mail paliers à J+3, J+10 et J+24, le
      troisième réemployant le modèle du premier — CRM-063, docs/SPEC-modeles-emails.md §11.9"

# TROISIÈME GARDE — LE SEED N'ARME AUCUNE INSCRIPTION, et ce n'est PAS un oubli
# (`docs/SPEC-modeles-emails.md` §12.12, sous-tranche 4b).
#
# Une inscription armée sur le jeu de démonstration serait exécutée par
# `app.executer_sequences_relance()` dès le premier passage — DIX SECONDES après le démarrage de la
# pile, par la cadence d'amorçage du §12.9 —, et des messages de relance partiraient RÉELLEMENT chez
# les adresses du seed. C'est la pollution que la décision 516 a payée pour apprendre : une ligne de
# file laissée derrière, `mail-sync` qui expédie vraiment, et six scénarios d'interface rouges pour
# une raison sans rapport avec leur objet.
#
# Le jeu de démonstration doit MONTRER, pas EXPÉDIER. L'armement est exercé par les preuves —
# `e2e/api/armement-sequences.spec.ts` —, qui arment, mesurent et referment dans un `finally`.
#
# Cette garde attrape DEUX choses : un seed qui armerait par mégarde, et une preuve qui aurait
# oublié de refermer ce qu'elle a armé.
inscriptions_actives=$(curl -s "$API/rest/v1/card_sequence_enrollments?select=id&status=eq.active" \
	-H "apikey: $SERVICE_ROLE_KEY" -H "Authorization: Bearer $SERVICE_ROLE_KEY" | jq -r 'length')
[ "$inscriptions_actives" = "0" ] || die "inscriptions de séquence ACTIVES : $inscriptions_actives au
        lieu de 0 — le seed n'en arme aucune (docs/SPEC-modeles-emails.md §12.12), et une preuve a
        laissé la sienne ouverte. Le job la ferait partir au prochain démarrage de la pile."

info "Aucune inscription de séquence armée : le jeu de démonstration MONTRE une cadence, il ne
      l'EXPÉDIE pas — CRM-063, docs/SPEC-modeles-emails.md §12.12"

# --- 8 octodecies. Une suggestion de l'assistant IA, en revue — CRM-097 T2, docs/SPEC-ia.md §12.8 ------
#
# PAR LE VRAI CHEMIN, ET LE SEUL QUI SOIT DÉTERMINISTE (`CLAUDE.md` §8) : l'administratrice demande à la fonction
# `ia`, qui écrit la suggestion avec son jeton et la révision du modèle avec la clé de service ; les défauts sont
# calculés par la base. Le modèle est le SIMULATEUR — l'en-tête `x-ai-simulator` n'est honoré qu'en développement,
# où `IA_SIMULATEUR_HOST` est posée. Le seed le VÉRIFIE avant d'écrire : le scénario `cle_refusee` ne se lit que
# par le simulateur ; sans lui, l'en-tête serait ignoré et le seed appellerait le vrai serveur, lent et non
# déterministe — il s'arrête plutôt.
#
# CONVERGENT : une suggestion EN REVUE portant cette demande existe déjà, rien n'est écrit. Une suggestion acceptée
# ou abandonnée à la main ne compte pas — l'écran doit s'ouvrir avec une suggestion à relire.
echo
say "8 octodecies. Suggestion de l'assistant IA"

DEMANDE_IA_SEED="Un cycle pour une agence web : prise de contact, maquette et devis, puis gagné ou perdu. Un budget en euros, exigé pour signer, et le type de site."
demande_ia_uri=$(jq -rn --arg d "$DEMANDE_IA_SEED" '$d | @uri')
code=$(api GET "/rest/v1/ai_suggestions?select=id&workspace_id=eq.$WS_ID&status=eq.in_review&request=eq.$demande_ia_uri")
attendu "$code" "lecture de la suggestion de démonstration" 200
if [ "$(jq -r 'length' "$CORPS")" != "0" ]; then
	info "Suggestion de l'IA en revue : déjà présente — rien à écrire"
else
	etat_simule=$(curl -s "$API/functions/v1/ai/status" -H "apikey: $ANON_KEY" -H 'x-ai-simulator: key_rejected' | jq -r '.reason // empty')
	[ "$etat_simule" = "key_rejected" ] || die "le simulateur de l'assistant IA ne répond pas (raison lue : « $etat_simule ») :
        sans lui, la suggestion de démonstration appellerait le vrai serveur — docs/SPEC-ia.md §11.6."
	flux_ia=$(curl -s -N -X POST "$API/functions/v1/ai/suggestions" \
		-H "apikey: $ANON_KEY" -H "Authorization: Bearer $JETON_ADMIN" \
		-H 'Content-Type: application/json' -H 'x-ai-simulator: valid' \
		-d "$(jq -n --arg w "$WS_ID" --arg d "$DEMANDE_IA_SEED" '{workspace_id: $w, scope: "workflow", request: $d}')")
	issue_ia=$(printf '%s\n' "$flux_ia" | tail -n 1)
	[ "$(printf '%s' "$issue_ia" | jq -r '.outcome // empty')" = "revision" ] || die "la suggestion de démonstration n'a pas reçu de
        révision : $(printf '%s' "$flux_ia" | head -c 300)"
	info "Suggestion de l'IA créée par la vraie fonction et le simulateur — $(printf '%s' "$issue_ia" | jq -r '.defects') défaut(s)"
fi

# --- 8 novodecies. Une suggestion qui fait évoluer le workflow par défaut — CRM-097 T3, docs/SPEC-seed.md §16 bis ---
#
# Le chemin de 8 octodecies, la portée `etapes` et le workflow par défaut en plus : le scénario `modification` du
# simulateur relit la composition vivante que la fonction lui envoie, retire la relance et ajoute « qualification-ia ».
# La relance portant des affaires, la base relève `remapping_required` — le défaut qui rend visible le bloc « Où vont
# les affaires des étapes retirées ». JAMAIS ACCEPTÉE PAR UNE PREUVE : elle retirerait la relance du workflow que
# toutes les autres lisent. CONVERGENT sur la demande et le workflow, comme 8 octodecies.
echo
say "8 novodecies. Suggestion qui fait évoluer le workflow par défaut"

DEMANDE_IA_MODIF="Remplacer la relance par une qualification des besoins, sans perdre les affaires en cours."
demande_modif_uri=$(jq -rn --arg d "$DEMANDE_IA_MODIF" '$d | @uri')
code=$(api GET "/rest/v1/ai_suggestions?select=id&workspace_id=eq.$WS_ID&workflow_id=eq.$WF_ID&status=eq.in_review&request=eq.$demande_modif_uri")
attendu "$code" "lecture de la suggestion de modification de démonstration" 200
if [ "$(jq -r 'length' "$CORPS")" != "0" ]; then
	info "Suggestion de modification en revue : déjà présente — rien à écrire"
else
	etat_simule=$(curl -s "$API/functions/v1/ai/status" -H "apikey: $ANON_KEY" -H 'x-ai-simulator: key_rejected' | jq -r '.reason // empty')
	[ "$etat_simule" = "key_rejected" ] || die "le simulateur de l'assistant IA ne répond pas (raison lue : « $etat_simule ») —
        docs/SPEC-ia.md §11.6."
	flux_modif=$(curl -s -N -X POST "$API/functions/v1/ai/suggestions" \
		-H "apikey: $ANON_KEY" -H "Authorization: Bearer $JETON_ADMIN" \
		-H 'Content-Type: application/json' -H 'x-ai-simulator: modification' \
		-d "$(jq -n --arg w "$WS_ID" --arg wf "$WF_ID" --arg d "$DEMANDE_IA_MODIF" \
			'{workspace_id: $w, scope: "steps", workflow_id: $wf, request: $d}')")
	issue_modif=$(printf '%s\n' "$flux_modif" | tail -n 1)
	[ "$(printf '%s' "$issue_modif" | jq -r '.outcome // empty')" = "revision" ] || die "la suggestion de modification de
        démonstration n'a pas reçu de révision : $(printf '%s' "$flux_modif" | head -c 300)"
	# Le défaut attendu, relu : sans lui, le bloc des affaires ne serait pas montré, et le jeu mentirait sur §16 bis.
	id_modif=$(printf '%s\n' "$flux_modif" | head -n 1 | jq -r '.suggestion_id')
	code=$(api GET "/rest/v1/ai_suggestion_revisions?select=defects&suggestion_id=eq.$id_modif&order=number.desc&limit=1")
	attendu "$code" "lecture de la révision de modification" 200
	[ "$(jq -r '[.[0].defects[] | select(.code == "remapping_required")] | length' "$CORPS")" = "1" ] || die "la suggestion de
        modification ne porte pas le défaut remapping_required attendu : $(head -c 300 "$CORPS")"
	info "Suggestion de modification créée par la vraie fonction et le simulateur — $(printf '%s' "$issue_modif" | jq -r '.defects') défaut(s)"
fi

# --- 8 novodecies bis. Une suggestion sur le catalogue du seed — CRM-113 T3, docs/SPEC-seed.md §16 ter ----------------
#
# Le chemin de 8 octodecies, avec le scénario `catalogue` du simulateur : l'étape « prospection » du catalogue sous le
# nom « Premier contact », le nœud « negociation » redéclaré, un champ `montant`. La base relève exactement deux
# défauts, `node_already_in_catalog` et `native_field` — relus ici, sans quoi l'écran ne montrerait ni « Utiliser le
# nœud du catalogue » qui garde le nom, ni le défaut d'un champ natif. CONVERGENT sur la demande, comme 8 octodecies.
echo
say "8 novodecies bis. Suggestion sur le catalogue du seed"

DEMANDE_IA_CATALOGUE="Un cycle de vente accompagné : premier contact, discussion commerciale, puis livré ou perdu. Le montant et la source du contact."
demande_catalogue_uri=$(jq -rn --arg d "$DEMANDE_IA_CATALOGUE" '$d | @uri')
code=$(api GET "/rest/v1/ai_suggestions?select=id&workspace_id=eq.$WS_ID&status=eq.in_review&request=eq.$demande_catalogue_uri")
attendu "$code" "lecture de la suggestion sur le catalogue" 200
if [ "$(jq -r 'length' "$CORPS")" != "0" ]; then
	info "Suggestion sur le catalogue en revue : déjà présente — rien à écrire"
else
	etat_simule=$(curl -s "$API/functions/v1/ai/status" -H "apikey: $ANON_KEY" -H 'x-ai-simulator: key_rejected' | jq -r '.reason // empty')
	[ "$etat_simule" = "key_rejected" ] || die "le simulateur de l'assistant IA ne répond pas (raison lue : « $etat_simule ») —
        docs/SPEC-ia.md §11.6."
	flux_catalogue=$(curl -s -N -X POST "$API/functions/v1/ai/suggestions" \
		-H "apikey: $ANON_KEY" -H "Authorization: Bearer $JETON_ADMIN" \
		-H 'Content-Type: application/json' -H 'x-ai-simulator: catalog' \
		-d "$(jq -n --arg w "$WS_ID" --arg d "$DEMANDE_IA_CATALOGUE" '{workspace_id: $w, scope: "workflow", request: $d}')")
	issue_catalogue=$(printf '%s\n' "$flux_catalogue" | tail -n 1)
	[ "$(printf '%s' "$issue_catalogue" | jq -r '.outcome // empty')" = "revision" ] || die "la suggestion sur le catalogue n'a pas
        reçu de révision : $(printf '%s' "$flux_catalogue" | head -c 300)"
	id_catalogue=$(printf '%s\n' "$flux_catalogue" | head -n 1 | jq -r '.suggestion_id')
	code=$(api GET "/rest/v1/ai_suggestion_revisions?select=defects&suggestion_id=eq.$id_catalogue&order=number.desc&limit=1")
	attendu "$code" "lecture de la révision sur le catalogue" 200
	[ "$(jq -r '[.[0].defects[].code] | join(",")' "$CORPS")" = "node_already_in_catalog,native_field" ] || die "la suggestion sur
        le catalogue ne porte pas les deux défauts attendus : $(head -c 300 "$CORPS")"
	info "Suggestion sur le catalogue créée par la vraie fonction et le simulateur — 2 défauts, node_already_in_catalog et native_field"
fi

# --- 8 vicies. Temps et coût du personnel — CRM-098, docs/SPEC-seed.md §17 ------------------------------------------
#
# Les versions de coût sont créées par l'ADMINISTRATRICE, avec son jeton réel ; le temps de chacun par CHAQUE PROFIL,
# avec le sien — la route, la RLS, le plafond et l'auteur sont ceux de l'application (CLAUDE.md §8). Les dates suivent
# le calendrier : les quatre dernières semaines, jours ouvrés avant aujourd'hui. Trois états de coût : Camille et Driss
# ont une version en vigueur, Driss une augmentation PROGRAMMÉE dans trente jours, Farida aucune — son temps est
# « non valorisé ». Une journée de Driss est saisie en heures, sur cinq cibles. CONVERGENT : rien n'est réécrit si
# l'espace porte déjà du temps ; une version n'est créée que pour qui n'en a aucune.
echo
say "8 vicies. Temps et coût du personnel"

api_jeton() { # $1 = jeton, $2 = méthode, $3 = chemin, puis les options de curl
	local jeton=$1 method=$2 chemin=$3
	shift 3
	curl -s -o "$CORPS" -w '%{http_code}' -X "$method" "$API$chemin" \
		-H "apikey: $ANON_KEY" -H "Authorization: Bearer $jeton" \
		-H 'Content-Type: application/json' "$@"
}

# Des jetons FRAIS : le jeton interne vit 300 s, et ceux des sections précédentes peuvent avoir expiré.
JETON_ADMIN_TEMPS=$(sso_jeton_interne "$API" "$ANON_KEY" 'admin@p2enjoy.test' || true)
JETON_BIZDEV_TEMPS=$(sso_jeton_interne "$API" "$ANON_KEY" 'bizdev@p2enjoy.test' || true)
JETON_VIEWER_TEMPS=$(sso_jeton_interne "$API" "$ANON_KEY" 'viewer@p2enjoy.test' || true)
[ -n "$JETON_ADMIN_TEMPS" ] && [ -n "$JETON_BIZDEV_TEMPS" ] && [ -n "$JETON_VIEWER_TEMPS" ] || die "connexion d'un compte
        seedé impossible : le temps de démonstration ne peut pas être saisi par la véritable route."
CAMILLE_ID=5eed0000-0000-4000-8000-000000000011
DRISS_ID=5eed0000-0000-4000-8000-000000000012
FARIDA_ID=5eed0000-0000-4000-8000-000000000013
AUJOURDHUI=$(date +%F)
EFFET_INITIAL=$(date -d "$AUJOURDHUI -120 days" +%F)
EFFET_PROGRAMME=$(date -d "$AUJOURDHUI +30 days" +%F)

for version in "$CAMILLE_ID|140.00|$EFFET_INITIAL" "$DRISS_ID|120.00|$EFFET_INITIAL" "$DRISS_ID|135.00|$EFFET_PROGRAMME"; do
	IFS='|' read -r personne cout effet <<<"$version"
	code=$(api GET "/rest/v1/staff_costs?select=id&workspace_id=eq.$WS_ID&profile_id=eq.$personne&effective_on=eq.$effet")
	attendu "$code" "lecture d'une version de coût" 200
	[ "$(jq -r 'length' "$CORPS")" = "0" ] || continue
	# Une seule version initiale par personne : un rejeu un autre jour ne doit pas en créer une seconde.
	if [ "$effet" = "$EFFET_INITIAL" ]; then
		code=$(api GET "/rest/v1/staff_costs?select=id&workspace_id=eq.$WS_ID&profile_id=eq.$personne&effective_on=lte.$AUJOURDHUI")
		attendu "$code" "lecture des versions en vigueur" 200
		[ "$(jq -r 'length' "$CORPS")" = "0" ] || continue
	else
		code=$(api GET "/rest/v1/staff_costs?select=id&workspace_id=eq.$WS_ID&profile_id=eq.$personne&effective_on=gt.$AUJOURDHUI")
		attendu "$code" "lecture des versions programmées" 200
		[ "$(jq -r 'length' "$CORPS")" = "0" ] || continue
	fi
	code=$(api_jeton "$JETON_ADMIN_TEMPS" POST /rest/v1/staff_costs \
		-d "$(jq -nc --arg w "$WS_ID" --arg p "$personne" --arg d "$effet" --argjson c "$cout" \
			'{workspace_id: $w, profile_id: $p, effective_on: $d, day_quarter_cost: $c}')")
	attendu "$code" "version de coût de démonstration" 201
done

code=$(api GET "/rest/v1/time_entries?select=id&workspace_id=eq.$WS_ID&limit=1")
attendu "$code" "lecture du temps de démonstration" 200
if [ "$(jq -r 'length' "$CORPS")" != "0" ]; then
	info "Temps de démonstration : déjà présent — rien à écrire"
else
	lundi=$(date -d "$AUJOURDHUI -$(( $(date -d "$AUJOURDHUI" +%u) - 1 )) days" +%F)
	cible() { # $1 = jour, $2 = minutes, $3 = genre (track|channel|card), $4 = identifiant
		jq -nc --arg w "$WS_ID" --arg j "$1" --argjson m "$2" --arg g "$3" --arg i "$4" \
			'{workspace_id: $w, worked_on: $j, minutes: $m, track_id: (if $g == "track" then $i else null end),
			  channel_id: (if $g == "channel" then $i else null end), card_id: (if $g == "card" then $i else null end)}'
	}
	DRISS_LIGNES=() FARIDA_LIGNES=() CAMILLE_LIGNES=()
	JOUR_EN_HEURES=$(date -d "$lundi -12 days" +%F) # le mercredi d'il y a deux semaines
	for semaine in 0 1 2 3; do
		for decalage in 0 1 2 3 4; do
			jour=$(date -d "$lundi -$(( semaine * 7 )) days +$decalage days" +%F)
			[[ "$jour" < "$AUJOURDHUI" ]] || continue
			if [ "$jour" = "$JOUR_EN_HEURES" ]; then
				# Plus de quatre cibles dans la journée : la case « En heures » (décision 621, point 9).
				DRISS_LIGNES+=("$(cible "$jour" 90 card 5eed0000-0000-4000-8000-0000000000c4)"
					"$(cible "$jour" 90 channel 5eed0000-0000-4000-8000-000000000034)"
					"$(cible "$jour" 90 channel 5eed0000-0000-4000-8000-000000000035)"
					"$(cible "$jour" 90 track 5eed0000-0000-4000-8000-000000000021)"
					"$(cible "$jour" 60 track 5eed0000-0000-4000-8000-000000000022)")
			else
				DRISS_LIGNES+=("$(cible "$jour" 210 card 5eed0000-0000-4000-8000-0000000000c4)"
					"$(cible "$jour" 105 channel 5eed0000-0000-4000-8000-000000000035)"
					"$(cible "$jour" 105 track 5eed0000-0000-4000-8000-000000000021)")
			fi
			if [ "$semaine" -le 1 ]; then
				FARIDA_LIGNES+=("$(cible "$jour" 210 channel 5eed0000-0000-4000-8000-000000000031)"
					"$(cible "$jour" 105 card 5eed0000-0000-4000-8000-0000000000cb)")
			fi
			if [ "$decalage" = "0" ] || [ "$decalage" = "3" ]; then
				CAMILLE_LIGNES+=("$(cible "$jour" 420 track 5eed0000-0000-4000-8000-000000000022)")
			fi
		done
	done
	for lot in "$JETON_BIZDEV_TEMPS|$DRISS_ID|DRISS_LIGNES" "$JETON_VIEWER_TEMPS|$FARIDA_ID|FARIDA_LIGNES" "$JETON_ADMIN_TEMPS|$CAMILLE_ID|CAMILLE_LIGNES"; do
		IFS='|' read -r jeton personne tableau <<<"$lot"
		declare -n lignes="$tableau"
		[ "${#lignes[@]}" -gt 0 ] || continue
		corps=$(printf '%s\n' "${lignes[@]}" | jq -sc --arg p "$personne" 'map(. + {profile_id: $p})')
		code=$(api_jeton "$jeton" POST /rest/v1/time_entries -d "$corps")
		attendu "$code" "temps de démonstration de $personne" 201
		unset -n lignes
	done
	info "Temps de démonstration : ${#DRISS_LIGNES[@]} saisies de Driss (dont une journée en heures), ${#FARIDA_LIGNES[@]} de Farida, ${#CAMILLE_LIGNES[@]} de Camille"
fi

# --- 8 unvicies. Le superadministrateur de la plateforme — CRM-101, docs/SPEC-seed.md §19 -------------------------
# @spec CRM-101 (docs/BACKLOG.md) — tranche T4 : le superadministrateur amorcé par une VRAIE connexion
#       (docs/SPEC-plateforme.md §3, §8 ; docs/SPEC-seed.md §19) ; décision 627
#
# Sabine Plateforme (`plateforme@`, `5eed…0018`) est le compte que l'overlay de développement liste dans
# `CRM_INITIAL_SUPERADMINS`. Sa première connexion admise l'amorce — la fonction `session` appelle
# `app.bootstrap_superadmin` avant l'admission —, crée son profil et inscrit l'amorçage au journal. Le seed ne pose
# AUCUNE ligne lui-même : il se connecte, et constate.
#
# AUCUN ESPACE DE DÉMONSTRATION N'EST CRÉÉ, et c'est délibéré : de nombreuses preuves tiennent pour acquis que le seed
# porte un unique espace (`CRM-005`) — la suite `0003`, les démontages de `premier-lancement` et `guide-flottant`, et
# l'espace « premier par ordre de nom » d'`objectifs`. La création d'un espace se démontre dans l'E2E de la
# plateforme, qui rend la base telle qu'il l'a trouvée.
#
# Convergence : la seconde connexion ne fait rien de plus — la table n'est plus vide, l'amorçage n'agit plus.
JETON_PLATEFORME=$(sso_jeton_interne "$API" "$ANON_KEY" 'plateforme@p2enjoy.test' || true)
if [ -z "$JETON_PLATEFORME" ]; then
	die "Sabine Plateforme ne se connecte pas : la plateforme ne peut pas être amorcée (docs/SPEC-seed.md §19)."
fi
EST_SUPERADMIN=$(curl -sS -X POST "$API/rest/v1/rpc/is_superadmin" \
	-H "apikey: $ANON_KEY" -H "Authorization: Bearer $JETON_PLATEFORME" -H 'Content-Type: application/json' -d '{}')
if [ "$EST_SUPERADMIN" != "true" ]; then
	die "Sabine Plateforme s'est connectée sans être superadministratrice (rendu : $EST_SUPERADMIN). Une autre adresse a-t-elle été amorcée avant elle ? Voir docs/SPEC-seed.md §19."
fi
info "Plateforme : Sabine Plateforme est superadministratrice, amorcée par sa connexion — CRM-101, docs/SPEC-seed.md §19"

# --- 8 duovicies. Les recettes et la rentabilité — CRM-108, docs/SPEC-seed.md §21 ------------------------------------
# @spec CRM-108 (docs/BACKLOG.md) — tranche T5 : des recettes de démonstration par la VRAIE API, sous le jeton de qui écrit
#       l'affaire (docs/SPEC-recettes.md §8 ; docs/SPEC-seed.md §21) ; décision 632
#
# Une affaire gagnée et rentable (…0cd), une affaire en cours déficitaire et partielle (…0c4), une ligne soldée à zéro
# (…0cc), une affaire en CHF (…0c7) ; …0cb paraît par le seul temps non valorisé de Farida (§17). Les réels sont datés
# dans les deux derniers mois, calculés à chaque exécution, pour qu'une période en retienne une partie.
#
# id | affaire | jeton (admin|bizdev) | nature | prévu | réels « montant@jours » séparés par des espaces | soldée
RECETTES_SEED=(
	"5eed0000-0000-4000-8000-0000000000f1|5eed0000-0000-4000-8000-0000000000cd|admin|Acompte 30 %|63000.00|63000.00@50|oui"
	"5eed0000-0000-4000-8000-0000000000f2|5eed0000-0000-4000-8000-0000000000cd|admin|Solde|147000.00|100000.00@10|"
	"5eed0000-0000-4000-8000-0000000000f3|5eed0000-0000-4000-8000-0000000000c4|bizdev|Lot 1 — conception|20000.00|4000.00@35|"
	"5eed0000-0000-4000-8000-0000000000f4|5eed0000-0000-4000-8000-0000000000c4|bizdev|Lot 2 — réalisation|52000.00||"
	"5eed0000-0000-4000-8000-0000000000f5|5eed0000-0000-4000-8000-0000000000cc|bizdev|Frais de mise en service|1500.00||oui"
	"5eed0000-0000-4000-8000-0000000000f6|5eed0000-0000-4000-8000-0000000000c7|admin|Convention|28000.00|14000.00@20|"
)

echo
say "8 duovicies. Recettes et rentabilité"

# Des jetons FRAIS, comme au §8 vicies : le jeton interne vit 300 s.
JETON_ADMIN_RECETTES=$(sso_jeton_interne "$API" "$ANON_KEY" 'admin@p2enjoy.test' || true)
JETON_BIZDEV_RECETTES=$(sso_jeton_interne "$API" "$ANON_KEY" 'bizdev@p2enjoy.test' || true)
[ -n "$JETON_ADMIN_RECETTES" ] && [ -n "$JETON_BIZDEV_RECETTES" ] || die "connexion de l'administratrice ou du business
        developer impossible : les recettes se créent sous leur jeton (docs/SPEC-seed.md §21.2)."

for ligne in "${RECETTES_SEED[@]}"; do
	IFS='|' read -r id card qui libelle prevu reels soldee <<< "$ligne"
	jeton=$JETON_ADMIN_RECETTES
	[ "$qui" = bizdev ] && jeton=$JETON_BIZDEV_RECETTES

	# L'upsert sur l'identifiant stable : un rejeu ne duplique pas la ligne (§21.3). Aucune recette réelle n'est
	# envoyée — la base la tient (docs/SPEC-recettes.md §2.3).
	code=$(api_jeton "$jeton" POST /rest/v1/card_revenues \
		-H 'Prefer: return=representation,resolution=merge-duplicates' \
		-d "$(jq -nc --arg id "$id" --arg card "$card" --arg l "$libelle" --argjson p "$prevu" \
			'{id: $id, card_id: $card, label: $l, estimated_amount: $p}')")
	attendu "$code" "ligne de recette « $libelle »" 200 201

	code=$(api_jeton "$jeton" GET "/rest/v1/card_revenue_actuals?select=id&card_revenue_id=eq.$id")
	attendu "$code" "lecture des recettes réelles de « $libelle »" 200
	poses='déjà présentes, non réécrites'
	[ "$(jq -r 'length' "$CORPS")" = "0" ] && poses='— aucune'
	if [ "$(jq -r 'length' "$CORPS")" = "0" ] && [ -n "$reels" ]; then
		poses="$reels"
		for reel in $reels; do
			montant=${reel%@*}
			jours=${reel#*@}
			code=$(api_jeton "$jeton" POST /rest/v1/card_revenue_actuals \
				-d "$(jq -nc --arg ligne "$id" --argjson m "$montant" --arg d "$(date -u -d "-${jours} days" '+%Y-%m-%d')" \
					'{card_revenue_id: $ligne, amount: $m, received_on: $d}')")
			attendu "$code" "recette réelle de « $libelle »" 201
		done
	fi
	if [ "$soldee" = "oui" ]; then
		code=$(api_jeton "$jeton" PATCH "/rest/v1/card_revenues?id=eq.$id&settled_at=is.null" \
			-d "$(jq -nc --arg maintenant "$(date -u '+%Y-%m-%dT%H:%M:%SZ')" '{settled_at: $maintenant}')")
		attendu "$code" "soldé de « $libelle »" 200 204
	fi
	printf '  %-26s prévu %10s   réels %s%s\n' "${libelle:0:26}" "$prevu" "$poses" "${soldee:+ — soldée}"
done

# LE CONSTAT, sous les jetons réels : l'administratrice lit la rentabilité des cinq affaires, le business developer en
# est refusé en 42501 (docs/SPEC-recettes.md §3, §5).
code=$(api_jeton "$JETON_ADMIN_RECETTES" POST /rest/v1/rpc/rentabilite_affaires -d '{}')
attendu "$code" "rentabilité lue par l'administratrice" 200
for card in 0cd 0c4 0cc 0c7 0cb; do
	[ "$(jq -r --arg c "5eed0000-0000-4000-8000-000000000$card" '[.[] | select(.card_id == $c)] | length' "$CORPS")" -ge 1 ] \
		|| die "la rentabilité ne rend pas l'affaire …$card (docs/SPEC-seed.md §21.1)."
done
code=$(api_jeton "$JETON_BIZDEV_RECETTES" POST /rest/v1/rpc/rentabilite_affaires -d '{}')
attendu "$code" "rentabilité refusée au business developer" 403

# LA MATRICE DU CONNECTEUR, par la vraie fonction et sous le jeton de la superadministratrice (§8 unvicies) : le
# business developer reçoit les quatre cases qui rendent les outils `recettes` visibles et le refus du rapport par le
# CRM démontrable (docs/SPEC-seed.md §21.4). `mcp_set_grants` REMPLACE la matrice de cet espace pour lui.
JETON_PLATEFORME_RECETTES=$(sso_jeton_interne "$API" "$ANON_KEY" 'plateforme@p2enjoy.test' || true)
[ -n "$JETON_PLATEFORME_RECETTES" ] || die "Sabine Plateforme ne se connecte pas : la matrice de démonstration ne peut
        pas être posée (docs/SPEC-seed.md §21.4)."
code=$(api_jeton "$JETON_PLATEFORME_RECETTES" POST /rest/v1/rpc/mcp_set_grants \
	-d "$(jq -nc --arg ws "$WS_ID" '{p_sub: "5eed0000-0000-4000-8000-000000000012", p_ws: $ws,
		p_grants: [["budgets","read"],["revenues","read"],["revenues","create"],["time","read"]]}')")
attendu "$code" "matrice du connecteur du business developer" 200 204
info "Recettes : ${#RECETTES_SEED[@]} lignes sur 4 affaires, dont 2 soldées (une à zéro) et 1 en CHF ; rentabilité lue
      par l'administratrice, refusée au business developer ; matrice du connecteur posée — docs/SPEC-seed.md §21"

# --- 8 tervicies. Le connecteur MCP : comptes, matrice et journal — CRM-103, docs/SPEC-seed.md §22 --------------------
# LES MATRICES, par la vraie fonction et sous le jeton de la superadministratrice : Farida n'en a AUCUNE — c'est le
# compte « en attente » —, Camille a `revenues:read` SEULE. `mcp_set_grants` à l'identique n'écrit ni ne
# journalise rien (§22.3). Celle de Driss est posée plus haut (§21.4) et n'est pas touchée.
JETON_PLATEFORME_CONNECTEUR=$(sso_jeton_interne "$API" "$ANON_KEY" 'plateforme@p2enjoy.test' || true)
[ -n "$JETON_PLATEFORME_CONNECTEUR" ] || die "Sabine Plateforme ne se connecte pas : les matrices du connecteur ne
        peuvent pas être posées (docs/SPEC-seed.md §22.2)."
for matrice in \
	'5eed0000-0000-4000-8000-000000000013|[]|de Farida (aucune)' \
	'5eed0000-0000-4000-8000-000000000011|[["revenues","read"]]|de Camille (revenues:read)'; do
	IFS='|' read -r sub droits libelle <<<"$matrice"
	code=$(api_jeton "$JETON_PLATEFORME_CONNECTEUR" POST /rest/v1/rpc/mcp_set_grants \
		-d "$(jq -nc --arg sub "$sub" --arg ws "$WS_ID" --argjson d "$droits" '{p_sub: $sub, p_ws: $ws, p_grants: $d}')")
	attendu "$code" "matrice du connecteur $libelle" 200 204
done

# LES COMPTES ET LE JOURNAL, par de VRAIES connexions OAuth et de vrais appels MCP (§22.2) : le parcours des preuves
# d'intégration, joué dans l'image du service `mcp`, sur le réseau Compose, `mcp/tests` monté en lecture seule. Le
# module constate lui-même le registre et s'arrête en nommant la cause.
RACINE_DEPOT=$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)
if ! sortie=$(compose_dev run --rm --no-deps -T -v "$RACINE_DEPOT/mcp/tests:/app/tests:ro" \
	-e CRM_MCP_URL=http://mcp:8080 mcp python -m tests.seed_connecteur 2>&1); then
	die "le seed du connecteur a échoué (docs/SPEC-seed.md §22) :
        $(printf '%s' "$sortie" | tail -n 5)"
fi
printf '%s\n' "$sortie" | sed 's/^/  /'
info "Connecteur : Farida en attente, Camille en lecture (recettes, rapport invisible), Driss refusé par le CRM ;
      Sabine jamais connectée — docs/SPEC-seed.md §22"

# --- 8 quatervicies. Les activités d'une affaire — CRM-067, docs/SPEC-seed.md §23 ------------------------------------
# @spec CRM-067 (docs/BACKLOG.md) — tranche T3 : une activité de chaque type, consignée par la VRAIE route sous le jeton
#       de qui l'a menée, une corrigée par son auteur, une retirée par la modération (docs/SPEC-activites.md §7 ;
#       docs/SPEC-seed.md §23)
#
# Sur `…0c2` « Migration ERP Sogexia » — Léo Marchand y est rattaché — et `…0cb` « Assistant IA support — Nordis »,
# que Farida écrit. JAMAIS sur `…0ca`, `…0c4` ni `…d005` : la suite pgTAP `0091` et `e2e/api/activites.spec.ts` y posent
# et y retirent leurs propres activités, et une ligne du jeu y fausserait leurs comptes (§23.4).
#
# id | affaire | jeton (admin|bizdev|viewer) | type | survenue | durée | sujet | compte rendu (`\n` pour un retour à la
# ligne : `read` s'arrête au premier) | participants (contact:id ou profil:id)
ACTIVITES_SEED=(
	"5eed0000-0000-4000-8000-0000000a0c01|5eed0000-0000-4000-8000-0000000000c2|bizdev|call|2026-10-14T08:30:00Z|30|Appel de qualification|Besoin confirmé : migration des achats et de la paie avant juin.|contact:$CONTACT_MARCHAND profil:5eed0000-0000-4000-8000-000000000011"
	"5eed0000-0000-4000-8000-0000000a0c02|5eed0000-0000-4000-8000-0000000000c2|admin|meeting|2026-10-16T13:00:00Z|90|Atelier de cadrage du lot 1|Périmètre : achats, stocks.\nPlanning : recette en mars.\nRisque : reprise des données historiques.|contact:$CONTACT_MARCHAND profil:5eed0000-0000-4000-8000-000000000012"
	"5eed0000-0000-4000-8000-0000000a0c03|5eed0000-0000-4000-8000-0000000000c2|bizdev|call|2026-10-17T10:00:00Z|15|Relance tarifaire|Note interne sur la marge, notée ici par erreur.|"
	"5eed0000-0000-4000-8000-0000000a0c04|5eed0000-0000-4000-8000-0000000000cb|viewer|visio|2026-10-20T15:00:00Z|45|Démonstration de l'assistant||"
)
# `…a0c05` — `CRM-066` tranche 4, docs/SPEC-seed.md §24 (@spec CRM-066, docs/SPEC-analytique.md §13.8) : le DERNIER
# CONTACT de « Audit sécurité applicative », ancien de 40 jours à sa création. Toutes les affaires du seed naissent le jour
# du seed, si bien qu'aucune n'est « sans contact depuis 30 jours » ; cette activité, consignée par la vraie écriture,
# mène l'affaire au palier « en danger » de la dynamique (étape figée, action en retard, aucun contact depuis 30 jours).
ACTIVITES_SEED+=(
	"5eed0000-0000-4000-8000-0000000a0c05|5eed0000-0000-4000-8000-0000000000c3|admin|call|$(date -u -d '-40 days' +%Y-%m-%dT10:00:00Z)|20|Dernier échange avec le RSSI|Le client attend une proposition chiffrée avant de relancer.|"
)
# Le compte rendu de `…a0c01` après correction par son auteur : `edited_at` est posé par le trigger, jamais par le seed.
ACTIVITE_A0C01_CORRIGEE='Besoin confirmé : migration des achats et de la paie avant juin. Budget validé par la DAF.'

echo
say "8 quatervicies. Activités d'une affaire"

JETON_ADMIN_ACTIVITES=$(sso_jeton_interne "$API" "$ANON_KEY" 'admin@p2enjoy.test' || true)
JETON_BIZDEV_ACTIVITES=$(sso_jeton_interne "$API" "$ANON_KEY" 'bizdev@p2enjoy.test' || true)
JETON_VIEWER_ACTIVITES=$(sso_jeton_interne "$API" "$ANON_KEY" 'viewer@p2enjoy.test' || true)
[ -n "$JETON_ADMIN_ACTIVITES" ] && [ -n "$JETON_BIZDEV_ACTIVITES" ] && [ -n "$JETON_VIEWER_ACTIVITES" ] || die "connexion
        d'un compte du jeu impossible : les activités se consignent sous le jeton de qui les a menées (docs/SPEC-seed.md §23.2)."

for ligne in "${ACTIVITES_SEED[@]}"; do
	IFS='|' read -r id card qui type survenue duree sujet compte_rendu participants <<< "$ligne"
	case "$qui" in
		admin) jeton=$JETON_ADMIN_ACTIVITES ;;
		bizdev) jeton=$JETON_BIZDEV_ACTIVITES ;;
		*) jeton=$JETON_VIEWER_ACTIVITES ;;
	esac
	# CONVERGENCE PAR PRÉSENCE (§23.3) : une activité est une trace, non un paramètre — la réécrire effacerait une
	# correction ou buterait sur une pierre tombale (`activity_deleted`). Présente, elle n'est ni réécrite ni recomplétée.
	code=$(api GET "/rest/v1/card_activities?select=id&id=eq.$id")
	attendu "$code" "lecture de l'activité « $sujet »" 200
	if [ "$(jq -r 'length' "$CORPS")" != "0" ]; then
		printf '  %-30s déjà présente, non réécrite\n' "${sujet:0:30}"
		continue
	fi
	code=$(api_jeton "$jeton" POST /rest/v1/card_activities -H 'Prefer: return=representation' \
		-d "$(jq -nc --arg id "$id" --arg card "$card" --arg type "$type" --arg survenue "$survenue" --argjson duree "$duree" \
			--arg sujet "$sujet" --arg cr "$compte_rendu" \
			'{id: $id, card_id: $card, type: $type, occurred_at: $survenue, duration_minutes: $duree, subject: $sujet,
			  body: (if $cr == "" then null else ($cr | gsub("\\\\n"; "\n")) end)}')")
	attendu "$code" "activité « $sujet »" 201
	# LES PARTICIPANTS, UN PAR UN, comme l'écran les pose (docs/DESIGN_SYSTEM.md §5.63) : le trigger juge chacun.
	for participant in $participants; do
		colonne=contact_id
		[ "${participant%%:*}" = profil ] && colonne=profile_id
		code=$(api_jeton "$jeton" POST /rest/v1/card_activity_participants \
			-d "$(jq -nc --arg a "$id" --arg c "$colonne" --arg v "${participant#*:}" '{activity_id: $a} + {($c): $v}')")
		attendu "$code" "participant de « $sujet »" 201
	done
	printf '  %-30s %-7s %s, %s participant(s)\n' "${sujet:0:30}" "$type" "$qui" "$(wc -w <<< "$participants" | tr -d ' ')"
done

# LA CORRECTION PAR SON AUTEUR — Driss, sous son jeton : la base pose `edited_at` parce que le compte rendu change.
code=$(api GET "/rest/v1/card_activities?select=edited_at&id=eq.5eed0000-0000-4000-8000-0000000a0c01")
attendu "$code" "lecture de l'activité corrigée" 200
if [ "$(jq -r '.[0].edited_at // "null"' "$CORPS")" = 'null' ]; then
	code=$(api_jeton "$JETON_BIZDEV_ACTIVITES" PATCH '/rest/v1/card_activities?id=eq.5eed0000-0000-4000-8000-0000000a0c01' \
		-H 'Prefer: return=representation' -d "$(jq -nc --arg cr "$ACTIVITE_A0C01_CORRIGEE" '{body: $cr}')")
	attendu "$code" "correction de « Appel de qualification » par son auteur" 200
	[ "$(jq -r '.[0].edited_at // "null"' "$CORPS")" != 'null' ] || die "la correction de …a0c01 n'a pas posé edited_at."
fi

# LE RETRAIT PAR LA MODÉRATION — Camille, sous SON jeton, sur l'activité de Driss : la clé de service écrirait
# `deleted_by = NULL` et ne démontrerait aucune modération (le motif du §8 quinquies pour `…d4`).
code=$(api GET "/rest/v1/card_activities?select=deleted_at&id=eq.5eed0000-0000-4000-8000-0000000a0c03")
attendu "$code" "lecture de l'activité à retirer" 200
if [ "$(jq -r '.[0].deleted_at // "null"' "$CORPS")" = 'null' ]; then
	code=$(api_jeton "$JETON_ADMIN_ACTIVITES" PATCH '/rest/v1/card_activities?id=eq.5eed0000-0000-4000-8000-0000000a0c03' \
		-H 'Prefer: return=representation' -d '{"deleted_at": "2026-10-18T09:00:00Z"}')
	attendu "$code" "retrait de « Relance tarifaire » par la modération" 200
	[ "$(jq -r '.[0].subject' "$CORPS")" = '' ] || die "…a0c03 retirée mais son sujet n'est pas vidé."
	[ "$(jq -r '.[0].deleted_by' "$CORPS")" = '5eed0000-0000-4000-8000-000000000011' ] || die "…a0c03 retirée sans que
        deleted_by nomme l'administratrice : le jeu ne démontre alors aucune modération (docs/SPEC-seed.md §23.1)."
fi
info "Activités : ${#ACTIVITES_SEED[@]} sur 2 affaires — appel, réunion, visio —, une corrigée par son auteur, une
      retirée par la modération — docs/SPEC-seed.md §23"

# --- 8 quinvicies. Les checklists d'une affaire — CRM-068 T3a, docs/SPEC-seed.md §28 ------------------------------------
# @spec CRM-068 (docs/BACKLOG.md) — tranche T3a : les points d'étape du workflow par défaut, sans exigence ; un workflow de
#       démonstration dédié, son exigence, trois affaires et deux points libres (docs/SPEC-checklists.md §6, décision 755 ;
#       docs/SPEC-seed.md §28)
#
# LE VRAI CHEMIN (§28.2) : la structure est écrite sous le jeton de l'administratrice, comme l'éditeur de workflows ; les
# affaires naissent par `creer_affaire` et avancent par `move_card` sous le jeton de Driss ; les points d'étape sont
# ajoutés par le déclencheur de la base à l'entrée dans l'étape, JAMAIS insérés ici.
CK_PREFIXE='5eed0000-0000-4000-8000-0000000c68'
CK_WORKFLOW="${CK_PREFIXE}01"
CK_PROSPECTION="${CK_PREFIXE}11"
CK_RELANCE="${CK_PREFIXE}12"
CK_NEGOCIATION="${CK_PREFIXE}13"
CK_VERS_RELANCE="${CK_PREFIXE}21"
CK_VERS_NEGOCIATION="${CK_PREFIXE}22"
CK_CHANNEL="${CK_PREFIXE}41"
CK_TRACK_STUDIO='5eed0000-0000-4000-8000-000000000022'
CK_ESPACE='5eed0000-0000-4000-8000-000000000001'

echo
say "8 quinvicies. Checklists d'une affaire"

JETON_ADMIN_CK=$(sso_jeton_interne "$API" "$ANON_KEY" 'admin@p2enjoy.test' || true)
JETON_BIZDEV_CK=$(sso_jeton_interne "$API" "$ANON_KEY" 'bizdev@p2enjoy.test' || true)
[ -n "$JETON_ADMIN_CK" ] && [ -n "$JETON_BIZDEV_CK" ] || die "connexion d'un compte du jeu impossible : les checklists
        s'écrivent sous le jeton de l'administratrice et de Driss (docs/SPEC-seed.md §28.2)."

# Pose une ligne sous le jeton de l'administratrice si son identifiant est absent (convergence par présence, §28.3).
ck_poser() { # $1 = table, $2 = filtre de présence, $3 = charge JSON, $4 = libellé
	code=$(api GET "/rest/v1/$1?select=*&$2")
	attendu "$code" "lecture de $4" 200
	[ "$(jq -r 'length' "$CORPS")" != "0" ] && return 0
	code=$(api_jeton "$JETON_ADMIN_CK" POST "/rest/v1/$1" -d "$3")
	attendu "$code" "$4" 201
}

# 1. Le workflow par défaut a reçu ses points avant les cards (section « 8 bis bis ») ; ici,
#    le workflow de démonstration, ses étapes, ses transitions, ses points et son exigence.
ck_poser workflows "id=eq.$CK_WORKFLOW" "$(jq -nc --arg id "$CK_WORKFLOW" --arg ws "$CK_ESPACE" \
	'{id: $id, workspace_id: $ws, name: "Cycle commercial — checklists", scope: "global", is_default: false}')" \
	"workflow « Cycle commercial — checklists »"
for ligne in "$CK_PROSPECTION|5eed0000-0000-4000-8000-000000000041|1|true" "$CK_RELANCE|5eed0000-0000-4000-8000-000000000042|2|false" \
	"$CK_NEGOCIATION|5eed0000-0000-4000-8000-000000000043|3|false"; do
	IFS='|' read -r id noeud position initiale <<< "$ligne"
	ck_poser workflow_steps "id=eq.$id" "$(jq -nc --arg id "$id" --arg wf "$CK_WORKFLOW" --arg ws "$CK_ESPACE" --arg n "$noeud" \
		--argjson p "$position" --argjson i "$initiale" '{id: $id, workflow_id: $wf, workspace_id: $ws, node_id: $n, position: $p, is_initial: $i}')" \
		"étape $position du workflow de démonstration"
done
for ligne in "$CK_VERS_RELANCE|$CK_PROSPECTION|$CK_RELANCE|Relancer" "$CK_VERS_NEGOCIATION|$CK_RELANCE|$CK_NEGOCIATION|Négocier"; do
	IFS='|' read -r id de vers libelle <<< "$ligne"
	ck_poser workflow_transitions "id=eq.$id" "$(jq -nc --arg id "$id" --arg wf "$CK_WORKFLOW" --arg ws "$CK_ESPACE" --arg de "$de" \
		--arg vers "$vers" --arg l "$libelle" '{id: $id, workflow_id: $wf, workspace_id: $ws, from_step_id: $de, to_step_id: $vers, label: $l}')" \
		"transition « $libelle » du workflow de démonstration"
done
for ligne in "${CK_PREFIXE}31|$CK_PROSPECTION|Besoin confirmé|1" "${CK_PREFIXE}32|$CK_PROSPECTION|Décideur identifié|2" \
	"${CK_PREFIXE}33|$CK_RELANCE|Proposition envoyée|1"; do
	IFS='|' read -r id etape libelle position <<< "$ligne"
	ck_poser workflow_step_checklist_items "id=eq.$id" "$(jq -nc --arg id "$id" --arg ws "$CK_ESPACE" --arg wf "$CK_WORKFLOW" --arg e "$etape" \
		--arg l "$libelle" --argjson p "$position" '{id: $id, workspace_id: $ws, workflow_id: $wf, step_id: $e, label: $l, position: $p}')" \
		"point « $libelle » du workflow de démonstration"
done
ck_poser workflow_transition_required_checklist_items "transition_id=eq.$CK_VERS_NEGOCIATION&step_item_id=eq.${CK_PREFIXE}33" \
	"$(jq -nc --arg t "$CK_VERS_NEGOCIATION" --arg i "${CK_PREFIXE}33" '{transition_id: $t, step_item_id: $i}')" \
	"exigence « Proposition envoyée » de Relance → Négociation"
ck_poser channels "id=eq.$CK_CHANNEL" "$(jq -nc --arg id "$CK_CHANNEL" --arg ws "$CK_ESPACE" --arg t "$CK_TRACK_STUDIO" --arg wf "$CK_WORKFLOW" \
	'{id: $id, workspace_id: $ws, track_id: $t, name: "Checklists", slug: "checklists", workflow_id: $wf}')" \
	"channel « Checklists »"

# 2. Les trois affaires, sous le jeton de Driss : création, déplacements, cochages, points libres.
# Rend dans CK_RATTACHEMENT le rattachement de l'affaire au titre donné, créée si absente du channel.
ck_affaire() { # $1 = titre
	code=$(api GET "/rest/v1/card_placements?select=id,affaire:cards!inner(title)&channel_id=eq.$CK_CHANNEL&affaire.title=eq.$(jq -rn --arg t "$1" '$t|@uri')")
	attendu "$code" "lecture de l'affaire « $1 »" 200
	CK_RATTACHEMENT=$(jq -r '.[0].id // empty' "$CORPS")
	CK_NOUVELLE=non
	[ -n "$CK_RATTACHEMENT" ] && return 0
	code=$(api_jeton "$JETON_BIZDEV_CK" POST /rest/v1/rpc/creer_affaire -d "$(jq -nc --arg c "$CK_CHANNEL" --arg t "$1" '{p_channel: $c, p_titre: $t}')")
	attendu "$code" "création de l'affaire « $1 »" 200
	code=$(api GET "/rest/v1/card_placements?select=id&card_id=eq.$(jq -r '.' "$CORPS")")
	attendu "$code" "rattachement de l'affaire « $1 »" 200
	CK_RATTACHEMENT=$(jq -r '.[0].id' "$CORPS")
	CK_NOUVELLE=oui
}
ck_deplacer() { # $1 = rattachement, $2 = étape cible, $3 = libellé
	code=$(api_jeton "$JETON_BIZDEV_CK" POST /rest/v1/rpc/move_card -d "$(jq -nc --arg p "$1" --arg e "$2" '{p_placement: $p, to_step_id: $e}')")
	attendu "$code" "déplacement de « $3 »" 200
}
ck_cocher() { # $1 = rattachement, $2 = point d'étape d'origine, $3 = libellé
	code=$(api_jeton "$JETON_BIZDEV_CK" PATCH "/rest/v1/card_checklist_items?placement_id=eq.$1&step_item_id=eq.$2&checked=eq.false" \
		-H 'Prefer: return=representation' -d '{"checked": true}')
	attendu "$code" "cochage de « $3 »" 200
}
ck_point_libre() { # $1 = rattachement, $2 = libellé, $3 = coché (true|false)
	code=$(api GET "/rest/v1/card_placements?select=card_id&id=eq.$1")
	attendu "$code" "affaire du rattachement" 200
	local carte
	carte=$(jq -r '.[0].card_id' "$CORPS")
	code=$(api GET "/rest/v1/card_checklist_items?select=id&card_id=eq.$carte&placement_id=is.null&label=eq.$(jq -rn --arg l "$2" '$l|@uri')")
	attendu "$code" "lecture du point libre « $2 »" 200
	[ "$(jq -r 'length' "$CORPS")" != "0" ] && return 0
	code=$(api_jeton "$JETON_BIZDEV_CK" POST /rest/v1/card_checklist_items -d "$(jq -nc --arg c "$carte" --arg ws "$CK_ESPACE" \
		--arg l "$2" --argjson k "$3" '{card_id: $c, workspace_id: $ws, label: $l, position: 1, checked: $k}')")
	attendu "$code" "point libre « $2 »" 201
}

ck_affaire 'Formation IA — Cerfrance'
ck_cocher "$CK_RATTACHEMENT" "${CK_PREFIXE}31" 'Besoin confirmé'
ck_point_libre "$CK_RATTACHEMENT" 'Envoyer le programme détaillé' false
printf '  %-36s Prospection, 1 point sur 2 coché, 1 point libre\n' 'Formation IA — Cerfrance'

ck_affaire 'Atelier prompt — Lycée Vauban'
if [ "$CK_NOUVELLE" = oui ]; then
	ck_cocher "$CK_RATTACHEMENT" "${CK_PREFIXE}31" 'Besoin confirmé'
	ck_cocher "$CK_RATTACHEMENT" "${CK_PREFIXE}32" 'Décideur identifié'
	ck_deplacer "$CK_RATTACHEMENT" "$CK_RELANCE" 'Atelier prompt — Lycée Vauban'
fi
# LE REFUS EST CONSTATÉ, jamais supposé (§28.2) : « Proposition envoyée » n'est pas cochée, Négociation est refusée.
code=$(api_jeton "$JETON_BIZDEV_CK" POST /rest/v1/rpc/move_card -d "$(jq -nc --arg p "$CK_RATTACHEMENT" --arg e "$CK_NEGOCIATION" '{p_placement: $p, to_step_id: $e}')")
[ "$code" = 400 ] && [ "$(jq -r '.message' "$CORPS")" = checklist_incomplete ] || die "« Atelier prompt — Lycée Vauban » devait
        être refusée en Négociation (checklist_incomplete) : code $code, $(head -c 200 "$CORPS") (docs/SPEC-seed.md §28.1)."
printf '  %-36s Relance, bloquée : Négociation refusée (checklist_incomplete)\n' 'Atelier prompt — Lycée Vauban'

ck_affaire 'Parcours data — Mairie de Rennes'
if [ "$CK_NOUVELLE" = oui ]; then
	ck_cocher "$CK_RATTACHEMENT" "${CK_PREFIXE}31" 'Besoin confirmé'
	ck_cocher "$CK_RATTACHEMENT" "${CK_PREFIXE}32" 'Décideur identifié'
	ck_deplacer "$CK_RATTACHEMENT" "$CK_RELANCE" 'Parcours data — Mairie de Rennes'
	ck_cocher "$CK_RATTACHEMENT" "${CK_PREFIXE}33" 'Proposition envoyée'
	ck_deplacer "$CK_RATTACHEMENT" "$CK_NEGOCIATION" 'Parcours data — Mairie de Rennes'
fi
ck_point_libre "$CK_RATTACHEMENT" 'Relancer la DAF' true
printf '  %-36s Négociation, tout coché, 1 point libre coché\n' 'Parcours data — Mairie de Rennes'
info "Checklists : 3 points sur le workflow par défaut, sans exigence ; un workflow de démonstration et son exigence,
      3 affaires dans le channel « Checklists », dont une bloquée — docs/SPEC-seed.md §28"

# --- 8 sexvicies. Les modèles d'affaires — CRM-068 T4b1, docs/SPEC-seed.md §29 ------------------------------------------
# @spec CRM-068 (docs/BACKLOG.md) — tranche T4b1 : trois modèles — un posé par l'écran, un enregistré depuis une affaire,
#       un archivé (docs/SPEC-checklists.md §3.5, §3.6 ; docs/SPEC-seed.md §29)
#
# LE VRAI CHEMIN (§29.2) : sous le jeton de l'administratrice, comme Réglages ▸ Modèles d'affaires et « Enregistrer comme
# modèle ». L'identifiant d'un modèle n'est pas ouvert au client (privilège de colonne) : la présence se lit au NOM.
echo
say "8 sexvicies. Modèles d'affaires"
MA_WORKFLOW_DEFAUT='5eed0000-0000-4000-8000-000000000051'
# Un jeton FRAIS : le jeton interne vit 300 s.
JETON_ADMIN_MA=$(sso_jeton_interne "$API" "$ANON_KEY" 'admin@p2enjoy.test' || true)
[ -n "$JETON_ADMIN_MA" ] || die "connexion de l'administratrice impossible : les modèles s'écrivent sous son jeton (§29.2)."

# Rend vrai si un modèle de ce nom existe déjà, archivé ou non (convergence par présence, §29.3).
ma_present() { # $1 = nom
	code=$(api GET "/rest/v1/card_templates?select=id&name=eq.$(jq -rn --arg n "$1" '$n|@uri')")
	attendu "$code" "lecture du modèle « $1 »" 200
	[ "$(jq -r 'length' "$CORPS")" != "0" ]
}

if ! ma_present 'Audit flash'; then
	code=$(api_jeton "$JETON_ADMIN_MA" POST /rest/v1/card_templates -d "$(jq -nc --arg ws "$CK_ESPACE" --arg wf "$MA_WORKFLOW_DEFAUT" \
		'{workspace_id: $ws, workflow_id: $wf, name: "Audit flash", title: "Audit flash — ", description: "Deux jours sur site : entretiens, revue des outils, restitution.",
		  amount: 4800, currency: "EUR", field_values: {budget: 4800, source: "salon"},
		  checklist: ["Envoyer la convention", "Planifier les entretiens"]}')")
	attendu "$code" "modèle « Audit flash »" 201
fi
printf '  %-36s workflow par défaut, 4 800 EUR, 2 réponses, 2 points\n' 'Audit flash'

# « Enregistrer comme modèle » depuis l'affaire de Rennes, toute cochée : la base reprend titre, montant et libellés.
if ! ma_present 'Parcours data'; then
	code=$(api GET "/rest/v1/card_placements?select=id,affaire:cards!inner(title)&channel_id=eq.$CK_CHANNEL&affaire.title=eq.$(jq -rn '"Parcours data — Mairie de Rennes"|@uri')")
	attendu "$code" "lecture de l'affaire de Rennes" 200
	MA_RENNES=$(jq -r '.[0].id // empty' "$CORPS")
	[ -n "$MA_RENNES" ] || die "l'affaire « Parcours data — Mairie de Rennes » manque : la section 8 quinvicies la pose (§29.1)."
	code=$(api_jeton "$JETON_ADMIN_MA" POST /rest/v1/rpc/save_card_as_template -d "$(jq -nc --arg p "$MA_RENNES" '{p_placement: $p, p_name: "Parcours data"}')")
	attendu "$code" "modèle « Parcours data » enregistré depuis l'affaire de Rennes" 200
fi
printf '  %-36s workflow « Cycle commercial — checklists », depuis l'"'"'affaire de Rennes\n' 'Parcours data'

if ! ma_present 'Atelier découverte (2025)'; then
	code=$(api_jeton "$JETON_ADMIN_MA" POST /rest/v1/card_templates -H 'Prefer: return=representation' -d "$(jq -nc --arg ws "$CK_ESPACE" \
		--arg wf "$MA_WORKFLOW_DEFAUT" '{workspace_id: $ws, workflow_id: $wf, name: "Atelier découverte (2025)", title: "Atelier découverte — ", amount: 900}')")
	attendu "$code" "modèle « Atelier découverte (2025) »" 201
	code=$(api_jeton "$JETON_ADMIN_MA" PATCH "/rest/v1/card_templates?id=eq.$(jq -r '.[0].id' "$CORPS")" -H 'Prefer: return=representation' \
		-d '{"archived_at": "2026-01-15T09:00:00Z"}')
	attendu "$code" "archivage du modèle « Atelier découverte (2025) »" 200
fi
printf '  %-36s workflow par défaut, archivé\n' 'Atelier découverte (2025)'
info "Modèles d'affaires : 3, dont un enregistré depuis une affaire et un archivé — docs/SPEC-seed.md §29"

# --- 8 septvicies. Les étiquettes — CRM-069 T2, docs/SPEC-seed.md §30 ----------------------------------------------------
# @spec CRM-069 (docs/BACKLOG.md) — tranche T2 : quatre étiquettes au catalogue, dont une archivée après avoir été posée ;
#       cinq affaires étiquetées, dont une qui en porte quatre (docs/SPEC-etiquettes-digest.md §6 ; docs/SPEC-seed.md §30)
#
# LE VRAI CHEMIN (§30.2) : le catalogue sous le jeton de l'administratrice, comme Réglages ▸ Étiquettes ; les poses sous le
# jeton de Driss, comme le panneau de la fiche ; l'archivage en dernier, une étiquette archivée ne se posant plus.
echo
say "8 septvicies. Étiquettes"
JETON_ADMIN_ET=$(sso_jeton_interne "$API" "$ANON_KEY" 'admin@p2enjoy.test' || true)
JETON_BIZDEV_ET=$(sso_jeton_interne "$API" "$ANON_KEY" 'bizdev@p2enjoy.test' || true)
[ -n "$JETON_ADMIN_ET" ] && [ -n "$JETON_BIZDEV_ET" ] || die "connexion d'un compte du jeu impossible : les étiquettes
        s'écrivent sous le jeton de l'administratrice et de Driss (docs/SPEC-seed.md §30.2)."

# Rend dans ET_ID l'identifiant de l'étiquette au nom donné, posée si absente (convergence par présence, au nom, §30.3).
et_etiquette() { # $1 = nom, $2 = couleur
	code=$(api GET "/rest/v1/labels?select=id&workspace_id=eq.$CK_ESPACE&name=eq.$(jq -rn --arg n "$1" '$n|@uri')")
	attendu "$code" "lecture de l'étiquette « $1 »" 200
	ET_ID=$(jq -r '.[0].id // empty' "$CORPS")
	if [ -z "$ET_ID" ]; then
		code=$(api_jeton "$JETON_ADMIN_ET" POST /rest/v1/labels -H 'Prefer: return=representation' \
			-d "$(jq -nc --arg ws "$CK_ESPACE" --arg n "$1" --arg c "$2" '{workspace_id: $ws, name: $n, color: $c}')")
		attendu "$code" "étiquette « $1 »" 201
		ET_ID=$(jq -r '.[0].id' "$CORPS")
	fi
}
et_poser() { # $1 = affaire, $2 = étiquette, $3 = libellé
	code=$(api GET "/rest/v1/card_labels?select=card_id&card_id=eq.$1&label_id=eq.$2")
	attendu "$code" "lecture de la pose « $3 »" 200
	[ "$(jq -r 'length' "$CORPS")" != "0" ] && return 0
	code=$(api_jeton "$JETON_BIZDEV_ET" POST /rest/v1/card_labels -d "$(jq -nc --arg c "$1" --arg l "$2" '{card_id: $c, label_id: $l}')")
	attendu "$code" "pose « $3 »" 201
}

et_etiquette 'Prioritaire' danger; ET_PRIORITAIRE=$ET_ID
et_etiquette 'Secteur public' brand; ET_PUBLIC=$ET_ID
et_etiquette 'Partenaire' success; ET_PARTENAIRE=$ET_ID
et_etiquette 'Salon 2025' neutral; ET_SALON=$ET_ID

# Des affaires que Driss ÉCRIT (`app.can_write_card`) : la base refuse la pose ailleurs, et c'est sa règle (§30.2).
# MESURÉ le 2026-10-28 : les affaires de « maintenance », d'abord retenues, lui sont fermées en écriture (42501).
ET_LYON='5eed0000-0000-4000-8000-0000000000c4'
ET_VAULX='5eed0000-0000-4000-8000-0000000000cc'
ET_BERANGER='5eed0000-0000-4000-8000-0000000000cb'
ET_AUDIT='5eed0000-0000-4000-8000-0000000000c3'
ET_SOGEXIA='5eed0000-0000-4000-8000-0000000000cf'
# Une étiquette archivée ne se pose plus : les poses de « Salon 2025 » ne se rejouent que tant qu'elle ne l'est pas.
code=$(api GET "/rest/v1/labels?select=archived_at&id=eq.$ET_SALON")
attendu "$code" "lecture de « Salon 2025 »" 200
if [ "$(jq -r '.[0].archived_at' "$CORPS")" = null ]; then
	et_poser "$ET_LYON" "$ET_SALON" 'Salon 2025 — Ville de Lyon'
	et_poser "$ET_SOGEXIA" "$ET_SALON" 'Salon 2025 — dossier Marchand'
fi
et_poser "$ET_LYON" "$ET_PRIORITAIRE" 'Prioritaire — Ville de Lyon'
et_poser "$ET_LYON" "$ET_PUBLIC" 'Secteur public — Ville de Lyon'
et_poser "$ET_LYON" "$ET_PARTENAIRE" 'Partenaire — Ville de Lyon'
et_poser "$ET_VAULX" "$ET_PUBLIC" 'Secteur public — MGEN Loire'
et_poser "$ET_BERANGER" "$ET_PRIORITAIRE" 'Prioritaire — Nordis'
et_poser "$ET_AUDIT" "$ET_PARTENAIRE" 'Partenaire — Audit sécurité applicative'
code=$(api_jeton "$JETON_ADMIN_ET" PATCH "/rest/v1/labels?id=eq.$ET_SALON&archived_at=is.null" -H 'Prefer: return=representation' \
	-d '{"archived_at": "2026-01-15T09:00:00Z"}')
attendu "$code" "archivage de « Salon 2025 »" 200
printf '  %-36s 4 étiquettes, dont « Salon 2025 » archivée ; 5 affaires étiquetées\n' 'Étiquettes'
info "Étiquettes : 4, dont une archivée ; la Ville de Lyon en porte 4 (« +1 » au board) — docs/SPEC-seed.md §30"

# --- 8 octovicies. Le récapitulatif quotidien — CRM-069 T5, docs/SPEC-seed.md §31 ---------------------------------------
# @spec CRM-069 (docs/BACKLOG.md) — tranche T5 : Driss consent au digest de l'espace, et le vrai job l'envoie pour 7 h de
#       Paris ; Camille ne consent pas (docs/SPEC-etiquettes-digest.md §6 ; docs/SPEC-seed.md §31)
#
# LE VRAI CHEMIN (§31.2) : le consentement par la même écriture que la case des Réglages, sous le jeton de Driss ; le digest
# par `app.envoyer_digests`, la fonction du job, pour un instant de 7 h 15 à Paris ; l'envoi par la vraie file, que
# `mail-sync` vide. Idempotent par `digest_runs` : un rejeu le même jour n'envoie rien de plus.
echo
say "8 octovicies. Récapitulatif quotidien"
JETON_BIZDEV_DG=$(sso_jeton_interne "$API" "$ANON_KEY" 'bizdev@p2enjoy.test' || true)
[ -n "$JETON_BIZDEV_DG" ] || die "connexion de Driss impossible : son consentement s'écrit sous son jeton (§31.2)."
code=$(api GET "/rest/v1/digest_subscriptions?select=profile_id&profile_id=eq.5eed0000-0000-4000-8000-000000000012&workspace_id=eq.$CK_ESPACE")
attendu "$code" "lecture du consentement de Driss" 200
if [ "$(jq -r 'length' "$CORPS")" = "0" ]; then
	code=$(api_jeton "$JETON_BIZDEV_DG" POST /rest/v1/digest_subscriptions -d "$(jq -nc --arg ws "$CK_ESPACE" '{workspace_id: $ws}')")
	attendu "$code" "consentement de Driss au récapitulatif" 201
fi
# Correctif du 2026-11-06 : la date de Paris des deux côtés, comme la relecture ci-dessous. `current_date` est la date UTC :
# entre 0 h et 1 h de Paris (2 h en été), elle valait la veille, et le second passage ne trouvait pas le digest du jour.
DG_FILES=$(psql_seed -c "select app.envoyer_digests((((now() at time zone 'Europe/Paris')::date + time '07:15') at time zone 'Europe/Paris'))")
DG_ISSUE=$(psql_seed -c "select status from public.digest_runs where profile_id = '5eed0000-0000-4000-8000-000000000012' and workspace_id = '$CK_ESPACE' and day = (now() at time zone 'Europe/Paris')::date")
[ -n "$DG_ISSUE" ] || die "le digest de Driss n'a pas d'issue pour aujourd'hui : app.envoyer_digests n'a rien inscrit (§31.1)."
printf '  %-36s Driss abonné ; digest du jour : %s (%s mis en file par ce passage)\n' 'Récapitulatif' "$DG_ISSUE" "$DG_FILES"
info "Récapitulatif quotidien : Driss abonné, son digest du jour « $DG_ISSUE » ; Camille non abonnée — docs/SPEC-seed.md §31"

# --- 8 novovicies. Les vues sauvegardées — CRM-071 T2, docs/SPEC-seed.md §32 ------------------------------------------
# @spec CRM-071 (docs/BACKLOG.md) — tranche T2 : une vue privée de Driss et une vue de l'espace publiée par Camille, sur
#       « Refonte de site » (docs/SPEC-vues-import-export.md §7 ; docs/SPEC-seed.md §32)
#
# LE VRAI CHEMIN : chaque vue est écrite par la même requête que le panneau « Enregistrer la vue », sous le jeton de qui
# l'enregistre ; la base pose la propriétaire et l'espace. Convergent : une vue déjà présente sous son nom n'est pas refaite.
echo
say "8 novovicies. Vues sauvegardées"
VS_CHANNEL='5eed0000-0000-4000-8000-000000000034'
VS_NEGOCIATION='5eed0000-0000-4000-8000-000000000063'
JETON_BIZDEV_VS=$(sso_jeton_interne "$API" "$ANON_KEY" 'bizdev@p2enjoy.test' || true)
JETON_ADMIN_VS=$(sso_jeton_interne "$API" "$ANON_KEY" 'admin@p2enjoy.test' || true)
[ -n "$JETON_BIZDEV_VS" ] && [ -n "$JETON_ADMIN_VS" ] || die "connexion de Driss ou de Camille impossible : leurs vues s'écrivent sous leur jeton (§32)."
VS_SECTEUR_PUBLIC=$(psql_seed -c "select id from public.labels where workspace_id = '$CK_ESPACE' and name = 'Secteur public' and archived_at is null")
[ -n "$VS_SECTEUR_PUBLIC" ] || die "l'étiquette « Secteur public » manque : la section 8 septvicies la pose (§30)."
vue_seed() { # $1 = jeton, $2 = nom, $3 = visibilité, $4 = filtres (JSON)
	code=$(api_jeton "$1" GET "/rest/v1/saved_views?select=name&channel_id=eq.$VS_CHANNEL")
	attendu "$code" "lecture des vues de « Refonte de site »" 200
	if [ "$(jq --arg nom "$2" '[.[] | select(.name == $nom)] | length' "$CORPS")" = "0" ]; then
		code=$(api_jeton "$1" POST /rest/v1/saved_views -d "$(jq -nc --arg ch "$VS_CHANNEL" --arg nom "$2" --arg vis "$3" --argjson f "$4" \
			'{channel_id: $ch, name: $nom, visibility: $vis, filters: $f}')")
		attendu "$code" "vue « $2 »" 201
	fi
}
vue_seed "$JETON_BIZDEV_VS" 'Mes négociations' private "$(jq -nc --arg e "$VS_NEGOCIATION" '{step_id: $e, sort: "next_action_at"}')"
vue_seed "$JETON_ADMIN_VS" 'Secteur public, par échéance' workspace "$(jq -nc --arg l "$VS_SECTEUR_PUBLIC" '{label_id: $l, sort: "next_action_at"}')"
VS_COMPTE=$(psql_seed -c "select count(*) from public.saved_views where channel_id = '$VS_CHANNEL'")
printf '  %-36s %s sur « Refonte de site » : une privée de Driss, une de l'"'"'espace par Camille\n' 'Vues sauvegardées' "$VS_COMPTE"
info "Vues sauvegardées : « Mes négociations » (Driss), « Secteur public, par échéance » (l'espace) — docs/SPEC-seed.md §32"

# --- 8 tricies. L'import du carnet — CRM-071 T5, docs/SPEC-seed.md §33 ----------------------------------------------
# @spec CRM-071 (docs/BACKLOG.md) — tranche T5 : un fichier de salon importé par Driss, par la vraie fonction
#       (docs/SPEC-vues-import-export.md §7 ; docs/SPEC-seed.md §33)
#
# LE VRAI CHEMIN : le fichier `fichiers/contacts-salon.csv` est lu, ses colonnes associées comme l'écran les reconnaît, et
# ses lignes jugées puis écrites par `import_contacts` sous le jeton de Driss — la fonction que le panneau appelle ; la base
# pose la source `import` et inscrit l'import au journal. Convergent : une fois son premier contact présent, l'import n'est
# pas rejoué, et le journal ne reçoit rien de plus.
echo
say "8 tricies. Import du carnet"
IMP_FICHIER="$RACINE_DEPOT/supabase/seed/fichiers/contacts-salon.csv"
[ -f "$IMP_FICHIER" ] || die "fichier de démonstration absent : $IMP_FICHIER (§33)."
IMP_PRESENT=$(psql_seed -c "select count(*) from public.contacts where workspace_id = '$CK_ESPACE' and lower(email) = 'ines.morel@atelier-lumen.example'")
if [ "$IMP_PRESENT" = "0" ]; then
	JETON_BIZDEV_IMP=$(sso_jeton_interne "$API" "$ANON_KEY" 'bizdev@p2enjoy.test' || true)
	[ -n "$JETON_BIZDEV_IMP" ] || die "connexion de Driss impossible : l'import s'écrit sous son jeton (§33)."
	IMP_LIGNES=$(python3 - "$IMP_FICHIER" <<'PY'
import csv, json, sys
champs = {"Nom": "full_name", "Email": "email", "Téléphone": "phone", "Fonction": "role_title",
          "Société": "organization_name", "Domaine": "organization_domain"}
with open(sys.argv[1], encoding="utf-8-sig", newline="") as f:
    lignes = [{champs[c]: v for c, v in rangee.items() if c in champs} for rangee in csv.DictReader(f, delimiter=";")]
print(json.dumps(lignes, ensure_ascii=False))
PY
)
	code=$(api_jeton "$JETON_BIZDEV_IMP" POST /rest/v1/rpc/import_contacts \
		-d "$(jq -nc --arg ws "$CK_ESPACE" --argjson r "$IMP_LIGNES" '{p_workspace: $ws, p_rows: $r, p_dry_run: false}')")
	attendu "$code" "import du fichier de salon" 200
	IMP_ISSUES=$(jq -r '[group_by(.outcome)[] | "\(.[0].outcome) \(length)"] | join(", ")' "$CORPS")
	printf '  %-36s %s\n' 'Import du carnet' "$IMP_ISSUES"
else
	printf '  %-36s %s\n' 'Import du carnet' 'déjà importé'
fi
IMP_COMPTE=$(psql_seed -c "select count(*) from public.contacts where workspace_id = '$CK_ESPACE' and source = 'import'")
info "Import du carnet : $IMP_COMPTE contacts de source « import », depuis fichiers/contacts-salon.csv — docs/SPEC-seed.md §33"

# --- 8 tricies bis. Le prévisionnel et le réel d'une organisation — CRM-146 T3, docs/SPEC-seed.md §41 -------------------
# @spec CRM-146 (docs/BACKLOG.md) — tranche T3 : trois rattachements contact–affaire, posés par la vraie route
#       (`POST /rest/v1/card_contacts`) sous le jeton de l'administratrice, qui écrit les deux affaires, puis le constat
#       par `organization_revenue_totals()` sous le même jeton (docs/SPEC-seed.md §41 ; docs/SPEC-recettes.md §12.7)
#
# APRÈS L'IMPORT DU CARNET (8 tricies) : les trois contacts viennent du fichier de salon, et leurs identifiants ne sont pas
# stables ; ils sont lus par leur adresse. Convergent : la clé `(card_id, contact_id)` et `resolution=ignore-duplicates`
# ne recréent jamais un rattachement présent.
echo
say "8 tricies bis. Le prévisionnel et le réel d'une organisation"
JETON_ADMIN_ORG=$(sso_jeton_interne "$API" "$ANON_KEY" 'admin@p2enjoy.test' || true)
[ -n "$JETON_ADMIN_ORG" ] || die "connexion de l'administratrice impossible : les rattachements du §41 s'écrivent sous son jeton."
ORG_RATTACHEMENTS=(
	"marc.lefort@vertigo-conseil.example|5eed0000-0000-4000-8000-0000000000cd"
	"nadia.benali@vertigo-conseil.example|5eed0000-0000-4000-8000-0000000000c7"
	"thomas.garnier@atelier-lumen.example|5eed0000-0000-4000-8000-0000000000cd"
)
for entree in "${ORG_RATTACHEMENTS[@]}"; do
	IFS='|' read -r or_email or_card <<< "$entree"
	or_contact=$(psql_seed -c "select id from public.contacts where workspace_id = '$CK_ESPACE' and lower(email) = '$or_email'")
	[ -n "$or_contact" ] || die "contact $or_email absent : l'import du carnet (8 tricies, §33) le pose avant le §41."
	code=$(api_jeton "$JETON_ADMIN_ORG" POST /rest/v1/card_contacts \
		-H 'Prefer: resolution=ignore-duplicates,return=minimal' \
		-d "$(jq -nc --arg ws "$CK_ESPACE" --arg ci "$or_card" --arg co "$or_contact" '{workspace_id: $ws, card_id: $ci, contact_id: $co}')")
	attendu "$code" "rattachement de $or_email à …${or_card: -3} (§41)" 201 200 204
done

# LE CONSTAT, sous le jeton de l'administratrice, par la fonction que l'écran appelle : Vertigo Conseil en deux devises,
# son affaire en euros partagée avec Atelier Lumen ; Sogexia sans rien.
code=$(api_jeton "$JETON_ADMIN_ORG" POST /rest/v1/rpc/organization_revenue_totals -d '{}')
attendu "$code" "lecture de organization_revenue_totals (§41)" 200
ORG_VERTIGO=$(psql_seed -c "select id from public.organizations where workspace_id = '$CK_ESPACE' and domain = 'vertigo-conseil.example'")
ORG_SOGEXIA=$(psql_seed -c "select id from public.organizations where workspace_id = '$CK_ESPACE' and domain = 'sogexia.example'")
[ -n "$ORG_VERTIGO" ] && [ -n "$ORG_SOGEXIA" ] || die "Vertigo Conseil ou Sogexia absente du carnet (§33, §11)."
ORG_DEVISES=$(jq -r --arg o "$ORG_VERTIGO" '[.[] | select(.organization_id == $o) | .currency] | join(",")' "$CORPS")
[ "$ORG_DEVISES" = "CHF,EUR" ] || die "Vertigo Conseil doit montrer CHF et EUR (§41) — mesuré : « $ORG_DEVISES »."
ORG_PARTAGEE=$(jq -r --arg o "$ORG_VERTIGO" '[.[] | select(.organization_id == $o and .currency == "EUR") | .shared_cards][0] // 0' "$CORPS")
[ "$ORG_PARTAGEE" = "1" ] || die "« Socle analytique — Vertuo » doit compter aussi pour Atelier Lumen (§41) — mesuré : $ORG_PARTAGEE."
ORG_SOGEXIA_N=$(jq -r --arg o "$ORG_SOGEXIA" '[.[] | select(.organization_id == $o)] | length' "$CORPS")
[ "$ORG_SOGEXIA_N" = "0" ] || die "Sogexia ne doit rien montrer (§41) — mesuré : $ORG_SOGEXIA_N ligne(s)."
info "Recettes par organisation : Vertigo Conseil en CHF et EUR, l'affaire en euros partagée avec Atelier Lumen, Sogexia vide — docs/SPEC-seed.md §41"

# --- 9. Ce que le seed rend visible, et ce qu'il ne rend pas visible ----------------------------
# Rappel volontaire, affiché à chaque exécution, et **mis à jour par `CRM-020`** : peupler la base
# ne la rend pas lisible pour autant. L'état réel est désormais mixte, et le dire faux dans un sens
# ou dans l'autre tromperait celui qui lit cette sortie.
#
#   * les tables du socle — profiles, workspaces, workspace_members — sont lisibles par les
#     membres du workspace depuis `CRM-022`; seul le profil propre et les memberships administrés
#     sont modifiables ;
#   * `track_members` et `channel_members` portent les politiques de `CRM-012` : un administrateur
#     y lit et y écrit, l'intéressé y lit sa propre ligne, personne d'autre n'y voit rien ;
#   * `tracks` porte les politiques de `CRM-020`, `channels` celles de `CRM-021` et
#     `workflow_nodes_catalog` celles de `CRM-030` : un membre du workspace y lit, un
#     administrateur seul y écrit. Un appelant **anonyme** n'y lit rien.

echo
say "Seed appliqué"
info "Espace de travail : $WS_NAME ($WS_SLUG)"
info "Comptes : ${#COMPTES[@]}, un par rôle — mot de passe commun publié dans docs/SPEC-seed.md §2.3"
info "Tracks : ${#TRACKS[@]}, dont un archivé et un EN CORBEILLE — docs/SPEC-tracks.md §8"
info "Channels : ${#CHANNELS[@]}, dont un archivé et un EN CORBEILLE, sur quatre tracks — docs/SPEC-channels.md §8"
info "Nœuds du catalogue : ${#NOEUDS[@]}, dont un archivé — docs/SPEC-workflow-engine.md §2.9"
info "Workflow : 1, global et par défaut, ${#ETAPES[@]} étapes et ${#TRANSITIONS[@]} transitions — docs/SPEC-workflow-engine.md §3.9"
info "Fixture de copie : 1, de portée track sur « Conseil & IA », créée par copy_workflow_to_track — docs/SPEC-workflow-engine.md §4.10"
info "Versions de workflow : 1, publiée sur le workflow par défaut par la véritable RPC — docs/SPEC-workflow-engine.md §7 ter.8"
info "Champs : ${#CHAMPS[@]}, dont un archivé, et ${#REGLES[@]} règles de visibilité sur le workflow global — docs/SPEC-form-composer.md §2.9"
info "Champs exigés par transition : 1 liaison globale et 1 dérivée remappée — CRM-018"
info "Droits fins : ${#DROITS_FINS[@]}, opposables depuis CRM-012 — docs/SPEC-seed.md §2.11"
info "Cards : $(( ${#CARDS[@]} + ${#CARDS_DERIVE[@]} + ${#CARDS_VOLUME[@]} )), dont une archivée et une en corbeille, sur SIX channels — docs/SPEC-cards.md §9"
info "  dont ${#CARDS[@]} sur le workflow global, à ses SEPT étapes, et ${#CARDS_DERIVE[@]} sur le workflow dérivé — CRM-046, docs/SPEC-seed.md §9.3"
info "  et ${#CARDS_VOLUME[@]} de VOLUME dans « maintenance », qui en porte VINGT-SEPT actives — CRM-046, docs/SPEC-seed.md §9.11"
info "Valeurs de formulaire : $(( ${#VALEURS[@]} + ${#VALEURS_DERIVE[@]} )) sur 11 cards, dont une vidée explicitement et 3 dérivées — docs/SPEC-form-composer.md §6.11"
info "Commentaires : ${#COMMENTAIRES[@]} sur 3 cards, dont un modifié et un supprimé — docs/SPEC-cards.md §13.11"
info "Comptes entrants IMAP : ${#COMPTES_ENTRANTS[@]}, dont la boîte système ; Farida n'en a pas — docs/SPEC-seed.md §2.17"
info "Identités sortantes SMTP : ${#IDENTITES_SORTANTES[@]} — entrant et sortant divergent pour Driss — docs/SPEC-seed.md §2.18"
info "Organisations : ${#ORGANIZATIONS_SEED[@]}, contacts : ${#CONTACTS_SEED[@]}, rattachements : ${#CARD_CONTACTS_SEED[@]} — CRM-060, docs/SPEC-contacts.md §5"
info "Suggestion de l'assistant IA : 1, en revue, créée par la vraie fonction et le simulateur — CRM-097, docs/SPEC-ia.md §12.8"
info "Suggestion de modification du workflow par défaut : 1, en revue, avec son défaut remapping_required — CRM-097, docs/SPEC-seed.md §16 bis"
info "Temps et coût du personnel : trois versions de coût, dont une programmée ; quatre semaines de temps — CRM-098, docs/SPEC-seed.md §17"
info "Plateforme : une superadministratrice, Sabine Plateforme, amorcée par sa connexion ; aucun espace de plus — CRM-101, docs/SPEC-seed.md §19"
info "Connecteur MCP : trois comptes connectés par de vraies connexions OAuth, quatre lignes au journal — CRM-103, docs/SPEC-seed.md §22"
info "Activités : cinq sur trois affaires, une de chaque type, une corrigée, une retirée par la modération — CRM-067, docs/SPEC-seed.md §23"

# --- Les deux scores de santé couvrent leurs trois paliers — CRM-066 tranche 4, docs/SPEC-seed.md §24 -----------------
# @spec CRM-066 (docs/BACKLOG.md) — tranche 4 ; docs/SPEC-analytique.md §13.8 ; docs/JOURNAL.md décisions 723 et 724
# VÉRIFIÉ, PAS FORCÉ : les scores se calculent à la lecture, et le seed ne peut rien y écrire. Il lit les deux colonnes
# calculées, sous la clé de service, et exige chaque palier — healthy, watch, danger — pour chacun des deux scores.
# `CRM-111` T2.4.5 : les scores se calculent sur le RATTACHEMENT (décision 768) ; « ouvert » est un rattachement non
# archivé d'une affaire hors corbeille.
paliers_sante=$(curl -s "$API/rest/v1/card_placements?select=health_momentum,health_commercial,affaire:cards!inner(deleted_at)&archived_at=is.null&affaire.deleted_at=is.null" \
	-H "apikey: $SERVICE_ROLE_KEY" -H "Authorization: Bearer $SERVICE_ROLE_KEY" \
	| jq -r '[.[] | select(.health_momentum != null) | "m-" + .health_momentum.tier, "s-" + .health_commercial.tier] | unique | join(",")')
for palier in m-healthy m-watch m-danger s-healthy s-watch s-danger; do
	case ",$paliers_sante," in
		*",$palier,"*) ;;
		*) die "aucune affaire ouverte du seed n'atteint le palier $palier : la démonstration des scores de santé serait
        incomplète (docs/SPEC-analytique.md §13.8). Paliers présents : $paliers_sante" ;;
	esac
done
info "Scores de santé : les trois paliers présents pour la dynamique et pour la santé commerciale — CRM-066, docs/SPEC-seed.md §24"

# --- Les webhooks sortants — CRM-073 T3, docs/SPEC-seed.md §34 ---------------------------------------------------------
# @spec CRM-073 (docs/BACKLOG.md) — tranche T3 ; docs/SPEC-webhooks.md §8 (seed par la vraie chaîne) ; décisions 784, 785
# Trois webhooks aux noms FIXES, créés par la VRAIE fonction `create_webhook_endpoint` sous le jeton de l'administratrice,
# tous vers le récepteur local `webhook-sink` (docker-compose.dev.yml) : « Tableur commercial » (tout l'espace, les neuf
# événements), « Automate Refonte » (limité au channel « Refonte de site », affaires seulement), « Ancienne intégration »
# (un chemin qui répond 500). Ils sont posés JUSTE AVANT le volet RGPD : les deux gestes réels qui suivent — la création et
# l'anonymisation de « Régis Anonyme » — produisent leurs remises par la vraie chaîne (déclencheur, pg_cron, fonction edge,
# récepteur), sans aucun geste de plus sur les données de démonstration. Convergence par présence du nom : un webhook déjà
# là n'est pas recréé, et son secret n'est jamais relu.
JETON_ADMIN_WEBHOOKS=$(sso_jeton_interne "$API" "$ANON_KEY" 'admin@p2enjoy.test' || true)
[ -n "$JETON_ADMIN_WEBHOOKS" ] || die "connexion de l'administratrice impossible pour les webhooks du seed."
WEBHOOKS_SEED=(
	'Tableur commercial|https://webhook-sink:8443/crm/tableur|-|["card.created","card.step_changed","card.owner_changed","card.archived","card.trashed","card.restored","contact.created","contact.updated","contact.deleted"]'
	'Automate Refonte|https://webhook-sink:8443/crm/refonte|5eed0000-0000-4000-8000-000000000034|["card.created","card.step_changed"]'
	'Ancienne intégration|https://webhook-sink:8443/statut/500/ancienne|-|["contact.created"]'
)
for entree in "${WEBHOOKS_SEED[@]}"; do
	IFS='|' read -r nom_webhook url_webhook channel_webhook evenements_webhook <<<"$entree"
	code=$(api GET "/rest/v1/webhook_endpoints?select=id&workspace_id=eq.$WS_ID&name=eq.$(jq -rn --arg n "$nom_webhook" '$n|@uri')")
	attendu "$code" "lecture du webhook « $nom_webhook »" 200
	[ "$(jq -r 'length' "$CORPS")" = "0" ] || continue
	code=$(api_jeton "$JETON_ADMIN_WEBHOOKS" POST /rest/v1/rpc/create_webhook_endpoint \
		-d "$(jq -nc --arg ws "$WS_ID" --arg n "$nom_webhook" --arg u "$url_webhook" --arg c "$channel_webhook" \
			--argjson e "$evenements_webhook" \
			'{p_workspace: $ws, p_name: $n, p_url: $u, p_events: $e} + (if $c == "-" then {} else {p_channel: $c} end)')")
	attendu "$code" "création du webhook « $nom_webhook »" 200
done

# --- Le volet RGPD d'un contact — CRM-072 T3, docs/SPEC-seed.md §26 -----------------------------------------------------
# @spec CRM-072 (docs/BACKLOG.md) — tranche T3 ; docs/SPEC-audit.md §7, §10 ; docs/JOURNAL.md décisions 725, 726 et 732
# « Régis Anonyme » est créé, exporté puis anonymisé par les VRAIES fonctions, sous le jeton de Camille, administratrice :
# c'est ce qui inscrit au journal un export et une anonymisation, et ce qui donne à la fiche un contact anonymisé à montrer.
# Convergence par présence : un contact déjà anonymisé n'est ni recréé ni réexporté — l'anonymisation est définitive.
CONTACT_RGPD='5eed0000-0000-4000-8000-0000000000a9'
code=$(api GET "/rest/v1/contacts?select=anonymized_at&id=eq.$CONTACT_RGPD")
attendu "$code" "lecture du contact « Régis Anonyme »" 200
if [ "$(jq -r 'length' "$CORPS")" = "0" ]; then
	code=$(api_jeton "$JETON_ADMIN_ACTIVITES" POST /rest/v1/contacts -H 'Prefer: return=representation' \
		-d "$(jq -nc --arg id "$CONTACT_RGPD" --arg ws "$WS_ID" \
			'{id: $id, workspace_id: $ws, full_name: "Régis Anonyme", email: "regis.anonyme@exemple.test",
			  phone: "+33 6 12 34 56 78", role_title: "Directeur des achats"}')")
	attendu "$code" "création du contact « Régis Anonyme »" 201
fi
code=$(api GET "/rest/v1/contacts?select=anonymized_at&id=eq.$CONTACT_RGPD")
if [ "$(jq -r '.[0].anonymized_at // "null"' "$CORPS")" = 'null' ]; then
	code=$(api_jeton "$JETON_ADMIN_ACTIVITES" POST /rest/v1/rpc/export_contact -d "$(jq -nc --arg c "$CONTACT_RGPD" '{p_contact: $c}')")
	attendu "$code" "export des données de « Régis Anonyme »" 200
	[ "$(jq -r '.contact.email' "$CORPS")" = 'regis.anonyme@exemple.test' ] || die "l'export de « Régis Anonyme » ne porte pas
        son adresse (docs/SPEC-audit.md §7.1)."
	code=$(api_jeton "$JETON_ADMIN_ACTIVITES" POST /rest/v1/rpc/anonymize_contact \
		-d "$(jq -nc --arg c "$CONTACT_RGPD" '{p_contact: $c, p_confirmation: "Régis Anonyme"}')")
	attendu "$code" "anonymisation de « Régis Anonyme »" 200 204
fi
info "RGPD : « Régis Anonyme » exporté puis anonymisé par les vraies fonctions — CRM-072, docs/SPEC-seed.md §26"

# --- Les remises des webhooks, produites par la vraie chaîne — CRM-073 T3, docs/SPEC-seed.md §34 -----------------------
# @spec CRM-073 (docs/BACKLOG.md) — tranche T3 ; docs/SPEC-webhooks.md §2, §5.2, §8
# Le volet RGPD vient d'émettre `contact.created` et `contact.deleted`. La tâche `pg_cron` de la minute réveille la fonction
# edge, qui remet au récepteur local. Le seed ATTEND, au plus trois minutes, que « Tableur commercial » ait ses deux remises
# réussies et qu'« Ancienne intégration » ait essayé la sienne (500) ; puis il DÉSACTIVE « Ancienne intégration » : sa
# remise reste en attente, son premier échec lisible, et l'état final est le même à chaque passage. Sur un rejeu, aucune
# nouvelle remise ne naît (le volet RGPD converge par présence) : l'attente est alors immédiate.
attente_webhooks=0
while :; do
	remises_tableur=$(curl -s "$API/rest/v1/webhook_deliveries?select=status,endpoint:webhook_endpoints!inner(name)&endpoint.name=eq.Tableur%20commercial&workspace_id=eq.$WS_ID" \
		-H "apikey: $SERVICE_ROLE_KEY" -H "Authorization: Bearer $SERVICE_ROLE_KEY" | jq -r '[.[] | select(.status == "delivered")] | length')
	essai_ancienne=$(curl -s "$API/rest/v1/webhook_deliveries?select=last_status_code,endpoint:webhook_endpoints!inner(name,enabled)&endpoint.name=eq.Ancienne%20int%C3%A9gration&workspace_id=eq.$WS_ID" \
		-H "apikey: $SERVICE_ROLE_KEY" -H "Authorization: Bearer $SERVICE_ROLE_KEY" \
		| jq -r 'if length == 0 then "aucune" elif (.[0].endpoint.enabled | not) then "close" elif any(.[]; .last_status_code == 500) then "essayee" else "attente" end')
	{ [ "$remises_tableur" -ge 2 ] && { [ "$essai_ancienne" = "essayee" ] || [ "$essai_ancienne" = "close" ]; }; } && break
	attente_webhooks=$((attente_webhooks + 5))
	[ "$attente_webhooks" -le 180 ] || die "les remises des webhooks du seed ne sont pas venues en trois minutes (Tableur
        commercial : $remises_tableur réussie(s) sur 2, Ancienne intégration : $essai_ancienne). La fonction edge
        « webhooks » et le récepteur « webhook-sink » sont-ils démarrés ? (docs/SPEC-webhooks.md §8)"
	sleep 5
done
code=$(api_jeton "$(sso_jeton_interne "$API" "$ANON_KEY" 'admin@p2enjoy.test')" PATCH \
	"/rest/v1/webhook_endpoints?workspace_id=eq.$WS_ID&name=eq.Ancienne%20int%C3%A9gration&enabled=is.true" \
	-H 'Prefer: return=minimal' -d '{"enabled": false}')
attendu "$code" "désactivation du webhook « Ancienne intégration »" 204
info "Webhooks : trois, dont un limité à « Refonte » et un désactivé ; remises produites par la vraie chaîne jusqu'au récepteur local — CRM-073, docs/SPEC-seed.md §34"

# --- Les rattachements multiples — CRM-111 T8, docs/SPEC-seed.md §36 -------------------------------------------------------
# @spec CRM-111 (docs/BACKLOG.md) — tranche T8.1 ; docs/SPEC-rattachements.md §12 (les cinq situations), §5 (les gestes)
# PAR LES VRAIES FONCTIONS (CLAUDE.md §8) : `creer_affaire`, `attach_card`, `move_card`, `snooze_card`, et les écritures
# REST de la fiche (en-tête, formulaire, archivage), sous les jetons des personnes qui les font. Convergence par
# présence : une affaire est retrouvée par son titre dans son channel de naissance, un rattachement par son channel, et un
# geste n'est rejoué que si l'état n'est pas encore celui du §36.1.
echo
say "8 untricies. Rattachements multiples"

JETON_ADMIN_RM=$(sso_jeton_interne "$API" "$ANON_KEY" 'admin@p2enjoy.test' || true)
JETON_VIEWER_RM=$(sso_jeton_interne "$API" "$ANON_KEY" 'viewer@p2enjoy.test' || true)
[ -n "$JETON_ADMIN_RM" ] && [ -n "$JETON_VIEWER_RM" ] || die "connexion d'un compte du jeu
        impossible : les rattachements s'écrivent sous le jeton de Camille et se relisent sous celui de Farida
        (docs/SPEC-seed.md §36.2)."

RM_GRANDS_COMPTES='5eed0000-0000-4000-8000-000000000032'
RM_REFONTE='5eed0000-0000-4000-8000-000000000034'
RM_MAINTENANCE='5eed0000-0000-4000-8000-000000000035'
RM_CAMILLE='5eed0000-0000-4000-8000-000000000011'
RM_DRISS='5eed0000-0000-4000-8000-000000000012'
RM_RELANCE='5eed0000-0000-4000-8000-000000000062'
RM_NEGOCIATION='5eed0000-0000-4000-8000-000000000063'
RM_SOURCE='5eed0000-0000-4000-8000-000000000082'
RM_BUDGET='5eed0000-0000-4000-8000-000000000081'
RM_BILLETTERIE='Plateforme de billetterie — Musée des Confluences'
RM_INFOGERANCE='Infogérance applicative — Groupe Ardent'

# Rend dans RM_AFFAIRE l'affaire au titre donné, créée dans son channel de naissance si elle n'y est pas.
rm_affaire() { # $1 = jeton, $2 = channel de naissance, $3 = titre
	code=$(api GET "/rest/v1/card_placements?select=card_id,affaire:cards!inner(title,deleted_at)&channel_id=eq.$2&affaire.title=eq.$(jq -rn --arg t "$3" '$t|@uri')&affaire.deleted_at=is.null")
	attendu "$code" "lecture de l'affaire « $3 »" 200
	RM_AFFAIRE=$(jq -r '.[0].card_id // empty' "$CORPS")
	[ -n "$RM_AFFAIRE" ] && return 0
	code=$(api_jeton "$1" POST /rest/v1/rpc/creer_affaire -d "$(jq -nc --arg c "$2" --arg t "$3" '{p_channel: $c, p_titre: $t}')")
	attendu "$code" "création de l'affaire « $3 »" 200
	RM_AFFAIRE=$(jq -r '.' "$CORPS")
}
# Rend dans RM_RATTACHEMENT le rattachement de l'affaire au channel, posé par `attach_card` s'il manque.
rm_rattacher() { # $1 = affaire, $2 = channel, $3 = libellé
	code=$(api GET "/rest/v1/card_placements?select=id&card_id=eq.$1&channel_id=eq.$2")
	attendu "$code" "lecture du rattachement $3" 200
	RM_RATTACHEMENT=$(jq -r '.[0].id // empty' "$CORPS")
	[ -n "$RM_RATTACHEMENT" ] && return 0
	code=$(api_jeton "$JETON_ADMIN_RM" POST /rest/v1/rpc/attach_card -d "$(jq -nc --arg c "$1" --arg ch "$2" '{p_card: $c, p_channel: $ch}')")
	attendu "$code" "rattachement $3" 200
	RM_RATTACHEMENT=$(jq -r '.id' "$CORPS")
}
# Fait avancer le rattachement, transition déclarée par transition déclarée, jusqu'à l'étape visée.
rm_avancer() { # $1 = jeton, $2 = rattachement, $3 = libellé, puis les étapes dans l'ordre
	local jeton=$1 rattachement=$2 libelle=$3 etape courante
	shift 3
	code=$(api GET "/rest/v1/card_placements?select=current_step_id&id=eq.$rattachement")
	attendu "$code" "étape de $libelle" 200
	courante=$(jq -r '.[0].current_step_id' "$CORPS")
	# CONVERGENCE : déjà à l'étape visée, rien ne bouge ; sinon le chemin reprend APRÈS l'étape courante. Rejouer le chemin
	# entier ferait reculer puis avancer un rattachement déjà arrivé (Négociation → Relance existe), et écrirait au fil
	# deux déplacements à chaque passage (mesuré au deuxième passage).
	[ "$courante" = "${!#}" ] && return 0
	local apres=non
	for etape in "$@"; do [ "$etape" = "$courante" ] && apres=oui; done
	for etape in "$@"; do
		if [ "$apres" = oui ]; then
			[ "$etape" = "$courante" ] && apres=passe
			continue
		fi
		code=$(api_jeton "$jeton" POST /rest/v1/rpc/move_card -d "$(jq -nc --arg p "$rattachement" --arg e "$etape" '{p_placement: $p, to_step_id: $e}')")
		attendu "$code" "déplacement de $libelle" 200
		courante=$etape
	done
}
# Le responsable, le montant et la prochaine action du rattachement : le chemin de l'en-tête de la fiche.
rm_entete() { # $1 = rattachement, $2 = responsable, $3 = montant, $4 = prochaine action, $5 = libellé
	code=$(api_jeton "$JETON_ADMIN_RM" PATCH "/rest/v1/card_placements?id=eq.$1" -H 'Prefer: return=representation' \
		-d "$(jq -nc --arg o "$2" --argjson m "$3" --arg a "$4" '{owner_id: $o, amount: $m, next_action: $a}')")
	attendu "$code" "en-tête de $5" 200
	[ "$(jq -r 'length' "$CORPS")" = "1" ] || die "l'en-tête de $5 n'a touché aucune ligne (docs/SPEC-seed.md §36.2)."
}
# La valeur d'un champ du bloc : le chemin du formulaire de la fiche (`on_conflict=placement_id,field_id`).
rm_valeur() { # $1 = affaire, $2 = rattachement, $3 = champ, $4 = valeur JSON, $5 = libellé
	code=$(api_jeton "$JETON_ADMIN_RM" POST "/rest/v1/card_field_values?on_conflict=placement_id,field_id" \
		-H 'Prefer: return=representation,resolution=merge-duplicates' \
		-d "$(jq -nc --arg c "$1" --arg p "$2" --arg f "$3" --arg wf "$WF_ID" --arg ws "$WS_ID" --argjson v "$4" \
			'{card_id: $c, placement_id: $p, field_id: $f, workflow_id: $wf, workspace_id: $ws, value: $v}')")
	attendu "$code" "valeur du bloc de $5" 200 201
}

# 1. La billetterie : la vente dans « Grands comptes », la production dans « Refonte de site » (situations 1, 4 et 5).
rm_affaire "$JETON_ADMIN_RM" "$RM_GRANDS_COMPTES" "$RM_BILLETTERIE"
RM_ID_BILLETTERIE=$RM_AFFAIRE
rm_rattacher "$RM_ID_BILLETTERIE" "$RM_GRANDS_COMPTES" "vente de la billetterie"
RM_VENTE=$RM_RATTACHEMENT
rm_rattacher "$RM_ID_BILLETTERIE" "$RM_REFONTE" "production de la billetterie"
RM_PRODUCTION=$RM_RATTACHEMENT
# Les valeurs du bloc AVANT les déplacements : la transition Relance → Négociation exige le budget (champ obligatoire).
rm_valeur "$RM_ID_BILLETTERIE" "$RM_VENTE" "$RM_SOURCE" '"salon"' "la vente de la billetterie"
rm_valeur "$RM_ID_BILLETTERIE" "$RM_VENTE" "$RM_BUDGET" '48000' "la vente de la billetterie"
rm_valeur "$RM_ID_BILLETTERIE" "$RM_PRODUCTION" "$RM_SOURCE" '"recommandation"' "la production de la billetterie"
rm_avancer "$JETON_ADMIN_RM" "$RM_VENTE" "la vente de la billetterie" "$RM_RELANCE" "$RM_NEGOCIATION"
rm_avancer "$JETON_ADMIN_RM" "$RM_PRODUCTION" "la production de la billetterie" "$RM_RELANCE"
rm_entete "$RM_VENTE" "$RM_CAMILLE" 48000 'Présenter la proposition au conservateur' "la vente de la billetterie"
rm_entete "$RM_PRODUCTION" "$RM_DRISS" 36000 'Cadrer le lot billetterie avec la DSI' "la production de la billetterie"

# 2. L'infogérance : active dans « Maintenance », archivée dans « Refonte de site », en sommeil dans « Grands comptes »
#    (situations 2 et 3).
# Driss ne fait que LIRE « Maintenance » (droit fin du §2.11) : l'administratrice crée et fait avancer, Driss est responsable.
rm_affaire "$JETON_ADMIN_RM" "$RM_MAINTENANCE" "$RM_INFOGERANCE"
RM_ID_INFOGERANCE=$RM_AFFAIRE
rm_rattacher "$RM_ID_INFOGERANCE" "$RM_MAINTENANCE" "maintenance de l'infogérance"
RM_ACTIF=$RM_RATTACHEMENT
rm_rattacher "$RM_ID_INFOGERANCE" "$RM_REFONTE" "refonte de l'infogérance"
RM_ARCHIVE=$RM_RATTACHEMENT
rm_rattacher "$RM_ID_INFOGERANCE" "$RM_GRANDS_COMPTES" "grands comptes de l'infogérance"
RM_ENDORMI=$RM_RATTACHEMENT
rm_avancer "$JETON_ADMIN_RM" "$RM_ACTIF" "la maintenance de l'infogérance" "$RM_RELANCE"
rm_entete "$RM_ACTIF" "$RM_DRISS" 9600 'Valider le périmètre des astreintes' "la maintenance de l'infogérance"
code=$(api_jeton "$JETON_ADMIN_RM" PATCH "/rest/v1/card_placements?id=eq.$RM_ARCHIVE&archived_at=is.null" \
	-H 'Prefer: return=minimal' -d "$(jq -nc --arg t "$(date -u +%Y-%m-%dT%H:%M:%SZ)" '{archived_at: $t}')")
attendu "$code" "archivage du rattachement « Refonte de site » de l'infogérance" 204
code=$(api_jeton "$JETON_ADMIN_RM" POST /rest/v1/rpc/snooze_card \
	-d "$(jq -nc --arg p "$RM_ENDORMI" --arg u "$(date -u -d '+30 days' +%Y-%m-%dT09:00:00Z)" '{p_placement: $p, until: $u}')")
attendu "$code" "sommeil du rattachement « Grands comptes » de l'infogérance" 200

# 3. Vérifier l'état final (§36.3), sous la clé de service, puis la lecture de la lectrice.
code=$(api GET "/rest/v1/card_placements?select=channel_id,current_step_id,owner_id,amount,archived_at,snoozed_until&card_id=in.($RM_ID_BILLETTERIE,$RM_ID_INFOGERANCE)")
attendu "$code" "relecture des rattachements multiples" 200
rm_etat=$(jq -r --arg gc "$RM_GRANDS_COMPTES" --arg rf "$RM_REFONTE" --arg mt "$RM_MAINTENANCE" '
	[ .[] | (if .channel_id == $gc then "gc" elif .channel_id == $rf then "rf" elif .channel_id == $mt then "mt" else "?" end)
	        + ":" + .current_step_id[-2:] + ":" + ((.amount // 0) | tonumber | floor | tostring)
	        + ":" + (if .archived_at != null then "archive" elif .snoozed_until != null then "sommeil" else "actif" end) ]
	| sort | join(" ")' "$CORPS")
[ "$rm_etat" = "gc:61:0:sommeil gc:63:48000:actif mt:62:9600:actif rf:61:0:archive rf:62:36000:actif" ] \
	|| die "les rattachements multiples ne sont pas ceux du §36.1 de docs/SPEC-seed.md : $rm_etat"
code=$(api GET "/rest/v1/card_field_values?select=value&field_id=eq.$RM_SOURCE&card_id=eq.$RM_ID_BILLETTERIE&order=value")
attendu "$code" "relecture des valeurs de bloc de la billetterie" 200
[ "$(jq -c '[.[].value]' "$CORPS")" = '["recommandation","salon"]' ] \
	|| die "les deux valeurs de bloc de la billetterie diffèrent du §36.1 : $(head -c 200 "$CORPS")"
code=$(api_jeton "$JETON_VIEWER_RM" GET "/rest/v1/card_placements?select=channel_id&card_id=eq.$RM_ID_BILLETTERIE")
attendu "$code" "lecture de la billetterie par la lectrice" 200
[ "$(jq -c '[.[].channel_id]' "$CORPS")" = "[\"$RM_REFONTE\"]" ] \
	|| die "la lectrice doit lire la billetterie par « Refonte de site » seulement (§36.1, situation 5) : $(head -c 200 "$CORPS")"
info "Rattachements multiples : la billetterie dans deux tracks, l'infogérance active, archivée et en sommeil — CRM-111, docs/SPEC-seed.md §36"

say "8 duotricies. Mails préparés"
# @spec CRM-128 (docs/BACKLOG.md) — tranche T5 : deux mails préparés EN ATTENTE pour Camille, préparés comme le connecteur
#       les prépare, et un troisième écarté — docs/SPEC-seed.md §37 ; docs/SPEC-mails-prepares.md §7 ; décision 829
#
# LE JETON EST CELUI DU CONNECTEUR, PAR SES REVENDICATIONS : `iss = p2enjoy-crm/mcp` et `canal = mcp`, signé par
# `JWT_SECRET`, exactement comme `mcp/crm_mcp/jeton_interne.py` le frappe — la base inscrit donc l'origine `mcp`. Les
# mails passent par la vraie fonction, `prepare_email`, et l'écart par `discard_email_draft`. Rien n'est mis en file.
# IDEMPOTENT : un mail de même objet, en attente ou écarté, n'est pas repréparé.
mp_b64url() { openssl base64 -A | tr '+/' '-_' | tr -d '='; }
mp_jeton_connecteur() { # $1 = sujet
	local maintenant entete charge signature
	maintenant=$(date +%s)
	entete=$(printf '{"alg":"HS256","typ":"JWT"}' | mp_b64url)
	charge=$(printf '{"iss":"p2enjoy-crm/mcp","sub":"%s","role":"authenticated","aud":"authenticated","iat":%d,"exp":%d,"canal":"mcp"}' \
		"$1" "$maintenant" "$((maintenant + 300))" | mp_b64url)
	signature=$(printf '%s.%s' "$entete" "$charge" \
		| openssl dgst -sha256 -hmac "$(env_get "$ENV_FILE" JWT_SECRET)" -binary | mp_b64url)
	printf '%s.%s.%s' "$entete" "$charge" "$signature"
}
JETON_CONNECTEUR_MP=$(mp_jeton_connecteur "$RM_CAMILLE")
MP_AFFAIRE_DEVIS='5eed0000-0000-4000-8000-0000000000c1'
code=$(api GET "/rest/v1/mail_messages?select=id&card_id=eq.$MP_AFFAIRE_DEVIS&subject=eq.$(jq -rn --arg s 'Demande de devis — refonte' '$s|@uri')&limit=1")
attendu "$code" "lecture du message auquel le mail préparé répond" 200
MP_MESSAGE=$(jq -r '.[0].id // empty' "$CORPS")
[ -n "$MP_MESSAGE" ] || die "le message « Demande de devis — refonte » manque à « Refonte du site vitrine » (§37)."

mp_preparer() { # $1 = affaire, $2 = objet, $3 = corps, $4 = réponse (facultative), $5 = copie (facultative)
	code=$(api GET "/rest/v1/mail_drafts?select=id&card_id=eq.$1&subject=eq.$(jq -rn --arg s "$2" '$s|@uri')")
	attendu "$code" "lecture du mail préparé « $2 »" 200
	MP_ID=$(jq -r '.[0].id // empty' "$CORPS")
	[ -n "$MP_ID" ] && return 0
	local corps
	corps=$(jq -n --arg a "$1" --arg o "$2" --arg c "$3" --arg r "${4:-}" --arg cc "${5:-}" '
		{p_card_id: $a, p_to: ["dsi@sogexia.example"], p_subject: $o, p_body_text: $c}
		+ (if $r == "" then {} else {p_in_reply_to_message_id: $r} end)
		+ (if $cc == "" then {} else {p_cc: [$cc]} end)')
	code=$(api_jeton "$JETON_CONNECTEUR_MP" POST /rest/v1/rpc/prepare_email -d "$corps")
	attendu "$code" "préparation du mail « $2 » sous le jeton du connecteur" 200
	MP_ID=$(jq -r '.' "$CORPS")
}
mp_preparer "$RM_ID_BILLETTERIE" 'Billetterie : proposition de calendrier' \
	"Bonjour,

Voici le calendrier que nous proposons pour la plateforme de billetterie : cadrage en décembre, mise en ligne avant la saison.

Camille Aubert" '' 'achats@sogexia.example'
mp_preparer "$MP_AFFAIRE_DEVIS" 'Re: Demande de devis — refonte' \
	"Bonjour,

Merci pour votre demande : notre devis suit sous huit jours.

Camille Aubert" "$MP_MESSAGE"
mp_preparer "$MP_AFFAIRE_DEVIS" 'Relance trop tôt' "Bonjour, avez-vous pu lire notre proposition ?"
code=$(api GET "/rest/v1/mail_drafts?select=status&id=eq.$MP_ID")
attendu "$code" "état du mail préparé à écarter" 200
if [ "$(jq -r '.[0].status' "$CORPS")" = "pending" ]; then
	code=$(api_jeton "$JETON_ADMIN_RM" POST /rest/v1/rpc/discard_email_draft -d "$(jq -n --arg i "$MP_ID" '{p_draft_id: $i}')")
	attendu "$code" "écart du mail préparé « Relance trop tôt »" 204
fi

# Vérifier (§37) : deux en attente d'origine `mcp` pour Camille, un écarté, aucun envoi en file pour ces trois-là.
code=$(api GET "/rest/v1/mail_drafts?select=subject,status,origin,created_by&created_by=eq.$RM_CAMILLE&order=subject")
attendu "$code" "relecture des mails préparés" 200
mp_etat=$(jq -r '[.[] | .status + ":" + .origin] | sort | join(" ")' "$CORPS")
[ "$mp_etat" = "discarded:mcp pending:mcp pending:mcp" ] \
	|| die "les mails préparés ne sont pas ceux du §37 de docs/SPEC-seed.md : $mp_etat"
code=$(api_jeton "$JETON_VIEWER_RM" GET "/rest/v1/mail_drafts?select=id")
attendu "$code" "lecture des mails préparés par la lectrice" 200
[ "$(jq 'length' "$CORPS")" = "0" ] || die "la lectrice ne doit lire aucun mail préparé de Camille (§37)."
info "Mails préparés : deux en attente de la relecture de Camille, préparés comme le connecteur, un écarté — CRM-128, docs/SPEC-seed.md §37"

say "8 tertricies. Champs de l'affaire"
# @spec CRM-112 (docs/BACKLOG.md) — tranche T8 : cinq champs de l'affaire dont un archivé, les valeurs de quatre affaires,
#       « Négociation → Signature » qui exige `siret`, un modèle d'email qui le cite, la suggestion du scénario
#       `champ_commun` — docs/SPEC-seed.md §38 ; docs/SPEC-champs-communs.md §13 ; docs/SPEC-ia.md §14.11 ; décision 853
#
# PAR LES VRAIES ÉCRITURES (CLAUDE.md §8) : PostgREST sous le jeton de Camille, comme Réglages ▸ « Champs de l'affaire »,
# la fiche, l'éditeur de workflows et Réglages ▸ « Modèles d'emails » ; la suggestion par la vraie fonction `ai`. CONVERGENT :
# un champ par sa clé, une valeur par (affaire, champ), l'exigence par (transition, champ), le modèle par son identifiant,
# la suggestion par sa demande ; le champ archivé ne l'est qu'une fois, après avoir reçu sa valeur.
JETON_ADMIN_CC=$(sso_jeton_interne "$API" "$ANON_KEY" 'admin@p2enjoy.test' || true)
JETON_VIEWER_CC=$(sso_jeton_interne "$API" "$ANON_KEY" 'viewer@p2enjoy.test' || true)
[ -n "$JETON_ADMIN_CC" ] && [ -n "$JETON_VIEWER_CC" ] || die "connexion d'un compte du jeu impossible : les champs de
        l'affaire s'écrivent sous le jeton de Camille et se relisent sous celui de Farida (docs/SPEC-seed.md §38.2)."
CC_TRANSITION_SIGNATURE='5eed0000-0000-4000-8000-000000000073'
CC_VITRINE='5eed0000-0000-4000-8000-0000000000c1'
CC_INTRANET='5eed0000-0000-4000-8000-0000000000c4'
CC_FORMATION='5eed0000-0000-4000-8000-0000000000c7'
CC_VERTUO='5eed0000-0000-4000-8000-00000000d012'
CC_MODELE='7e11a7e0-0000-4000-8000-000000000003'

# Rend dans CC_CHAMP l'identifiant du champ de clé $1, déclaré s'il manque (le formulaire de Réglages ▸ « Champs de l'affaire »).
cc_champ() { # $1 = clé, $2 = corps JSON sans workspace_id ni clé
	code=$(api GET "/rest/v1/card_common_fields?select=id&workspace_id=eq.$WS_ID&key=eq.$1")
	attendu "$code" "lecture du champ de l'affaire « $1 »" 200
	CC_CHAMP=$(jq -r '.[0].id // empty' "$CORPS")
	[ -n "$CC_CHAMP" ] && return 0
	code=$(api_jeton "$JETON_ADMIN_CC" POST '/rest/v1/card_common_fields?select=id' -H 'Prefer: return=representation' \
		-d "$(jq -nc --arg w "$WS_ID" --arg k "$1" --argjson c "$2" '{workspace_id: $w, key: $k} + $c')")
	attendu "$code" "déclaration du champ de l'affaire « $1 »" 201
	CC_CHAMP=$(jq -r '.[0].id' "$CORPS")
}
# La valeur d'un champ de l'affaire : mise à jour de la ligne si elle existe, insertion sinon — `ecrireValeurCommune`.
cc_valeur() { # $1 = affaire, $2 = champ, $3 = valeur JSON, $4 = libellé
	code=$(api_jeton "$JETON_ADMIN_CC" PATCH "/rest/v1/card_common_field_values?card_id=eq.$1&field_id=eq.$2&select=field_id" \
		-H 'Prefer: return=representation' -d "$(jq -nc --argjson v "$3" '{value: $v}')")
	attendu "$code" "mise à jour de la valeur « $4 »" 200
	[ "$(jq -r 'length' "$CORPS")" = "1" ] && return 0
	code=$(api_jeton "$JETON_ADMIN_CC" POST '/rest/v1/card_common_field_values?select=field_id' -H 'Prefer: return=representation' \
		-d "$(jq -nc --arg c "$1" --arg f "$2" --arg w "$WS_ID" --argjson v "$3" '{card_id: $c, field_id: $f, workspace_id: $w, value: $v}')")
	attendu "$code" "écriture de la valeur « $4 »" 201
}

# 1. Les cinq champs (§38.1), dans l'ordre de la partie commune.
cc_champ 'siret' '{"label": "SIRET", "type": "text", "options": {}, "help_text": "Quatorze chiffres, sans espace", "is_listed": true, "position": 1}'
CC_SIRET=$CC_CHAMP
cc_champ 'secteur' '{"label": "Secteur", "type": "select", "is_listed": true, "position": 2, "options": {"choices": [{"key": "industrie", "label": "Industrie"}, {"key": "sante", "label": "Santé"}, {"key": "public", "label": "Secteur public"}, {"key": "services", "label": "Services"}]}}'
CC_SECTEUR=$CC_CHAMP
cc_champ 'date-signature' '{"label": "Date de signature", "type": "date", "options": {}, "position": 3}'
CC_DATE=$CC_CHAMP
cc_champ 'budget-client' '{"label": "Budget du client", "type": "money", "options": {"currency": "EUR"}, "position": 4}'
CC_BUDGET=$CC_CHAMP
cc_champ 'code-client-historique' '{"label": "Ancien code client", "type": "text", "options": {}, "position": 5}'
CC_ANCIEN=$CC_CHAMP

# 2. Les valeurs (§38.1). L'ancien code client reçoit la sienne AVANT d'être archivé, une seule fois.
code=$(api GET "/rest/v1/card_common_fields?select=archived_at&id=eq.$CC_ANCIEN")
attendu "$code" "état de l'ancien code client" 200
if [ "$(jq -r '.[0].archived_at' "$CORPS")" = "null" ]; then
	cc_valeur "$RM_ID_BILLETTERIE" "$CC_ANCIEN" '"CLI-0042"' "ancien code de la billetterie"
	code=$(api_jeton "$JETON_ADMIN_CC" PATCH "/rest/v1/card_common_fields?id=eq.$CC_ANCIEN&select=id" -H 'Prefer: return=representation' \
		-d "$(jq -nc --arg t "$(date -u +%Y-%m-%dT%H:%M:%SZ)" '{archived_at: $t}')")
	attendu "$code" "archivage de l'ancien code client" 200
fi
cc_valeur "$RM_ID_BILLETTERIE" "$CC_SIRET" '"81234567800012"' "SIRET de la billetterie"
cc_valeur "$RM_ID_BILLETTERIE" "$CC_SECTEUR" '"public"' "secteur de la billetterie"
cc_valeur "$RM_ID_BILLETTERIE" "$CC_BUDGET" '48000' "budget de la billetterie"
cc_valeur "$CC_VITRINE" "$CC_SIRET" '"79012345600021"' "SIRET de la refonte du site vitrine"
cc_valeur "$CC_VITRINE" "$CC_SECTEUR" '"services"' "secteur de la refonte du site vitrine"
cc_valeur "$CC_FORMATION" "$CC_SIRET" '"41234567800035"' "SIRET de la formation Data & IA"
cc_valeur "$CC_FORMATION" "$CC_SECTEUR" '"public"' "secteur de la formation Data & IA"
cc_valeur "$CC_FORMATION" "$CC_DATE" '"2026-10-20"' "date de signature de la formation Data & IA"
cc_valeur "$CC_FORMATION" "$CC_BUDGET" '18000' "budget de la formation Data & IA"
cc_valeur "$CC_INTRANET" "$CC_SIRET" '"21690123400019"' "SIRET de l'intranet de la Ville de Lyon"
cc_valeur "$CC_INTRANET" "$CC_SECTEUR" '"public"' "secteur de l'intranet de la Ville de Lyon"
cc_valeur "$CC_VERTUO" "$CC_SECTEUR" '"services"' "secteur du monitoring de Vertuo"

# 3. L'exigence du SIRET sur « Négociation → Signature » est posée en section 6 bis, avant la copie (décision 855).

# 4. Le modèle d'email qui cite le SIRET — Réglages ▸ « Modèles d'emails ».
code=$(api GET "/rest/v1/mail_templates?select=id&id=eq.$CC_MODELE")
attendu "$code" "lecture du modèle « SIRET pour la facturation »" 200
if [ "$(jq -r 'length' "$CORPS")" = "0" ]; then
	code=$(api_jeton "$JETON_ADMIN_CC" POST /rest/v1/mail_templates -H 'Prefer: return=minimal' \
		-d "$(jq -nc --arg id "$CC_MODELE" --arg w "$WS_ID" --arg par "$RM_CAMILLE" '{id: $id, workspace_id: $w, created_by: $par,
			name: "SIRET pour la facturation", subject: "Facturation — {{card.title}}",
			body_text: "Bonjour {{contact.full_name}},\n\nPour établir la facture de « {{card.title}} », nous retenons le SIRET {{card.field.siret}}. Merci de nous signaler toute correction.\n\nBien cordialement,"}')")
	attendu "$code" "création du modèle « SIRET pour la facturation »" 201
fi

# 5. La suggestion de l'assistant qui doublonne le SIRET — la vraie fonction et le scénario `champ_commun`.
DEMANDE_IA_CHAMP_COMMUN="Un cycle de vente aux entreprises : prospection, négociation, puis livré ou perdu. Le SIRET et la source du contact."
demande_cc_uri=$(jq -rn --arg d "$DEMANDE_IA_CHAMP_COMMUN" '$d | @uri')
code=$(api GET "/rest/v1/ai_suggestions?select=id&workspace_id=eq.$WS_ID&status=eq.in_review&request=eq.$demande_cc_uri")
attendu "$code" "lecture de la suggestion qui doublonne le SIRET" 200
if [ "$(jq -r 'length' "$CORPS")" = "0" ]; then
	flux_cc=$(curl -s -N -X POST "$API/functions/v1/ai/suggestions" \
		-H "apikey: $ANON_KEY" -H "Authorization: Bearer $JETON_ADMIN_CC" \
		-H 'Content-Type: application/json' -H 'x-ai-simulator: common_field' \
		-d "$(jq -n --arg w "$WS_ID" --arg d "$DEMANDE_IA_CHAMP_COMMUN" '{workspace_id: $w, scope: "workflow", request: $d}')")
	[ "$(printf '%s\n' "$flux_cc" | tail -n 1 | jq -r '.outcome // empty')" = "revision" ] || die "la suggestion qui doublonne le
        SIRET n'a pas reçu de révision : $(printf '%s' "$flux_cc" | head -c 300)"
	id_cc=$(printf '%s\n' "$flux_cc" | head -n 1 | jq -r '.suggestion_id')
	code=$(api GET "/rest/v1/ai_suggestion_revisions?select=defects&suggestion_id=eq.$id_cc&order=number.desc&limit=1")
	attendu "$code" "lecture de la révision qui doublonne le SIRET" 200
	[ "$(jq -r '[.[0].defects[].code] | join(",")' "$CORPS")" = "common_field" ] || die "la suggestion qui doublonne le SIRET ne
        porte pas le seul défaut common_field : $(head -c 300 "$CORPS")"
fi

# 6. Vérifier (§38.3), sous la clé de service, puis sous les jetons de Camille et de Farida.
code=$(api GET "/rest/v1/card_common_fields?select=key,archived_at&workspace_id=eq.$WS_ID&order=position")
attendu "$code" "relecture des champs de l'affaire" 200
cc_champs=$(jq -r '[.[] | .key + (if .archived_at == null then "" else ":archive" end)] | join(" ")' "$CORPS")
[ "$cc_champs" = "siret secteur date-signature budget-client code-client-historique:archive" ] \
	|| die "les champs de l'affaire ne sont pas ceux du §38.1 de docs/SPEC-seed.md : $cc_champs"
code=$(api GET "/rest/v1/card_common_field_values?select=card_id,value,champ:card_common_fields(key)&card_id=in.($RM_ID_BILLETTERIE,$CC_VITRINE,$CC_FORMATION,$CC_INTRANET,$CC_VERTUO)")
attendu "$code" "relecture des valeurs communes" 200
[ "$(jq 'length' "$CORPS")" = "13" ] || die "les valeurs communes ne sont pas les treize du §38.1 : $(head -c 300 "$CORPS")"
[ "$(jq -r --arg c "$CC_VERTUO" '[.[] | select(.card_id == $c and .champ.key == "siret")] | length' "$CORPS")" = "0" ] \
	|| die "« Refonte du monitoring — Vertuo » ne doit porter aucun SIRET (§38.1)."
# INC-381 bis / CRM-130 T4 (décision 1065) : la garde nomme les DEUX workflows que le §38.1 vise — le défaut et SA copie du seed —,
# et non un compte global de lignes. Le compte `= 2` rendait le seed non rejouable dès qu'une COPIE de plus du workflow par défaut
# existait en base (une copie qu'un harnais ou un utilisateur de développement pose : `copy_workflow_to_track` en porte
# l'exigence, §38.1), alors qu'une copie de plus n'est pas un défaut du jeu. Mesuré : copie témoin posée avant le rejeu, rc=1
# avec le compte ; le rejeu du seul seed, deux fois de suite, était déjà sans erreur et sans aucune table modifiée.
code=$(api GET "/rest/v1/workflow_transition_required_common_fields?select=transition_id,workflow_transitions!inner(workflow_id)&common_field_id=eq.$CC_SIRET")
attendu "$code" "relecture de l'exigence du SIRET" 200
[ "$(jq -r --arg d "$WF_ID" --arg c "$WF_COPIE_ID" '[.[].workflow_transitions.workflow_id] | (index($d) != null) and (index($c) != null)' "$CORPS")" = "true" ] \
	|| die "le SIRET doit être exigé vers Signature par le workflow par défaut ET par sa copie
        (§38.1, décision 855) : $(head -c 300 "$CORPS")"
code=$(api GET "/rest/v1/card_placements?select=id,current_step_id&card_id=eq.$CC_VERTUO")
attendu "$code" "rattachement du monitoring de Vertuo" 200
CC_BLOQUE_RATTACHEMENT=$(jq -r '.[0].id' "$CORPS")
CC_BLOQUE_ETAPE=$(jq -r '.[0].current_step_id' "$CORPS")
code=$(api GET "/rest/v1/workflow_transitions?select=to_step_id&id=eq.$CC_TRANSITION_SIGNATURE")
attendu "$code" "étape d'arrivée de « Négociation → Signature »" 200
CC_SIGNATURE=$(jq -r '.[0].to_step_id' "$CORPS")
code=$(api_jeton "$JETON_ADMIN_CC" POST /rest/v1/rpc/move_card \
	-d "$(jq -nc --arg p "$CC_BLOQUE_RATTACHEMENT" --arg e "$CC_SIGNATURE" '{p_placement: $p, to_step_id: $e}')")
[ "$code" != "200" ] && [ "$(jq -r '.message // empty' "$CORPS")" = "missing_required_fields" ] \
	|| die "« Refonte du monitoring — Vertuo » doit être bloquée vers Signature par le SIRET (§38.3) : $code $(head -c 200 "$CORPS")"
code=$(api GET "/rest/v1/card_placements?select=current_step_id&id=eq.$CC_BLOQUE_RATTACHEMENT")
attendu "$code" "relecture de l'étape du monitoring de Vertuo" 200
[ "$(jq -r '.[0].current_step_id' "$CORPS")" = "$CC_BLOQUE_ETAPE" ] || die "le monitoring de Vertuo a quitté son étape (§38.3)."
code=$(api_jeton "$JETON_VIEWER_CC" GET "/rest/v1/card_common_field_values?select=field_id&card_id=eq.$RM_ID_BILLETTERIE")
attendu "$code" "lecture des valeurs de la billetterie par la lectrice" 200
[ "$(jq 'length' "$CORPS")" = "4" ] || die "la lectrice doit lire les quatre valeurs de la billetterie (§38.3) : $(head -c 200 "$CORPS")"
code=$(api_jeton "$JETON_VIEWER_CC" PATCH "/rest/v1/card_common_field_values?card_id=eq.$RM_ID_BILLETTERIE&field_id=eq.$CC_SIRET&select=field_id" \
	-H 'Prefer: return=representation' -d '{"value": "00000000000000"}')
if [ "$code" = "200" ]; then
	[ "$(jq 'length' "$CORPS")" = "0" ] || die "la lectrice a écrit le SIRET de la billetterie (§38.3)."
else
	attendu "$code" "écriture du SIRET par la lectrice, refusée" 401 403
fi
info "Champs de l'affaire : cinq champs dont un archivé, treize valeurs, le SIRET exigé vers Signature, un modèle, une suggestion — CRM-112, docs/SPEC-seed.md §38"

# --- La corbeille de l'inbox : effacé avec sa boîte, effacé puis restauré — CRM-138 T5, docs/SPEC-seed.md §45 ----------
# @spec CRM-138 (docs/BACKLOG.md) — tranche T5 : deux courriers RÉELLEMENT soumis par Léo Marchand et relevés par mail-sync,
#       puis effacés et restaurés par `delete_message` et `restore_message` sous le jeton de Camille, comme l'écran ; le
#       déplacement dans la corbeille de la boîte fait par le vrai mail-sync contre Stalwart (route `trash-moves/flush`)
#       (docs/SPEC-mail-subsystem.md §29.9 ; docs/SPEC-seed.md §45 ; CLAUDE.md §8)
#
# POURQUOI ICI, APRÈS LE §36 (INC-358) : le courrier restauré est classé dans l'affaire « Plateforme de billetterie —
# Musée des Confluences », que les rattachements multiples (§36) créent. Placée avant eux, la section passait sur une
# base déjà seedée et s'arrêtait sur une base remise à zéro. Elle reste avant le §46, qui doit trouver tous les mails.
#
# LE COURRIER RESTAURÉ PART DE LA BOÎTE DE DRISS, comme les autres courriers classés du seed : il reste visible, et un
# expéditeur de `sogexia.example` aurait fait grandir la recherche « sogexia » (le défaut du §44, réparé par 7745a15a).
# Camille OUVRE le message avant de l'effacer, comme à l'écran : il est marqué lu sous son jeton, et ses non-lus ne
# changent pas.
# REJOUABLE : des `Message-ID` fixes ; un message déjà effacé ne l'est pas deux fois ; la restauration ne se rejoue pas si
# le fil de l'affaire porte déjà son « Message restauré ».
MSGID_CORBEILLE_BOITE='seed-corbeille-boite@sogexia.example'
MSGID_CORBEILLE_RESTAURE='seed-corbeille-restaure@p2enjoy.test'
OBJET_CORBEILLE_BOITE='Offre de partenariat — salon Numérique Lyon'
OBJET_CORBEILLE_RESTAURE='Billetterie — calendrier des expositions 2027'
CAMILLE_CORBEILLE=5eed0000-0000-4000-8000-000000000011

service_get() { # $1 = chemin et requête
	curl -s "$API/rest/v1/$1" -H "apikey: $SERVICE_ROLE_KEY" -H "Authorization: Bearer $SERVICE_ROLE_KEY"
}
message_corbeille() { # $1 = Message-ID sans chevrons
	service_get "mail_messages?select=id,card_id,deleted_at,deleted_by&rfc822_message_id=eq.%3C$1%3E"
}
relever_compte() { # $1 = compte entrant
	docker compose exec -T -e JETON="$MAIL_SYNC_TOKEN" -e COMPTE="$1" mail-sync python -c '
import os, urllib.error, urllib.request
r = urllib.request.Request("http://localhost:8080/internal/v1/inbound-accounts/" + os.environ["COMPTE"] + "/poll",
                           data=b"", method="POST")
r.add_header("Authorization", "Bearer " + os.environ["JETON"])
try:
    with urllib.request.urlopen(r, timeout=300) as s:
        print(s.read().decode(), end="")
except urllib.error.HTTPError as e:
    print(e.read().decode(), end="")
' 2>/dev/null
}

CARD_BILLETTERIE_CORBEILLE=$(service_get "cards?select=id,email_local_part&title=eq.$(jq -rn --arg t 'Plateforme de billetterie — Musée des Confluences' '$t|@uri')")
CARD_BILLETTERIE_ID=$(echo "$CARD_BILLETTERIE_CORBEILLE" | jq -r '.[0].id // empty')
CARD_BILLETTERIE_LOCAL=$(echo "$CARD_BILLETTERIE_CORBEILLE" | jq -r '.[0].email_local_part // empty')
[ -n "$CARD_BILLETTERIE_ID" ] && [ -n "$CARD_BILLETTERIE_LOCAL" ] \
	|| die "l'affaire « Plateforme de billetterie — Musée des Confluences » ou son adresse est absente : le §45 en dépend."
compte_camille=$(service_get "mail_inbound_accounts?select=id&owner_id=eq.$CAMILLE_CORBEILLE&order=created_at&limit=1" | jq -r '.[0].id // empty')
[ -n "$compte_camille" ] || die "la boîte de Camille est absente : le §2.17 la pose avant le §45."

if [ "$(message_corbeille "$MSGID_CORBEILLE_BOITE" | jq -r 'length')" = 0 ] \
	|| [ "$(message_corbeille "$MSGID_CORBEILLE_RESTAURE" | jq -r 'length')" = 0 ]; then
	envoi_corbeille=$(docker compose exec -T \
		-e DEST_BOITE="admin@$PERSONAL_DOMAIN" -e DEST_CARD="$CARD_BILLETTERIE_LOCAL@$INBOUND_DOMAIN" \
		-e MDP="$MAILBOX_PASSWORD" -e EXPEDITEUR="$CORRESPONDANT" \
		-e MSGID_BOITE="$MSGID_CORBEILLE_BOITE" -e MSGID_RESTAURE="$MSGID_CORBEILLE_RESTAURE" \
		-e OBJET_BOITE="$OBJET_CORBEILLE_BOITE" -e OBJET_RESTAURE="$OBJET_CORBEILLE_RESTAURE" \
		mail-sync python -c '
import os, smtplib
from email.message import EmailMessage
from email.utils import formataddr

def composer(destinataire, identifiant, objet, corps):
    message = EmailMessage()
    message["From"] = formataddr(("Léo Marchand", os.environ["EXPEDITEUR"]))
    message["To"] = destinataire
    message["Subject"] = objet
    message["Message-ID"] = "<" + identifiant + ">"
    message.set_content(corps)
    return message

session = smtplib.SMTP("stalwart", 587, timeout=60)
session.ehlo()
session.login(os.environ["EXPEDITEUR"], os.environ["MDP"])
session.send_message(composer(os.environ["DEST_BOITE"], os.environ["MSGID_BOITE"], os.environ["OBJET_BOITE"],
    "Bonjour,\n\nSogexia sera présente au salon Numérique Lyon et cherche des partenaires pour son stand. Seriez-vous "
    "intéressés ?\n\nBien cordialement,\nLéo Marchand"))
session.quit()
interne = composer(os.environ["DEST_CARD"], os.environ["MSGID_RESTAURE"], os.environ["OBJET_RESTAURE"],
    "Bonjour,\n\nVoici le calendrier des expositions 2027, pour caler l’ouverture de la billetterie en ligne.\n\n"
    "Bien à vous,\nDriss Lemoine")
interne.replace_header("From", formataddr(("Driss Lemoine", "bizdev@p2enjoy.test")))
session = smtplib.SMTP("stalwart", 587, timeout=60)
session.ehlo()
session.login("bizdev@p2enjoy.test", os.environ["MDP"])
session.send_message(interne)
session.quit()
print("envoyes")
' 2>&1) || die "l'envoi des courriers de la corbeille a échoué : « $envoi_corbeille »"
	[ "${envoi_corbeille##*$'\n'}" = "envoyes" ] || die "l'envoi des courriers de la corbeille n'a rien confirmé : « $envoi_corbeille »"
	for _tentative in 1 2 3 4 5 6 7 8 9 10; do
		relever_compte "$compte_camille" >/dev/null
		relever_boite >/dev/null
		[ "$(message_corbeille "$MSGID_CORBEILLE_BOITE" | jq -r 'length')" = 1 ] \
			&& [ "$(message_corbeille "$MSGID_CORBEILLE_RESTAURE" | jq -r 'length')" = 1 ] && break
		sleep 3
	done
fi
[ "$(message_corbeille "$MSGID_CORBEILLE_BOITE" | jq -r 'length')" = 1 ] \
	|| die "le courrier « $OBJET_CORBEILLE_BOITE » n'est pas arrivé dans la boîte de Camille : mail-sync et Stalwart tournent-ils ?"
[ "$(message_corbeille "$MSGID_CORBEILLE_RESTAURE" | jq -r '.[0].card_id // empty')" = "$CARD_BILLETTERIE_ID" ] \
	|| die "le courrier « $OBJET_CORBEILLE_RESTAURE » devait être classé dans l'affaire du Musée des Confluences : $(message_corbeille "$MSGID_CORBEILLE_RESTAURE" | jq -c '.')"
ID_CORBEILLE_BOITE=$(message_corbeille "$MSGID_CORBEILLE_BOITE" | jq -r '.[0].id')
ID_CORBEILLE_RESTAURE=$(message_corbeille "$MSGID_CORBEILLE_RESTAURE" | jq -r '.[0].id')

JETON_CAMILLE_CORBEILLE=$(sso_jeton_interne "$API" "$ANON_KEY" 'admin@p2enjoy.test' || true)
[ -n "$JETON_CAMILLE_CORBEILLE" ] || die "connexion de Camille impossible : le §45 efface et restaure sous son jeton."
rpc_camille() { # $1 = fonction, $2 = corps JSON
	curl -s -o "$CORPS" -w '%{http_code}' -X POST "$API/rest/v1/rpc/$1" \
		-H "apikey: $ANON_KEY" -H "Authorization: Bearer $JETON_CAMILLE_CORBEILLE" -H 'Content-Type: application/json' -d "$2"
}

# 1. EFFACÉ AVEC LA CASE, puis déplacé par le vrai mail-sync dans la corbeille de la boîte de Camille.
if [ "$(message_corbeille "$MSGID_CORBEILLE_BOITE" | jq -r '.[0].deleted_at // empty')" = "" ]; then
	code=$(rpc_camille delete_message "$(jq -nc --arg m "$ID_CORBEILLE_BOITE" '{p_message_id: $m, p_also_mailbox: true}')")
	attendu "$code" "effacement avec la case de « $OBJET_CORBEILLE_BOITE » (§45)" 200
fi
for _tentative in 1 2 3 4 5; do
	[ "$(service_get "mail_trash_moves?select=state&message_id=eq.$ID_CORBEILLE_BOITE" | jq -r 'map(.state) | join(",")')" = "done" ] && break
	docker compose exec -T -e JETON="$MAIL_SYNC_TOKEN" mail-sync python -c '
import os, urllib.request
r = urllib.request.Request("http://localhost:8080/internal/v1/trash-moves/flush", data=b"", method="POST")
r.add_header("Authorization", "Bearer " + os.environ["JETON"])
urllib.request.urlopen(r, timeout=180).read()
' >/dev/null 2>&1 || true
	sleep 2
done
deplacement_corbeille=$(service_get "mail_trash_moves?select=state,last_error&message_id=eq.$ID_CORBEILLE_BOITE" | jq -c '.')
[ "$(echo "$deplacement_corbeille" | jq -r 'map(.state) | join(",")')" = "done" ] \
	|| die "le déplacement de « $OBJET_CORBEILLE_BOITE » dans la corbeille de la boîte n'est pas fait : $deplacement_corbeille. Les migrations 180 et 181 sont-elles appliquées, l'image mail-sync reconstruite, Stalwart démarré ?"
[ "$(message_corbeille "$MSGID_CORBEILLE_BOITE" | jq -r '.[0].deleted_by // empty')" = "$CAMILLE_CORBEILLE" ] \
	|| die "« $OBJET_CORBEILLE_BOITE » devait être effacé par Camille (§45)."

# 2. EFFACÉ SANS LA CASE, PUIS RESTAURÉ : le fil de l'affaire raconte les deux gestes, une seule fois.
evenements_corbeille() { # $1 = type
	service_get "card_events?select=id&card_id=eq.$CARD_BILLETTERIE_ID&type=eq.$1&payload->>message_id=eq.$ID_CORBEILLE_RESTAURE" | jq -r 'length'
}
if [ "$(evenements_corbeille mail_restored)" = 0 ]; then
	if [ "$(message_corbeille "$MSGID_CORBEILLE_RESTAURE" | jq -r '.[0].deleted_at // empty')" = "" ]; then
		code=$(rpc_camille mark_messages_read "$(jq -nc --arg m "$ID_CORBEILLE_RESTAURE" '{p_message_ids: [$m]}')")
		attendu "$code" "lecture par Camille de « $OBJET_CORBEILLE_RESTAURE » avant son effacement (§45)" 200
		code=$(rpc_camille delete_message "$(jq -nc --arg m "$ID_CORBEILLE_RESTAURE" '{p_message_id: $m}')")
		attendu "$code" "effacement sans la case de « $OBJET_CORBEILLE_RESTAURE » (§45)" 200
	fi
	code=$(rpc_camille restore_message "$(jq -nc --arg m "$ID_CORBEILLE_RESTAURE" '{p_message_id: $m}')")
	attendu "$code" "restauration de « $OBJET_CORBEILLE_RESTAURE » (§45)" 200
fi
[ "$(message_corbeille "$MSGID_CORBEILLE_RESTAURE" | jq -r '.[0].deleted_at // empty')" = "" ] \
	|| die "« $OBJET_CORBEILLE_RESTAURE » devait être restauré (§45)."
[ "$(evenements_corbeille mail_deleted)" = 1 ] && [ "$(evenements_corbeille mail_restored)" = 1 ] \
	|| die "le fil de l'affaire du Musée des Confluences doit porter UN « Message effacé » et UN « Message restauré » pour « $OBJET_CORBEILLE_RESTAURE » — mesuré : $(evenements_corbeille mail_deleted) et $(evenements_corbeille mail_restored) (§45)."
info "Corbeille de l'inbox : « $OBJET_CORBEILLE_BOITE » effacé avec la case et déplacé dans la corbeille de la boîte ; « $OBJET_CORBEILLE_RESTAURE » effacé puis restauré dans son affaire — CRM-138, docs/SPEC-seed.md §45"

# --- Le journal d'audit couvre ses familles — CRM-072 T1, docs/SPEC-seed.md §25 ------------------------------------------
# @spec CRM-072 (docs/BACKLOG.md) — tranche T1 ; docs/SPEC-audit.md §4, §10 ; docs/JOURNAL.md décisions 725 et 726
# VÉRIFIÉ, JAMAIS FABRIQUÉ : `audit_log` n'a aucun chemin d'écriture cliente, et le seed n'y écrit rien. Il se remplit
# PARCE QUE le seed joue les vrais gestes après la migration 115 : les connexions LeLabs (`sign_in`), les appartenances
# qu'elles créent (`access`), les tracks, channels et workflows (`configuration`), l'activité retirée par la modération
# (`deletion`), et l'export de « Régis Anonyme » (`export`, §26). Le seed lit le journal sous la clé de service et exige
# chacune de ces familles dans l'espace. `retention` ne se démontre pas sans entrée d'un an, que rien ne doit fabriquer.
# UNE LECTURE PAR FAMILLE, `limit=1` : le journal d'un espace compte vite des milliers d'entrées, et PostgREST n'en
# rend que mille par lecture. Lire tout le journal pour en extraire les familles manquait l'unique export (mesuré).
for famille in access configuration sign_in deletion export; do
	presente=$(curl -s "$API/rest/v1/audit_log?select=id&workspace_id=eq.$WS_ID&family=eq.$famille&limit=1" \
		-H "apikey: $SERVICE_ROLE_KEY" -H "Authorization: Bearer $SERVICE_ROLE_KEY" | jq -r 'length')
	[ "$presente" = "1" ] || die "le journal d'audit de l'espace n'a aucune entrée de la famille $famille
        (docs/SPEC-audit.md §10). Une base antérieure à la migration 115 doit être reconstruite."
done
info "Journal d'audit : familles access, configuration, sign_in, deletion et export présentes, écrites par les vrais gestes — CRM-072, docs/SPEC-seed.md §25"
# --- Le manuel publié dans le bucket `manual` — CRM-117 T2, docs/SPEC-seed.md §27 ---------------------------------------
# @spec CRM-117 (docs/BACKLOG.md) — tranche T2 ; docs/SPEC-manual.md §15 (la publication, en miroir) ; décision 751
# Le manuel n'est lu que par une session, depuis le bucket privé `manual` : le seed le publie par le MÊME script qu'une
# livraison, jamais par un dépôt fabriqué ici. Un bucket déjà à jour reçoit les mêmes octets ; un objet que la source ne
# porte plus en est retiré.
"$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)/scripts/manuel/publier.sh" \
	|| die "la publication du manuel a échoué (scripts/manuel/publier.sh, docs/SPEC-manual.md §15)."
echo
info "profiles, workspaces et workspace_members sont lisibles par les trois membres du seed :"
info "le profil propre est modifiable, et seul l'admin gère les memberships (CRM-022)."
info "Les droits fins sont OPPOSABLES depuis CRM-012 : le viewer ne voit que 3 des 4 tracks."
info "tracks, channels, workflow_nodes_catalog, workflows, workflow_steps, workflow_transitions,"
info "form_fields, form_field_rules et workflow_transition_required_fields sont lisibles par un"
info "membre du workspace, et par lui seul (CRM-020, CRM-021, CRM-030, CRM-031, CRM-035, CRM-018)."
info "cards applique les droits fins DÈS SA PREMIÈRE LIGNE (CRM-040) : le viewer ne voit aucune"
info "card de « Grands comptes », dont le track lui est fermé. « Prospection » porte enfin des"
info "cards, sur le workflow DÉRIVÉ — CRM-046, docs/SPEC-seed.md §9.2 et §9.3. CRM-019 ferme INC-046 :"
info "un changement légitime passe par change_channel_workflow ; le PATCH direct reste refusé."
info "workflow_derivations expose la divergence d'une copie, en lecture seule (CRM-032)."
info "Preuves du seed : scripts/verify-seed.sh — tracks : scripts/verify-tracks.sh"
info "channels : scripts/verify-channels.sh — catalogue : scripts/verify-catalogue.sh"
info "workflows : scripts/verify-workflows.sh — copie : scripts/verify-copie-workflow.sh"
info "champs de formulaire : scripts/verify-champs-formulaire.sh — cards : scripts/verify-cards.sh"
info "commentaires : scripts/verify-commentaires.sh — jeu de démonstration : scripts/verify-seed-demo.sh"
info "identités et memberships : scripts/verify-identites.sh"
# --- L'inbox : un mail transféré, un expéditeur bloqué, un expéditeur inconnu — CRM-156 T5, docs/SPEC-seed.md §49 ---------
# @spec CRM-156 (docs/BACKLOG.md) — tranche T5 : trois mails DÉPOSÉS par IMAP dans la boîte système et RELEVÉS par la vraie
#       relève de mail-sync ; le transfert à Driss et le blocage écrits par `transfer_message` et `block_sender` sous le
#       jeton de Camille, comme l'écran (docs/SPEC-mail-subsystem.md §32.12 ; docs/SPEC-seed.md §49 ; CLAUDE.md §8)
#
# AVANT LE §46, comme le §45 : la passe des pastilles doit trouver le mail de Nora.
# LA BOÎTE SYSTÈME, comme le §44, et non celle de Camille : un mail adressé à `admin@` « concerne » Camille, et son
# « Seulement moi » cesserait de montrer le vide de « Non classés » que `CRM-139` démontre (mesuré : `seulement-moi.spec`).
# L'administratrice le lit comme tout non classé de l'espace ; Driss, par le transfert. Le second mail de « Promo Flash » est
# déposé APRÈS le blocage : il naît en corbeille par le déclencheur de réception, jamais par un geste du seed.
# REJOUABLE : des `Message-ID` fixes ; un mail présent n'est pas redéposé ; le transfert et le blocage ne s'écrivent que
# s'ils manquent. Le contact de Nora n'est JAMAIS créé : la liste à vérifier doit rester à démontrer.
MSGID_INCONNU='seed-inbox-inconnu@atelier-lumen.example'
MSGID_BLOQUE_AVANT='seed-bloque-avant@promo-flash.example'
MSGID_BLOQUE_APRES='seed-bloque-apres@promo-flash.example'
ADRESSE_BLOQUEE='offres@promo-flash.example'
DRISS_INBOX=5eed0000-0000-4000-8000-000000000012

deposer_imap() { # $1 = De (formaté), $2 = Message-ID sans chevrons, $3 = objet, $4 = corps
	docker compose exec -T -e ADRESSE="systeme@$INBOUND_DOMAIN" -e MOT="$MAILBOX_PASSWORD" \
		-e DE="$1" -e MID="<$2>" -e OBJET="$3" -e CORPS_MAIL="$4" mail-sync python -c '
import email.utils, imaplib, os, time
from email.message import EmailMessage
message = EmailMessage()
message["From"] = os.environ["DE"]
message["To"] = os.environ["ADRESSE"]
message["Subject"] = os.environ["OBJET"]
message["Message-ID"] = os.environ["MID"]
message["Date"] = email.utils.formatdate()
message.set_content(os.environ["CORPS_MAIL"])
m = imaplib.IMAP4("stalwart", 143)
m.login(os.environ["ADRESSE"], os.environ["MOT"])
m.append("INBOX", "", imaplib.Time2Internaldate(time.time()), message.as_bytes())
m.logout()
print("depose")
' 2>&1
}
deposer_puis_relever() { # mêmes arguments ; dépose si absent, relève jusqu'à l'arrivée
	if [ "$(message_corbeille "$2" | jq -r 'length')" = 0 ]; then
		depot=$(deposer_imap "$1" "$2" "$3" "$4") || die "le dépôt IMAP de « $3 » a échoué : « $depot »"
		[ "${depot##*$'\n'}" = "depose" ] || die "le dépôt IMAP de « $3 » n'a rien confirmé : « $depot »"
		for _tentative in 1 2 3 4 5 6 7 8 9 10; do
			relever_boite >/dev/null
			[ "$(message_corbeille "$2" | jq -r 'length')" = 1 ] && break
			sleep 3
		done
	fi
	[ "$(message_corbeille "$2" | jq -r 'length')" = 1 ] \
		|| die "« $3 » n'est pas arrivé dans la boîte système par la relève : mail-sync et Stalwart tournent-ils ? (§49)"
}

echo
say "8 tertricies bis. Inbox : transfert, blocage, expéditeur inconnu (CRM-156)"
JETON_INBOX=$(sso_jeton_interne "$API" "$ANON_KEY" 'admin@p2enjoy.test' || true)
[ -n "$JETON_INBOX" ] || die "connexion de Camille impossible : le §49 transfère et bloque sous son jeton."

# 1. L'expéditeur inconnu, transféré à Driss.
deposer_puis_relever 'Nora Nouveau <nora.nouveau@atelier-lumen.example>' "$MSGID_INCONNU" \
	"Demande d'information — formation IA" \
	"Bonjour,

Nous aimerions former notre équipe de six personnes aux usages de l'IA générative. Proposez-vous une formation sur deux jours, au premier trimestre ?

Bien cordialement,
Nora Nouveau — Atelier Lumen"
ID_INCONNU=$(message_corbeille "$MSGID_INCONNU" | jq -r '.[0].id')
if [ "$(service_get "mail_message_transfers?select=recipient_id&message_id=eq.$ID_INCONNU&recipient_id=eq.$DRISS_INBOX" | jq -r 'length')" = 0 ]; then
	code=$(api_jeton "$JETON_INBOX" POST /rest/v1/rpc/transfer_message \
		-d "$(jq -nc --arg m "$ID_INCONNU" --arg d "$DRISS_INBOX" '{p_message_id: $m, p_recipient_id: $d}')")
	attendu "$code" "transfert à Driss de « Demande d'information — formation IA » (§49)" 200 204
fi

# 2. L'expéditeur bloqué : un mail reçu avant, le blocage, un mail relevé après.
deposer_puis_relever 'Promo Flash <offres@promo-flash.example>' "$MSGID_BLOQUE_AVANT" \
	'Promo flash : -50 % sur vos licences' \
	"Profitez de -50 % sur toutes nos licences, jusqu'à dimanche minuit."
if [ "$(service_get "mail_blocked_senders?select=address&workspace_id=eq.$WS_ID&address=eq.$ADRESSE_BLOQUEE" | jq -r 'length')" = 0 ]; then
	code=$(api_jeton "$JETON_INBOX" POST /rest/v1/rpc/block_sender \
		-d "$(jq -nc --arg w "$WS_ID" --arg a "$ADRESSE_BLOQUEE" '{p_workspace_id: $w, p_address: $a}')")
	attendu "$code" "blocage de $ADRESSE_BLOQUEE par Camille (§49)" 200
fi
deposer_puis_relever 'Promo Flash <offres@promo-flash.example>' "$MSGID_BLOQUE_APRES" \
	'Dernière chance : -60 % sur vos licences' \
	"Dernière chance : -60 % sur toutes nos licences, ce soir seulement."

# 3. Le constat, sous la clé de propriétaire.
CONSTAT_INBOX=$(psql_seed -c "select
	(select count(*) from public.mail_message_transfers where message_id = '$ID_INCONNU' and recipient_id = '$DRISS_INBOX'
	  and transferred_by = '$CAMILLE_CORBEILLE') || '|' ||
	(select count(*) from public.notifications where type = 'mail_transfer' and recipient_id = '$DRISS_INBOX'
	  and payload->>'message_id' = '$ID_INCONNU') || '|' ||
	(select count(*) from public.mail_blocked_senders where workspace_id = '$WS_ID' and address = '$ADRESSE_BLOQUEE') || '|' ||
	(select count(*) from public.mail_messages where rfc822_message_id in ('<$MSGID_BLOQUE_AVANT>', '<$MSGID_BLOQUE_APRES>')
	  and deleted_at is not null and deleted_by = '$CAMILLE_CORBEILLE' and card_id is null) || '|' ||
	(select count(*) from public.contacts where workspace_id = '$WS_ID' and lower(email) = 'nora.nouveau@atelier-lumen.example')")
IFS='|' read -r INBOX_TRANSFERT INBOX_NOTIFICATION INBOX_BLOCAGE INBOX_CORBEILLE INBOX_CONTACT <<< "$CONSTAT_INBOX"
[ "$INBOX_TRANSFERT" = "1" ] || die "le transfert de Camille à Driss manque (§49) — mesuré : $INBOX_TRANSFERT."
[ "$INBOX_NOTIFICATION" = "1" ] || die "Driss doit avoir UNE notification de transfert (§49) — mesuré : $INBOX_NOTIFICATION."
[ "$INBOX_BLOCAGE" = "1" ] || die "$ADRESSE_BLOQUEE doit être bloquée (§49) — mesuré : $INBOX_BLOCAGE."
[ "$INBOX_CORBEILLE" = "2" ] || die "les deux mails de « Promo Flash » doivent être en corbeille, effacés par Camille, non classés (§49) — mesuré : $INBOX_CORBEILLE."
[ "$INBOX_CONTACT" = "0" ] || die "Nora Nouveau ne doit pas être un contact : la liste à vérifier doit rester à démontrer (§49)."
info "Inbox : « Demande d'information — formation IA » de Nora Nouveau, expéditrice inconnue, transférée à Driss ; $ADRESSE_BLOQUEE bloquée, un mail mis à la corbeille et un relevé directement en corbeille — docs/SPEC-seed.md §49"

# --- Deux mails Spam : l'un seul, l'autre aussi Lead — CRM-159 T4, docs/SPEC-seed.md §52 -------------------------------
# @spec CRM-159 (docs/BACKLOG.md) — tranche T4 : deux mails DÉPOSÉS par IMAP dans la boîte système et RELEVÉS par la vraie
#       relève, que la VRAIE passe du §46 pastille contre le scénario `pastilles` du simulateur — Spam pour l'un, Spam et
#       Lead pour l'autre (docs/SPEC-mail-subsystem.md §31.13.8 ; docs/SPEC-seed.md §52 ; CLAUDE.md §8)
#
# AVANT LE §46, comme le §49 : la passe doit trouver ces mails. Le simulateur pose une pastille dont un mot du NOM (quatre
# lettres au moins) paraît dans l'objet ou le texte : les textes disent « spam » et « leads », et aucun autre mot d'un nom de
# pastille (`supabase/docker/ollama-simule/serveur.py`). AUCUN DRAPEAU N'EST POSÉ ICI : Spam est cachée par la migration 0193.
# REJOUABLE : des `Message-ID` fixes ; un mail présent n'est pas redéposé.
MSGID_SPAM_SEUL='seed-spam-seul@gains-express.example'
MSGID_SPAM_LEAD='seed-spam-lead@leadboost.example'
echo
say "8 tertricies ter. Deux mails Spam (CRM-159)"
deposer_puis_relever 'Gains Express <promo@gains-express.example>' "$MSGID_SPAM_SEUL" \
	'Vous avez gagné un séjour de rêve' \
	"Ce message n'est pas un spam : vous avez été tiré au sort. Réclamez votre séjour avant ce soir."
deposer_puis_relever 'LeadBoost <contact@leadboost.example>' "$MSGID_SPAM_LEAD" \
	'10 000 leads qualifiés pour votre équipe' \
	"Ce n'est pas du spam : nous vendons des fichiers de leads prêts à l'emploi, livrés sous 24 heures."
info "Deux mails Spam déposés et relevés dans la boîte système, pastillés par la passe du §46 — docs/SPEC-seed.md §52"

# --- Une réponse reçue à la seule adresse d'une affaire — CRM-160, docs/SPEC-seed.md §53 ---------------------------------
# @spec CRM-160 (docs/BACKLOG.md) — la réponse de Driss, le correspondant de démonstration (INC-087), à la proposition que
#       Camille a envoyée depuis Vertuo (§2.19 ter) : adressée à la SEULE adresse `c-*` de l'affaire, `References` portant le
#       vrai `Message-ID` de l'envoi ; DÉPOSÉE par IMAP dans la boîte système, comme le §49, et RELEVÉE par la vraie relève,
#       qui la classe par la règle 1 (docs/SPEC-mail-subsystem.md §27.7.5 ; docs/SPEC-seed.md §53 ; CLAUDE.md §8)
#
# AVANT LE §46, comme le §49 : la passe des pastilles doit trouver ce mail. Ses mots ne nomment aucune pastille (le simulateur
# en pose une dont un mot du nom paraît dans l'objet ou le texte, `supabase/docker/ollama-simule/serveur.py`).
# REJOUABLE : un `Message-ID` fixe ; un mail présent n'est pas redéposé.
MSGID_REPONSE_AFFAIRE='seed-reponse-affaire@p2enjoy.test'
CARD_REPONSE_AFFAIRE=5eed0000-0000-4000-8000-00000000d012   # Refonte du monitoring — Vertuo, Driss seul responsable
echo
say "8 tertricies quater. Une réponse reçue à la seule adresse d'une affaire (CRM-160)"
ENVOI_CAMILLE=$(service_get "mail_messages?select=rfc822_message_id&direction=eq.outbound&card_id=eq.$CARD_REPONSE_AFFAIRE&subject=eq.$(jq -rn --arg s "$OBJET_ENVOI_SEED" '$s|@uri')" \
	| jq -r '.[0].rfc822_message_id // empty')
[ -n "$ENVOI_CAMILLE" ] || die "l'envoi de Camille « $OBJET_ENVOI_SEED » manque à Vertuo : le §2.19 ter le pose pourtant (§53)."
ADRESSE_VERTUO=$(service_get "cards?select=email_local_part&id=eq.$CARD_REPONSE_AFFAIRE" | jq -r '.[0].email_local_part // empty')
[ -n "$ADRESSE_VERTUO" ] || die "Vertuo n'a pas d'adresse : le trigger de la migration 11 aurait dû la frapper (§53)."
if [ "$(message_corbeille "$MSGID_REPONSE_AFFAIRE" | jq -r 'length')" = 0 ]; then
	depot=$(docker compose exec -T -e BOITE="systeme@$INBOUND_DOMAIN" -e MOT="$MAILBOX_PASSWORD" \
		-e A="$ADRESSE_VERTUO@$INBOUND_DOMAIN" -e MID="<$MSGID_REPONSE_AFFAIRE>" -e PARENT="$ENVOI_CAMILLE" \
		-e OBJET="Re: $OBJET_ENVOI_SEED" mail-sync python -c '
import email.utils, imaplib, os, time
from email.message import EmailMessage
message = EmailMessage()
message["From"] = "Driss Lemoine <bizdev@p2enjoy.test>"
message["To"] = os.environ["A"]
message["Subject"] = os.environ["OBJET"]
message["Message-ID"] = os.environ["MID"]
# LES DEUX EN-TÊTES : c est « References » que `app.cle_fil` lit ; la réponse est alors dans le fil de l envoi.
message["In-Reply-To"] = os.environ["PARENT"]
message["References"] = os.environ["PARENT"]
message["Date"] = email.utils.formatdate()
message.set_content("Bonjour Camille,\n\nMerci pour la proposition. Le chiffrage nous convient : pouvons-nous caler un point mardi pour lancer la refonte ?\n\nDriss")
m = imaplib.IMAP4("stalwart", 143)
m.login(os.environ["BOITE"], os.environ["MOT"])
m.append("INBOX", "", imaplib.Time2Internaldate(time.time()), message.as_bytes())
m.logout()
print("depose")
' 2>&1) || die "le dépôt IMAP de la réponse à « $OBJET_ENVOI_SEED » a échoué : « $depot »"
	[ "${depot##*$'\n'}" = "depose" ] || die "le dépôt IMAP de la réponse n'a rien confirmé : « $depot »"
	for _tentative in 1 2 3 4 5 6 7 8 9 10; do
		relever_boite >/dev/null
		[ "$(message_corbeille "$MSGID_REPONSE_AFFAIRE" | jq -r 'length')" = 1 ] && break
		sleep 3
	done
fi
[ "$(message_corbeille "$MSGID_REPONSE_AFFAIRE" | jq -r '.[0].card_id // empty')" = "$CARD_REPONSE_AFFAIRE" ] \
	|| die "la réponse n'est pas relevée ni classée dans Vertuo par la règle 1 : mail-sync et Stalwart tournent-ils ? (§53)"

# L'ÉTAT EST RÉTABLI, comme au §2.19 bis : ouvrir le fil de la proposition le marque lu tout entier, et les parcours qui
# l'ouvrent laissent la réponse lue pour Camille. Rejouer le seed la remet non lue — par `mark_message_unread`, la vraie
# fonction, sous le jeton du compte administrateur ; la fonction ignore un message déjà non lu.
ID_REPONSE_AFFAIRE=$(message_corbeille "$MSGID_REPONSE_AFFAIRE" | jq -r '.[0].id')
code=$(api_admin POST /rest/v1/rpc/mark_message_unread -d "{\"p_message_id\":\"$ID_REPONSE_AFFAIRE\"}")
attendu "$code" "remise à non lu de la réponse du §53 pour le compte administrateur" 200

# Le constat, SOUS LES JETONS des trois personnes, par la colonne calculée de l'écran.
concerne_reponse() { # $1 = adresse de connexion ; rend le nombre de lignes où `concerns_me` est vraie
	local jeton
	jeton=$(sso_jeton_interne "$API" "$ANON_KEY" "$1" || true)
	[ -n "$jeton" ] || die "connexion de $1 impossible : le §53 constate sous son jeton."
	curl -s "$API/rest/v1/mail_messages?select=id&concerns_me=is.true&rfc822_message_id=eq.%3C$MSGID_REPONSE_AFFAIRE%3E" \
		-H "apikey: $ANON_KEY" -H "Authorization: Bearer $jeton" | jq -r 'length'
}
[ "$(concerne_reponse admin@p2enjoy.test)" = 1 ] || die "la réponse doit concerner Camille, qui a écrit dans le fil (§53, règle i)."
[ "$(concerne_reponse bizdev@p2enjoy.test)" = 1 ] || die "la réponse doit concerner Driss, responsable de Vertuo (§53, règle ii)."
[ "$(concerne_reponse viewer@p2enjoy.test)" = 0 ] || die "la réponse ne doit pas concerner la lectrice (§53)."
info "Réponse à « $OBJET_ENVOI_SEED », adressée à la seule adresse de Vertuo : elle concerne Camille (elle a écrit dans le fil) et Driss (responsable), pas la lectrice — docs/SPEC-seed.md §53"

# --- Les pastilles d'un mail : évaluées par le vrai chemin, corrigées à la main, une en échec — CRM-141 T2, docs/SPEC-seed.md §46
# @spec CRM-141 (docs/BACKLOG.md) — tranche T2 : les messages reçus du seed évalués par la VRAIE passe de la fonction `ai`,
#       appelée par sa route avec le secret d'appel et le scénario `pastilles` du simulateur ; une correction à la main par
#       `set_message_label` sous le jeton de Camille ; une pastille archivée encore portée ; un message en échec, que le
#       scénario `outage` fait échouer cinq fois (docs/SPEC-mail-subsystem.md §31.9 ; docs/SPEC-seed.md §46 ; CLAUDE.md §8)
#
# LE SIMULATEUR, ET JAMAIS LE SERVEUR RÉEL : le secret de développement `p2enjoy-labels-simulator` fait porter à
# l'appel de `pg_cron` l'en-tête `x-ai-simulator: labels` (migration `0184`). RÉVISÉ par INC-364 : il est posé EN TÊTE
# du seed, avant tout mail ; cette section vérifie seulement qu'il est là.
# AUCUNE LIGNE `llm` N'EST ÉCRITE À LA MAIN : la base inscrit chaque mail reçu dans la file, la passe l'évalue.
# L'ÉCHEC EST PRODUIT, PAS FABRIQUÉ : cinq passes réelles contre le scénario `outage`. Seule l'attente de l'espacement est
# abrégée — `next_attempt_at` ramené à maintenant entre deux passes —, faute de quoi le seed attendrait plus de deux heures.
# REJOUABLE : la correction et la pose sont des choix manuels idempotents ; l'archivage n'est posé qu'une fois ; un message
# déjà en échec n'est pas rejoué.
echo
say "8 quatertricies. Pastilles des mails"
[ "$(psql_seed -c "select decrypted_secret from vault.decrypted_secrets where name = 'p2enjoy-labels-simulator'")" = labels ] \
	|| die "le secret du simulateur des pastilles manque : il est posé en tête du seed (INC-364)."
SECRET_PASTILLES=$(psql_seed -c "select decrypted_secret from vault.decrypted_secrets where name = 'p2enjoy-labels-dispatch'")
[ -n "$SECRET_PASTILLES" ] || die "le secret d'appel des pastilles est absent : la migration 0184 est-elle appliquée ?"
lancer_passe_des_pastilles() { # $1 = scénario du simulateur ; rend le bilan de la passe
	curl -s -X POST "$API/functions/v1/ai/labels/evaluate" -H "apikey: $ANON_KEY" \
		-H "x-labels-dispatch: $SECRET_PASTILLES" -H "x-ai-simulator: $1"
}
pastilles_en_attente() {
	psql_seed -c "select count(*) from public.mail_label_evaluations e join public.mail_messages m on m.id = e.message_id
	              where e.state = 'pending' and m.deleted_at is null and m.workspace_id = '$WS_ID'"
}
message_par_msgid() { # $1 = Message-ID sans chevrons
	psql_seed -c "select id from public.mail_messages where rfc822_message_id = '<$1>' and workspace_id = '$WS_ID'"
}
pastille_par_nom() { # $1 = nom
	psql_seed -c "select id from public.mail_labels where workspace_id = '$WS_ID' and name = '$1'"
}

# 1. La file du seed, évaluée par la vraie passe. Plusieurs appels si la file dépasse une passe.
for _ in 1 2 3 4 5; do
	[ "$(pastilles_en_attente)" = "0" ] && break
	bilan=$(lancer_passe_des_pastilles labels)
	echo "$bilan" | jq -e '.evaluated >= 0' >/dev/null 2>&1 || die "la passe des pastilles n'a pas répondu : $bilan
        La fonction « ai » et le simulateur « ollama-simulator » sont-ils démarrés ? (docs/SPEC-ia.md §15.4)"
done

JETON_PASTILLES=$(sso_jeton_interne "$API" "$ANON_KEY" 'admin@p2enjoy.test' || true)
[ -n "$JETON_PASTILLES" ] || die "connexion de l'administratrice impossible : les corrections du §46 s'écrivent sous son jeton."
poser_pastille() { # $1 = message, $2 = pastille, $3 = true | false
	code=$(api_jeton "$JETON_PASTILLES" POST /rest/v1/rpc/set_message_label \
		-d "$(jq -nc --arg m "$1" --arg l "$2" --argjson a "$3" '{p_message_id: $m, p_label_id: $l, p_applied: $a}')")
	attendu "$code" "pose à la main d'une pastille (§46)" 200 204
}

# 2. Une correction à la main : « Demande de devis — refonte » perd « Devis / commande » et gagne « Lead ».
MSG_DEVIS=$(message_par_msgid 'seed-inbox-classe@p2enjoy.test')
[ -n "$MSG_DEVIS" ] || die "le message « Demande de devis — refonte » est absent : le §46 en dépend."
poser_pastille "$MSG_DEVIS" "$(pastille_par_nom 'Devis / commande')" false
poser_pastille "$MSG_DEVIS" "$(pastille_par_nom 'Lead')" true

# 3. Une pastille archivée encore portée : « Newsletter », posée à la main sur l'invitation, puis archivée.
MSG_INVITATION=$(message_par_msgid 'seed-corps-html@p2enjoy.test')
PASTILLE_NEWSLETTER=$(pastille_par_nom 'Newsletter')
[ -n "$MSG_INVITATION" ] && [ -n "$PASTILLE_NEWSLETTER" ] || die "l'invitation du §44 ou la pastille « Newsletter » est absente."
if [ "$(psql_seed -c "select archived_at is null from public.mail_labels where id = '$PASTILLE_NEWSLETTER'")" = "t" ]; then
	poser_pastille "$MSG_INVITATION" "$PASTILLE_NEWSLETTER" true
	code=$(api_jeton "$JETON_PASTILLES" PATCH "/rest/v1/mail_labels?id=eq.$PASTILLE_NEWSLETTER" \
		-H 'Prefer: return=minimal' -d "{\"archived_at\": \"$(date -u +%Y-%m-%dT%H:%M:%SZ)\"}")
	attendu "$code" "archivage de la pastille « Newsletter » (§46)" 204
fi

# 4. Un message en échec : « Candidature spontanée », cinq passes contre le scénario `outage`. La passe ne prend que ce qui
#    est dû ; tout le reste est fait, et la demande le remet en tête. Joué hors de la fin de minute, où `pg_cron` passerait.
MSG_CANDIDATURE=$(message_par_msgid 'seed-inbox-non-classe@p2enjoy.test')
[ -n "$MSG_CANDIDATURE" ] || die "le message « Candidature spontanée » est absent : le §46 en dépend."
if [ "$(psql_seed -c "select state from public.mail_label_evaluations where message_id = '$MSG_CANDIDATURE'")" != "failed" ]; then
	while [ "$(date -u +%S | sed 's/^0//')" -ge 40 ]; do sleep 1; done
	code=$(api_jeton "$JETON_PASTILLES" POST /rest/v1/rpc/request_label_evaluation -d "{\"p_message_id\": \"$MSG_CANDIDATURE\"}")
	attendu "$code" "demande de réévaluation (§46)" 200 204
	for _ in 1 2 3 4 5; do
		lancer_passe_des_pastilles outage >/dev/null
		psql_seed -c "update public.mail_label_evaluations set next_attempt_at = now()
		              where message_id = '$MSG_CANDIDATURE' and state = 'pending'" >/dev/null
	done
fi

# 5. Le constat, sous la clé de propriétaire.
CONSTAT=$(psql_seed -c "select
	(select count(*) from public.mail_label_evaluations e join public.mail_messages m on m.id = e.message_id
	  where m.workspace_id = '$WS_ID' and m.deleted_at is null and e.state = 'done') || '|' ||
	(select state from public.mail_label_evaluations where message_id = '$MSG_CANDIDATURE') || '|' ||
	(select count(*) from public.mail_message_labels where message_id = '$MSG_DEVIS' and source = 'manual') || '|' ||
	(select count(*) from public.mail_message_labels x join public.mail_labels l on l.id = x.label_id
	  where x.message_id = '$MSG_INVITATION' and x.applied and l.archived_at is not null) || '|' ||
	(select count(*) from public.mail_message_labels x join public.mail_messages m on m.id = x.message_id
	  where m.workspace_id = '$WS_ID' and x.source = 'llm')")
IFS='|' read -r PASTILLES_FAITES PASTILLES_ECHEC PASTILLES_MAIN PASTILLES_ARCHIVEE PASTILLES_LLM <<< "$CONSTAT"
[ "$PASTILLES_ECHEC" = "failed" ] || die "« Candidature spontanée » devait finir en échec (§46) — mesuré : $PASTILLES_ECHEC."
[ "$PASTILLES_MAIN" = "2" ] || die "« Demande de devis — refonte » doit porter deux choix manuels (§46) — mesuré : $PASTILLES_MAIN."
[ "$PASTILLES_ARCHIVEE" = "1" ] || die "l'invitation doit porter la pastille archivée « Newsletter » (§46) — mesuré : $PASTILLES_ARCHIVEE."
[ "$PASTILLES_LLM" -ge 1 ] || die "aucune pastille posée par la passe : la fonction « ai » vise-t-elle le simulateur ? (§46)"
info "Pastilles des mails : $PASTILLES_FAITES messages évalués par la vraie passe ($PASTILLES_LLM pastilles de l'IA), une correction à la main, « Newsletter » archivée et portée, « Candidature spontanée » en échec — docs/SPEC-seed.md §46"

# 6. `CRM-159` (§52) : le constat des deux mails Spam, pastillés par l'IA, et Spam cachée par la migration.
pastilles_llm_de() { # $1 = Message-ID sans chevrons ; les pastilles posées par l'IA, dans l'ordre du nom
	psql_seed -c "select coalesce(string_agg(l.name, ',' order by l.name), '') from public.mail_message_labels x
	              join public.mail_labels l on l.id = x.label_id join public.mail_messages m on m.id = x.message_id
	              where m.rfc822_message_id = '<$1>' and m.deleted_at is null and x.applied and x.source = 'llm'"
}
SPAM_SEUL=$(pastilles_llm_de "$MSGID_SPAM_SEUL")
SPAM_LEAD=$(pastilles_llm_de "$MSGID_SPAM_LEAD")
[ "$SPAM_SEUL" = "Spam" ] || die "« Vous avez gagné un séjour de rêve » doit porter Spam seule, posée par l'IA (§52) — mesuré : « $SPAM_SEUL »."
[ "$SPAM_LEAD" = "Lead,Spam" ] || die "« 10 000 leads qualifiés » doit porter Lead et Spam, posées par l'IA (§52) — mesuré : « $SPAM_LEAD »."
[ "$(psql_seed -c "select hidden from public.mail_labels where workspace_id = '$WS_ID' and name = 'Spam'")" = "t" ] \
	|| die "la pastille Spam de l'espace doit être cachée : la migration 0193 est-elle appliquée ? (§52)"
info "Mails Spam : « Vous avez gagné un séjour de rêve » (Spam), « 10 000 leads qualifiés » (Spam, Lead), Spam cachée — docs/SPEC-seed.md §52"

# =============================================================================================
# 47. Les prompts du connecteur : les cinq défauts, et un prompt ajouté par l'administratrice — `CRM-149` T4
# @spec CRM-149 (docs/BACKLOG.md) — tranche T4 : les défauts viennent de la migration 0185 (le vrai chemin) ; le seed AJOUTE
#       un prompt par PostgREST, sous le jeton de l'administratrice, et constate les six (docs/SPEC-seed.md §47 ;
#       docs/SPEC-mcp.md §17.4, §17.8 ; CLAUDE.md §8)
# =============================================================================================

JETON_PROMPTS=$(sso_jeton_interne "$API" "$ANON_KEY" 'admin@p2enjoy.test' || true)
[ -n "$JETON_PROMPTS" ] || die "connexion de l'administratrice impossible : le prompt du §47 s'ajoute sous son jeton."
if [ "$(psql_seed -c "select count(*) from public.mcp_prompts where workspace_id = '$WS_ID' and key = 'preparer-le-comite'")" = "0" ]; then
	PROMPT_COMITE=$(jq -nc --arg ws "$WS_ID" '{
		workspace_id: $ws,
		key: "preparer-le-comite",
		title: "Préparer le comité du lundi",
		description: "Fait le tour des affaires à discuter au comité commercial du lundi, sans rien modifier.",
		body: "Prépare le comité commercial du lundi.\n1. Liste mes affaires avec crm_card_mine, puis les affaires figées de l'\''espace avec crm_stale_card_list.\n2. Pour chacune, lis la fiche avec crm_card_get : étape, prochaine action, échéance.\n3. Rends-moi un tableau : affaire, étape, prochaine action, échéance, montant prévu, et ce qui bloque.\nNe modifie rien : c'\''est une préparation."
	}')
	code=$(api_jeton "$JETON_PROMPTS" POST /rest/v1/mcp_prompts -H 'Prefer: return=minimal' -d "$PROMPT_COMITE")
	attendu "$code" "ajout du prompt « Préparer le comité du lundi » (§47)" 201
fi

CONSTAT_PROMPTS=$(psql_seed -c "select
	(select count(*) from public.mcp_prompts where workspace_id = '$WS_ID' and key in ('creer-une-affaire', 'faire-le-point',
	  'faire-avancer', 'retrouver-une-affaire', 'enregistrer-une-recette-reelle')) || '|' ||
	(select count(*) from public.mcp_prompts where workspace_id = '$WS_ID' and key = 'preparer-le-comite'
	  and created_by = '5eed0000-0000-4000-8000-000000000011')")
IFS='|' read -r PROMPTS_DEFAUTS PROMPTS_AJOUTE <<< "$CONSTAT_PROMPTS"
[ "$PROMPTS_DEFAUTS" = "5" ] || die "les cinq prompts par défaut manquent (§47) — mesuré : $PROMPTS_DEFAUTS. La migration 0185 est-elle appliquée ?"
[ "$PROMPTS_AJOUTE" = "1" ] || die "le prompt « Préparer le comité du lundi » manque, ou son auteur n'est pas l'administratrice (§47)."
info "Prompts du connecteur : les cinq défauts de la migration, et « Préparer le comité du lundi » ajouté par l'administratrice — docs/SPEC-seed.md §47"

# =============================================================================================
# 50. Les catégories et le fil d'une organisation — `CRM-153` T6
# @spec CRM-153 (docs/BACKLOG.md) — tranche T6 : le catalogue créé par l'administratrice, les poses par le business
#       developer, une catégorie archivée après sa pose, et le fil de Vertigo Conseil — une mention qui notifie, un
#       commentaire corrigé, un commentaire retiré par la modération —, tout sous les jetons des personnes, par PostgREST
#       (docs/SPEC-seed.md §50 ; docs/SPEC-organisations.md §9.5 ; CLAUDE.md §8)
# =============================================================================================

JETON_CAT_ADMIN=$(sso_jeton_interne "$API" "$ANON_KEY" 'admin@p2enjoy.test' || true)
JETON_CAT_BIZDEV=$(sso_jeton_interne "$API" "$ANON_KEY" 'bizdev@p2enjoy.test' || true)
[ -n "$JETON_CAT_ADMIN" ] && [ -n "$JETON_CAT_BIZDEV" ] || die "connexion d'un compte seedé impossible : les catégories et le
        fil du §50 s'écrivent sous les jetons des personnes."
ORG_VERTIGO=$(psql_seed -c "select id from public.organizations where workspace_id = '$WS_ID' and name = 'Vertigo Conseil'")
ORG_LUMEN=$(psql_seed -c "select id from public.organizations where workspace_id = '$WS_ID' and name = 'Atelier Lumen'")
ORG_DUVAL=$(psql_seed -c "select id from public.organizations where workspace_id = '$WS_ID' and name = 'Imprimerie Duval'")
[ -n "$ORG_VERTIGO" ] && [ -n "$ORG_LUMEN" ] && [ -n "$ORG_DUVAL" ] || die "Vertigo Conseil, Atelier Lumen et Imprimerie Duval
        sont attendues avant le §50 (docs/SPEC-seed.md §11, §41)."

# Une catégorie, créée par l'administratrice ; rend son identifiant.
categorie_seed() { # $1 = nom, $2 = couleur
	local corps
	corps=$(jq -nc --arg ws "$WS_ID" --arg nom "$1" --arg couleur "$2" '{workspace_id: $ws, name: $nom, color: $couleur}')
	attendu "$(api_jeton "$JETON_CAT_ADMIN" POST '/rest/v1/organization_categories?select=id' -H 'Prefer: return=representation' -d "$corps")" \
		"création de la catégorie « $1 » (§50)" 201
	jq -r '.[0].id' "$CORPS"
}
# Une pose, par le business developer.
pose_seed() { # $1 = organisation, $2 = catégorie, $3 = libellé
	local corps
	corps=$(jq -nc --arg o "$1" --arg c "$2" '{organization_id: $o, category_id: $c}')
	attendu "$(api_jeton "$JETON_CAT_BIZDEV" POST /rest/v1/organization_category_links -H 'Prefer: return=minimal' -d "$corps")" \
		"pose de « $3 » (§50)" 201
}
# Un commentaire sur Vertigo Conseil, sous le jeton donné ; rend son identifiant.
commentaire_seed() { # $1 = jeton, $2 = corps
	local corps
	corps=$(jq -nc --arg o "$ORG_VERTIGO" --arg b "$2" '{organization_id: $o, body: $b}')
	attendu "$(api_jeton "$1" POST '/rest/v1/organization_comments?select=id' -H 'Prefer: return=representation' -d "$corps")" \
		"commentaire « $2 » sur Vertigo Conseil (§50)" 201
	jq -r '.[0].id' "$CORPS"
}

if [ "$(psql_seed -c "select count(*) from public.organization_categories where workspace_id = '$WS_ID' and name = 'Client'")" = "0" ]; then
	CAT_CLIENT=$(categorie_seed 'Client' brand)
	CAT_PARTENAIRE=$(categorie_seed 'Partenaire' success)
	CAT_FOURNISSEUR=$(categorie_seed 'Fournisseur' accent)
	CAT_ANCIEN=$(categorie_seed 'Ancien client' neutral)
	pose_seed "$ORG_VERTIGO" "$CAT_CLIENT" 'Client sur Vertigo Conseil'
	pose_seed "$ORG_VERTIGO" "$CAT_PARTENAIRE" 'Partenaire sur Vertigo Conseil'
	pose_seed "$ORG_LUMEN" "$CAT_CLIENT" 'Client sur Atelier Lumen'
	pose_seed "$ORG_LUMEN" "$CAT_ANCIEN" 'Ancien client sur Atelier Lumen'
	pose_seed "$ORG_DUVAL" "$CAT_FOURNISSEUR" 'Fournisseur sur Imprimerie Duval'
	# ARCHIVÉE APRÈS SA POSE : une archivée ne se pose plus, mais reste sur qui la porte (docs/SPEC-organisations.md §9.1).
	attendu "$(api_jeton "$JETON_CAT_ADMIN" PATCH "/rest/v1/organization_categories?id=eq.$CAT_ANCIEN" -H 'Prefer: return=minimal' \
		-d "$(jq -nc --arg t "$(date -u +%Y-%m-%dT%H:%M:%SZ)" '{archived_at: $t}')")" "archivage d'« Ancien client » (§50)" 204

	# Le fil de Vertigo Conseil : une mention qui notifie, un commentaire corrigé, un commentaire retiré par la modération.
	COM_DEMO=$(commentaire_seed "$JETON_CAT_BIZDEV" 'Leur DSI veut une démonstration avant la fin du mois.')
	attendu "$(api_jeton "$JETON_CAT_BIZDEV" POST /rest/v1/organization_comment_mentions -H 'Prefer: return=minimal' \
		-d "$(jq -nc --arg c "$COM_DEMO" --arg p "$CAMILLE_ID" '{comment_id: $c, profile_id: $p}')")" "mention de Camille (§50)" 201
	COM_CALE=$(commentaire_seed "$JETON_CAT_ADMIN" 'Je la cale avec eux la semaine prochaine.')
	attendu "$(api_jeton "$JETON_CAT_ADMIN" PATCH "/rest/v1/organization_comments?id=eq.$COM_CALE" -H 'Prefer: return=minimal' \
		-d '{"body": "Je la cale avec eux mardi."}')" "correction du commentaire de Camille (§50)" 204
	COM_DOUBLON=$(commentaire_seed "$JETON_CAT_BIZDEV" 'Doublon, à ignorer.')
	attendu "$(api_jeton "$JETON_CAT_ADMIN" PATCH "/rest/v1/organization_comments?id=eq.$COM_DOUBLON" -H 'Prefer: return=minimal' \
		-d "$(jq -nc --arg t "$(date -u +%Y-%m-%dT%H:%M:%SZ)" '{body: "", deleted_at: $t}')")" "modération du doublon par Camille (§50)" 204
fi

CONSTAT_CAT=$(psql_seed -c "select
	(select count(*) from public.organization_categories where workspace_id = '$WS_ID' and name in ('Client', 'Partenaire',
	  'Fournisseur', 'Ancien client') and created_by = '$CAMILLE_ID') || '|' ||
	(select count(*) from public.organization_categories where workspace_id = '$WS_ID' and name = 'Ancien client'
	  and archived_at is not null) || '|' ||
	(select count(*) from public.organization_category_links l join public.organization_categories c on c.id = l.category_id
	  where c.workspace_id = '$WS_ID' and l.created_by = '5eed0000-0000-4000-8000-000000000012') || '|' ||
	(select count(*) from public.organization_comments where organization_id = '$ORG_VERTIGO') || '|' ||
	(select count(*) from public.organization_comments where organization_id = '$ORG_VERTIGO' and edited_at is not null
	  and deleted_at is null) || '|' ||
	(select count(*) from public.organization_comments where organization_id = '$ORG_VERTIGO' and deleted_by = '$CAMILLE_ID'
	  and author_id <> '$CAMILLE_ID') || '|' ||
	(select count(*) from public.notifications where recipient_id = '$CAMILLE_ID' and subject_organization_id = '$ORG_VERTIGO')")
IFS='|' read -r CAT_CREEES CAT_ARCHIVEE CAT_POSES CAT_COMMENTAIRES CAT_CORRIGE CAT_MODERE CAT_NOTIFIEE <<< "$CONSTAT_CAT"
[ "$CAT_CREEES" = "4" ] || die "les quatre catégories de l'administratrice manquent (§50) — mesuré : $CAT_CREEES. La migration 0188 est-elle appliquée ?"
[ "$CAT_ARCHIVEE" = "1" ] || die "« Ancien client » doit être archivée (§50)."
[ "$CAT_POSES" = "5" ] || die "les cinq poses du business developer manquent (§50) — mesuré : $CAT_POSES."
[ "$CAT_COMMENTAIRES" = "3" ] && [ "$CAT_CORRIGE" = "1" ] && [ "$CAT_MODERE" = "1" ] || die "le fil de Vertigo Conseil n'a pas sa
        forme (§50) — commentaires $CAT_COMMENTAIRES, corrigé $CAT_CORRIGE, modéré $CAT_MODERE."
[ "$CAT_NOTIFIEE" = "1" ] || die "la mention de Camille sur Vertigo Conseil n'a pas notifié (§50) — mesuré : $CAT_NOTIFIEE."
info "Organisations : quatre catégories (une archivée encore portée), cinq poses, et le fil de Vertigo Conseil — une mention qui notifie, un commentaire corrigé, un retiré par la modération — docs/SPEC-seed.md §50"

# --- L'adresse d'expédition de Camille, testée par le vrai geste — CRM-157 T3, docs/SPEC-seed.md §51 ----------------
# @spec CRM-157 (docs/BACKLOG.md) — tranche T3 : l'étape « Déclarer votre adresse d'expédition » du guide se dit faite pour
#       Camille et à faire pour Driss (docs/SPEC-onboarding.md §11.1 ; docs/SPEC-seed.md §51 ; CLAUDE.md §8)
#
# LE `status = 'ok'` N'EST JAMAIS POSÉ À LA MAIN (§2.17) : il est écrit par la fonction `mail-connection-test`, appelée
# sous le jeton de Camille comme le fait « Tester la connexion » (docs/SPEC-mail-subsystem.md §23.4). L'identité vise le
# Stalwart de développement, où le test réussit (§23.6). Rejoué, le test n'est relancé que si l'identité n'est pas déjà
# `ok` : la garde de trente secondes (`too_soon`) ne fait donc jamais échouer un second passage.
ID_IDENTITE_CAMILLE=$(psql_seed -c "select id from public.mail_outbound_identities
	where workspace_id = '$WS_ID' and owner_id = '$CAMILLE_ID' and is_default")
[ -n "$ID_IDENTITE_CAMILLE" ] || die "l'adresse d'expédition par défaut de Camille est absente : le §2.18 la pose avant le §51."
if [ "$(psql_seed -c "select status from public.mail_outbound_identities where id = '$ID_IDENTITE_CAMILLE'")" != "ok" ]; then
	JETON_CAMILLE_IDENTITE=$(sso_jeton_interne "$API" "$ANON_KEY" 'admin@p2enjoy.test' || true)
	[ -n "$JETON_CAMILLE_IDENTITE" ] || die "connexion de Camille impossible : le §51 teste son adresse sous son jeton."
	verdict_identite=$(curl -s -X POST "$API/functions/v1/mail-connection-test" \
		-H "apikey: $ANON_KEY" -H "Authorization: Bearer $JETON_CAMILLE_IDENTITE" -H 'Content-Type: application/json' \
		-d "$(jq -nc --arg id "$ID_IDENTITE_CAMILLE" '{target: "outbound", id: $id}')")
	[ "$(jq -r '.status // empty' <<< "$verdict_identite")" = "ok" ] \
		|| die "le test de l'adresse d'expédition de Camille a échoué (§51) : $verdict_identite — Stalwart et mail-sync tournent-ils ?"
fi
[ "$(psql_seed -c "select status from public.mail_outbound_identities where id = '$ID_IDENTITE_CAMILLE'")" = "ok" ] \
	|| die "l'adresse d'expédition de Camille n'est pas « Connectée » après son test (§51)."
info "Adresse d'expédition de Camille testée par « Tester la connexion » : l'étape « identité » du guide est faite pour elle, à faire pour Driss — docs/SPEC-seed.md §51"

# --- « Studio Lumen » habité : le second espace du seed — CRM-161 T2.b, docs/SPEC-seed.md §55 -------------------------
# @spec CRM-161 (docs/BACKLOG.md) — tranche T2.b : un membre de deux espaces, Camille, voit dans chacun ses tracks, ses mails
#       et ses non-lus ; les pages globales ont deux espaces de provenance (docs/SPEC-seed.md §55 ;
#       docs/SPEC-espace-courant.md §12 ; décisions 965, 967 et 972 ; CLAUDE.md §8)
#
# L'ESPACE EST CRÉÉ PAR LA PLATEFORME, S'IL MANQUE, ET RETROUVÉ PAR SON SLUG (décision 972) : le §54 de `CRM-162` l'enrichit
# sans le recréer. Tout le reste est posé sous le jeton de Camille, par les gestes de l'écran ; chaque objet est retrouvé par
# son nom ou son `Message-ID` avant d'être posé : le rejeu ne duplique rien.
echo
say "55. « Studio Lumen » : le second espace, habité (CRM-161)"
LUMEN_SLUG='studio-lumen'
LUMEN_BOITE="lumen@$PERSONAL_DOMAIN"
lumen_id() { psql_seed -c "select id from public.workspaces where slug = '$LUMEN_SLUG'"; }
JETON_LUMEN_PLATEFORME=$(sso_jeton_interne "$API" "$ANON_KEY" 'plateforme@p2enjoy.test' || true)
[ -n "$JETON_LUMEN_PLATEFORME" ] || die "connexion du super-administrateur impossible : le §55 crée « Studio Lumen » sous son jeton."
LUMEN_ID=$(lumen_id)
if [ -z "$LUMEN_ID" ]; then
	attendu "$(api_jeton "$JETON_LUMEN_PLATEFORME" POST /rest/v1/rpc/platform_create_workspace \
		-d "$(jq -nc --arg s "$LUMEN_SLUG" '{p_name: "Studio Lumen", p_slug: $s, p_inbound_domain: null}')")" \
		"création de « Studio Lumen » par la plateforme (§55)" 200
	LUMEN_ID=$(lumen_id)
fi
[ -n "$LUMEN_ID" ] || die "« Studio Lumen » est introuvable après sa création (§55)."
if [ "$(psql_seed -c "select role from public.workspace_members where workspace_id = '$LUMEN_ID' and user_id = '$CAMILLE_ID'")" != "admin" ]; then
	attendu "$(api_jeton "$JETON_LUMEN_PLATEFORME" POST /rest/v1/rpc/platform_set_member \
		-d "$(jq -nc --arg w "$LUMEN_ID" --arg u "$CAMILLE_ID" '{p_ws: $w, p_user: $u, p_role: "admin"}')")" \
		"Camille administratrice de « Studio Lumen » (§55)" 200 204
fi

JETON_LUMEN=$(sso_jeton_interne "$API" "$ANON_KEY" 'admin@p2enjoy.test' || true)
[ -n "$JETON_LUMEN" ] || die "connexion de Camille impossible : le §55 habite « Studio Lumen » sous son jeton."

# La boîte système de l'espace : la boîte Stalwart `lumen@` (stalwart/provision.sh), déclarée par le vrai chemin.
if [ -z "$(psql_seed -c "select id from public.mail_inbound_accounts where workspace_id = '$LUMEN_ID' and imap_username = '$LUMEN_BOITE'")" ]; then
	attendu "$(api_jeton "$JETON_LUMEN" POST /rest/v1/rpc/upsert_mail_inbound_account \
		-d "$(jq -nc --arg ws "$LUMEN_ID" --arg u "$LUMEN_BOITE" --arg p "$MAILBOX_PASSWORD" \
		      '{p_workspace_id: $ws, p_label: "Boîte système de Studio Lumen", p_imap_host: "stalwart", p_imap_port: 143,
		        p_imap_security: "none", p_imap_username: $u, p_password: $p, p_owner_id: null,
		        p_watch_folders: ["INBOX", "Junk Mail"], p_backfill_months: 0}')")" "boîte système de « Studio Lumen » (§55)" 200
fi
LUMEN_COMPTE=$(psql_seed -c "select id from public.mail_inbound_accounts where workspace_id = '$LUMEN_ID' and imap_username = '$LUMEN_BOITE'")

# La structure : le workflow de départ, le track, le channel, l'affaire.
if [ -z "$(psql_seed -c "select id from public.workflows where workspace_id = '$LUMEN_ID' limit 1")" ]; then
	attendu "$(api_jeton "$JETON_LUMEN" POST /rest/v1/rpc/creer_workflow_de_depart -d "$(jq -nc --arg w "$LUMEN_ID" '{p_workspace: $w}')")" \
		"workflow de départ de « Studio Lumen » (§55)" 200
fi
LUMEN_WORKFLOW=$(psql_seed -c "select id from public.workflows where workspace_id = '$LUMEN_ID' order by is_default desc, created_at limit 1")
if [ -z "$(psql_seed -c "select id from public.tracks where workspace_id = '$LUMEN_ID' and slug = 'productions'")" ]; then
	attendu "$(api_jeton "$JETON_LUMEN" POST /rest/v1/tracks -H 'Prefer: return=minimal' \
		-d "$(jq -nc --arg w "$LUMEN_ID" '{workspace_id: $w, name: "Productions", slug: "productions", position: 1}')")" \
		"track « Productions » (§55)" 201
fi
LUMEN_TRACK=$(psql_seed -c "select id from public.tracks where workspace_id = '$LUMEN_ID' and slug = 'productions'")
if [ -z "$(psql_seed -c "select id from public.channels where track_id = '$LUMEN_TRACK' and slug = 'tournages'")" ]; then
	attendu "$(api_jeton "$JETON_LUMEN" POST /rest/v1/channels -H 'Prefer: return=minimal' \
		-d "$(jq -nc --arg w "$LUMEN_ID" --arg t "$LUMEN_TRACK" --arg f "$LUMEN_WORKFLOW" \
		      '{workspace_id: $w, track_id: $t, name: "Tournages", slug: "tournages", workflow_id: $f, position: 1}')")" \
		"channel « Tournages » (§55)" 201
fi
LUMEN_CHANNEL=$(psql_seed -c "select id from public.channels where track_id = '$LUMEN_TRACK' and slug = 'tournages'")
if [ -z "$(psql_seed -c "select id from public.cards where workspace_id = '$LUMEN_ID' and title = 'Clip — Maison Arlo'")" ]; then
	attendu "$(api_jeton "$JETON_LUMEN" POST /rest/v1/rpc/creer_affaire \
		-d "$(jq -nc --arg c "$LUMEN_CHANNEL" '{p_channel: $c, p_titre: "Clip — Maison Arlo", p_template: null}')")" \
		"affaire « Clip — Maison Arlo » (§55)" 200
fi
LUMEN_AFFAIRE=$(psql_seed -c "select id from public.cards where workspace_id = '$LUMEN_ID' and title = 'Clip — Maison Arlo'")

# Les mails : déposés par IMAP dans `lumen@`, relevés par la vraie relève de `mail-sync` (patron du §49).
lumen_message() { psql_seed -c "select id from public.mail_messages where workspace_id = '$LUMEN_ID' and rfc822_message_id = '<$1>'"; }
lumen_deposer_puis_relever() { # $1 = Message-ID sans chevrons, $2 = objet, $3 = corps
	if [ -z "$(lumen_message "$1")" ]; then
		depot=$(docker compose exec -T -e ADRESSE="$LUMEN_BOITE" -e MOT="$MAILBOX_PASSWORD" \
			-e MID="<$1>" -e OBJET="$2" -e CORPS_MAIL="$3" mail-sync python -c '
import email.utils, imaplib, os, time
from email.message import EmailMessage
message = EmailMessage()
message["From"] = "Inès Arlo <ines@maison-arlo.example>"
message["To"] = os.environ["ADRESSE"]
message["Subject"] = os.environ["OBJET"]
message["Message-ID"] = os.environ["MID"]
message["Date"] = email.utils.formatdate()
message.set_content(os.environ["CORPS_MAIL"])
m = imaplib.IMAP4("stalwart", 143)
m.login(os.environ["ADRESSE"], os.environ["MOT"])
m.append("INBOX", "", imaplib.Time2Internaldate(time.time()), message.as_bytes())
m.logout()
print("depose")
' 2>&1) || die "le dépôt IMAP de « $2 » dans $LUMEN_BOITE a échoué : « $depot » (§55)"
		[ "${depot##*$'\n'}" = "depose" ] || die "le dépôt IMAP de « $2 » n'a rien confirmé : « $depot » (§55)"
		for _tentative in 1 2 3 4 5 6 7 8 9 10; do
			compte_systeme="$LUMEN_COMPTE" relever_boite >/dev/null
			[ -n "$(lumen_message "$1")" ] && break
			sleep 3
		done
	fi
	[ -n "$(lumen_message "$1")" ] || die "« $2 » n'est pas arrivé dans « Studio Lumen » par la relève : la boîte $LUMEN_BOITE
        est-elle provisionnée (stalwart/provision.sh) ? (§55)"
}
lumen_deposer_puis_relever 'seed-lumen-devis@maison-arlo.example' "Demande de devis — tournage d'un clip" \
	'Bonjour, nous préparons le clip de notre nouvelle collection. Pourriez-vous nous adresser un devis ? Inès'
lumen_deposer_puis_relever 'seed-lumen-reperages@maison-arlo.example' 'Repérages : les lieux retenus' \
	'Voici les trois lieux retenus pour le tournage, avec les horaires de passage. Inès'
LUMEN_REPERAGES=$(lumen_message 'seed-lumen-reperages@maison-arlo.example')
if [ "$(psql_seed -c "select coalesce(card_id::text, '') from public.mail_messages where id = '$LUMEN_REPERAGES'")" != "$LUMEN_AFFAIRE" ]; then
	attendu "$(api_jeton "$JETON_LUMEN" POST /rest/v1/rpc/classify_message \
		-d "$(jq -nc --arg m "$LUMEN_REPERAGES" --arg c "$LUMEN_AFFAIRE" '{p_message_id: $m, p_card_id: $c}')")" \
		"classement de « Repérages » dans l'affaire (§55)" 200 204
fi

# Ce qui sert les pages globales (T3) : un contact, une organisation, un tableau d'objectifs, une saisie de temps.
if [ -z "$(psql_seed -c "select id from public.organizations where workspace_id = '$LUMEN_ID' and name = 'Maison Arlo'")" ]; then
	attendu "$(api_jeton "$JETON_LUMEN" POST /rest/v1/organizations -H 'Prefer: return=minimal' \
		-d "$(jq -nc --arg w "$LUMEN_ID" '{workspace_id: $w, name: "Maison Arlo", domain: "maison-arlo.example"}')")" \
		"organisation « Maison Arlo » (§55)" 201
fi
if [ -z "$(psql_seed -c "select id from public.contacts where workspace_id = '$LUMEN_ID' and email = 'ines@maison-arlo.example'")" ]; then
	attendu "$(api_jeton "$JETON_LUMEN" POST /rest/v1/contacts -H 'Prefer: return=minimal' \
		-d "$(jq -nc --arg w "$LUMEN_ID" '{workspace_id: $w, full_name: "Inès Arlo", email: "ines@maison-arlo.example"}')")" \
		"contact « Inès Arlo » (§55)" 201
fi
if [ -z "$(psql_seed -c "select id from public.goal_boards where workspace_id = '$LUMEN_ID' and name = 'Saison 2027'")" ]; then
	attendu "$(api_jeton "$JETON_LUMEN" POST /rest/v1/goal_boards -H 'Prefer: return=minimal' \
		-d "$(jq -nc --arg w "$LUMEN_ID" '{workspace_id: $w, name: "Saison 2027", position: 1}')")" \
		"tableau d'objectifs « Saison 2027 » (§55)" 201
fi
if [ -z "$(psql_seed -c "select id from public.time_entries where workspace_id = '$LUMEN_ID' and profile_id = '$CAMILLE_ID' and track_id = '$LUMEN_TRACK'")" ]; then
	# Le plafond de sept heures par personne et par jour vaut tous espaces confondus : le jour retenu est le plus récent des
	# trente derniers où Camille a encore une heure et demie de libre.
	LUMEN_JOUR=$(psql_seed -c "select d::date from generate_series(current_date - 1, current_date - 30, '-1 day') d
		where coalesce((select sum(minutes) from public.time_entries s where s.profile_id = '$CAMILLE_ID' and s.worked_on = d::date), 0) + 90 <= 420
		  and extract(isodow from d) < 6 limit 1")
	[ -n "$LUMEN_JOUR" ] || die "aucun jour des trente derniers n'a une heure et demie de libre pour Camille (§55)."
	attendu "$(api_jeton "$JETON_LUMEN" POST /rest/v1/time_entries -H 'Prefer: return=minimal' \
		-d "$(jq -nc --arg w "$LUMEN_ID" --arg p "$CAMILLE_ID" --arg j "$LUMEN_JOUR" --arg t "$LUMEN_TRACK" \
		      '{workspace_id: $w, profile_id: $p, worked_on: $j, minutes: 90, track_id: $t}')")" "saisie de temps de Camille (§55)" 201
fi

CONSTAT_LUMEN=$(psql_seed -c "select
	(select count(*) from public.tracks where workspace_id = '$LUMEN_ID') || '|' ||
	(select count(*) from public.mail_messages where workspace_id = '$LUMEN_ID' and card_id is null) || '|' ||
	(select count(*) from public.mail_messages where workspace_id = '$LUMEN_ID' and card_id = '$LUMEN_AFFAIRE') || '|' ||
	(select count(*) from public.contacts where workspace_id = '$LUMEN_ID' and email = 'ines@maison-arlo.example')")
IFS='|' read -r LUMEN_TRACKS LUMEN_NON_CLASSES LUMEN_CLASSES LUMEN_CONTACTS <<< "$CONSTAT_LUMEN"
[ "$LUMEN_TRACKS" -ge 1 ] && [ "$LUMEN_NON_CLASSES" -ge 1 ] && [ "$LUMEN_CLASSES" = "1" ] && [ "$LUMEN_CONTACTS" = "1" ] \
	|| die "« Studio Lumen » n'a pas sa forme (§55) — tracks $LUMEN_TRACKS, non classés $LUMEN_NON_CLASSES, classés $LUMEN_CLASSES, contacts $LUMEN_CONTACTS."
info "« Studio Lumen » : l'espace créé par la plateforme, Camille administratrice, sa boîte, un track, une affaire, un mail non classé et un classé, un contact, une organisation, un tableau, une saisie — docs/SPEC-seed.md §55"

# --- Les homonymes de « Studio Lumen » : de quoi montrer le déplacement d'un track — CRM-162 T3, docs/SPEC-seed.md §54 --
# @spec CRM-162 (docs/BACKLOG.md) — tranche T3 : l'aperçu du déplacement du track « Formation » vers « Studio Lumen » réutilise
#       un champ commun, un contact et une organisation, en crée d'autres, et refuse pour un champ d'un autre type
#       (docs/SPEC-seed.md §54 ; docs/SPEC-deplacement-track.md §4, §7, §14 ; décisions 964, 968 et 972 ; CLAUDE.md §8)
#
# APRÈS LE §55, QUI CRÉE L'ESPACE : le §54 l'enrichit sans le recréer (décision 972). Chaque homonyme est posé sous le jeton de
# Camille, administratrice de « Studio Lumen », par les gestes de l'écran, et retrouvé avant d'être posé. Le seed ne déplace
# RIEN : il constate l'aperçu, rien n'est écrit par lui.
echo
say "54. « Studio Lumen » : les homonymes, pour l'aperçu d'un déplacement (CRM-162)"
LUMEN_ID=$(lumen_id)
[ -n "$LUMEN_ID" ] || die "« Studio Lumen » manque : le §55 le crée avant le §54."
JETON_HOMONYMES=$(sso_jeton_interne "$API" "$ANON_KEY" 'admin@p2enjoy.test' || true)
[ -n "$JETON_HOMONYMES" ] || die "connexion de Camille impossible : le §54 pose les homonymes sous son jeton."
homonyme() { # $1 = table, $2 = filtre PostgREST qui le retrouve, $3 = corps JSON sans workspace_id, $4 = libellé
	if [ -z "$(psql_seed -c "select 1 from public.$1 where workspace_id = '$LUMEN_ID' and $2 limit 1")" ]; then
		attendu "$(api_jeton "$JETON_HOMONYMES" POST "/rest/v1/$1" -H 'Prefer: return=minimal' \
			-d "$(jq -nc --arg w "$LUMEN_ID" --argjson c "$3" '{workspace_id: $w} + $c')")" "$4 (§54)" 201
	fi
}
# L'étiquette du premier espace que portent des affaires de « Studio web ».
homonyme labels "name = 'Secteur public'" '{"name": "Secteur public", "color": "brand"}' "étiquette « Secteur public »"
# « Secteur » : même nom, même type (une liste) — réutilisé ; ses choix absents lui seront ajoutés par le déplacement (§7.1).
homonyme card_common_fields "key = 'secteur'" \
	'{"key": "secteur", "label": "Secteur", "type": "select", "is_listed": true, "position": 1,
	  "options": {"choices": [{"key": "culture", "label": "Culture"}, {"key": "public", "label": "Secteur public"}]}}' \
	"champ commun « Secteur », une liste"
# « Budget du client » : même nom, un texte à l'arrivée, un montant au départ — le refus « champ commun d'un autre type ».
homonyme card_common_fields "key = 'budget-client'" \
	'{"key": "budget-client", "label": "Budget du client", "type": "text", "is_listed": false, "position": 2, "options": {}}' \
	"champ commun « Budget du client », un texte"
# Un contact de même e-mail, une organisation de même domaine que ceux de « Formation ».
homonyme contacts "lower(email) = 'nadia.benali@vertigo-conseil.example'" \
	'{"full_name": "Nadia Benali", "email": "nadia.benali@vertigo-conseil.example"}' "contact « Nadia Benali »"
homonyme organizations "lower(domain) = 'vertigo-conseil.example'" \
	'{"name": "Vertigo Conseil", "domain": "vertigo-conseil.example"}' "organisation « Vertigo Conseil »"

# Le constat : les aperçus RÉELS, demandés par le super-administrateur — rien n'est écrit. Une organisation n'est appariée que
# pour un contact CRÉÉ (docs/SPEC-deplacement-track.md §7.4) : Nadia Benali étant réutilisée, « Formation » ne cite pas son
# organisation ; « Conseil & IA », dont des contacts de Vertigo Conseil sont créés, la réutilise. L'étiquette se lit dans
# l'aperçu de « Studio web », dont des affaires la portent.
JETON_APERCU=$(sso_jeton_interne "$API" "$ANON_KEY" 'plateforme@p2enjoy.test' || true)
[ -n "$JETON_APERCU" ] || die "connexion du super-administrateur impossible : le §54 constate l'aperçu sous son jeton."
apercu_54() { # $1 = slug du track de l'espace du seed, puis le filtre jq ; rend le résultat du filtre
	local track
	track=$(psql_seed -c "select id from public.tracks where workspace_id = '$WS_ID' and slug = '$1'")
	[ -n "$track" ] || die "le track « $1 » manque à l'espace du seed (§54)."
	attendu "$(api_jeton "$JETON_APERCU" POST /rest/v1/rpc/track_move_preview \
		-d "$(jq -nc --arg t "$track" --arg w "$LUMEN_ID" '{p_track_id: $t, p_target_workspace_id: $w}')")" \
		"aperçu du déplacement de « $1 » vers « Studio Lumen » (§54)" 200
	jq -r "$2" "$CORPS"
}
APERCU_54=$(apercu_54 formation '[
	([.referentials.common_field.reused[]?.source] | join(",")),
	([.referentials.contact.reused[]?.source] | join(",")),
	([.referentials.common_field.created[]?.source] | length | tostring),
	([.refusals[]?.code] | sort | join(",")),
	([.refusals[]? | select(.code == "field_type_conflict") | .items[].field] | join(","))
	] | join("|")')
IFS='|' read -r AP_CHAMPS AP_CONTACTS AP_CREES AP_REFUS AP_CONFLIT <<< "$APERCU_54"
AP_ORGS=$(apercu_54 conseil-ia '[.referentials.organization.reused[]?.source] | join(",")')
AP_ETIQUETTES=$(apercu_54 studio-web '[.referentials.label.reused[]?.source] | join(",")')
[ "$AP_CHAMPS" = "Secteur" ] && [ "$AP_CONTACTS" = "Nadia Benali" ] && [ "$AP_ORGS" = "Vertigo Conseil" ] \
	&& [[ ",$AP_ETIQUETTES," == *",Secteur public,"* ]] && [ "$AP_CREES" -ge 1 ] && [ "$AP_CONFLIT" = "Budget du client" ] \
	&& [[ ",$AP_REFUS," == *",field_type_conflict,"* ]] \
	|| die "les aperçus vers « Studio Lumen » n'ont pas leur forme (§54) — « Formation » : champs réutilisés « $AP_CHAMPS »,
        contacts « $AP_CONTACTS », champs créés $AP_CREES, refus « $AP_REFUS », conflit « $AP_CONFLIT » ; « Conseil & IA » :
        organisations « $AP_ORGS » ; « Studio web » : étiquettes « $AP_ETIQUETTES »."
[ "$(psql_seed -c "select count(*) from public.tracks where workspace_id = '$LUMEN_ID' and slug in ('formation', 'conseil-ia', 'studio-web')")" = "0" ] \
	|| die "un track de l'espace du seed est dans « Studio Lumen » : le §54 ne déplace rien."
info "« Studio Lumen » : l'étiquette « Secteur public », les champs « Secteur » (une liste) et « Budget du client » (un texte), Nadia Benali, Vertigo Conseil ; l'aperçu de « Formation » réutilise « Secteur » et Nadia Benali, crée $AP_CREES champs et refuse ($AP_REFUS) ; « Conseil & IA » réutilise Vertigo Conseil, « Studio web » « Secteur public » — docs/SPEC-seed.md §54"

# --- §56. Les consignes de la plateforme — CRM-165, docs/SPEC-seed.md §56 ----------------------------------------------
# Par la VRAIE fonction, sous le jeton de Sabine (super-administratrice du seed). Rejouable : le même texte réécrit n'écrit
# rien, et ne laisse aucune ligne au journal de la plateforme (docs/SPEC-mcp.md §18.3). Le socle n'est pas posé ici : le
# service `mcp` le publie à son démarrage.
CONSIGNES_56='Avant de créer une affaire, cherchez-la avec crm_search pour éviter un doublon.
Donnez toujours les montants avec leur devise.
Pour tout envoi de mail, préparez-le avec crm_mail_prepare et laissez la personne le relire.'
JETON_CONSIGNES=$(sso_jeton_interne "$API" "$ANON_KEY" 'plateforme@p2enjoy.test' || true)
[ -n "$JETON_CONSIGNES" ] || die "connexion de Sabine impossible : le §56 écrit les consignes de la plateforme sous son jeton."
attendu "$(api_jeton "$JETON_CONSIGNES" POST /rest/v1/rpc/platform_set_connector_instructions \
	-d "$(jq -nc --arg b "$CONSIGNES_56" '{p_body: $b}')")" "consignes de la plateforme (§56)" 200 204
# Le constat : le texte exact, et son auteur.
[ "$(psql_seed -c "select body = \$consignes\$$CONSIGNES_56\$consignes\$ and updated_by = '5eed0000-0000-4000-8000-000000000018'
	from public.connector_instructions")" = "t" ] \
	|| die "les consignes de la plateforme n'ont pas leur texte ou leur auteur (§56)."
info "Consignes de la plateforme : trois consignes d'usage, écrites par Sabine — docs/SPEC-seed.md §56"

# --- §57. Le fuseau de « Studio Lumen » — INC-216, docs/SPEC-seed.md §57 --------------------------------------------------
# Par la VRAIE fonction, sous le jeton de l'administratrice de l'espace (Camille administre « Studio Lumen », §54). Rejouable : le
# même fuseau réécrit ne change aucune colonne, donc n'écrit aucune ligne de journal (le déclencheur d'audit se tait). L'espace
# principal garde le défaut, `Europe/Paris`.
JETON_FUSEAU=$(sso_jeton_interne "$API" "$ANON_KEY" 'admin@p2enjoy.test' || true)
[ -n "$JETON_FUSEAU" ] || die "connexion de l'administratrice impossible : le §57 règle le fuseau de « Studio Lumen » sous son jeton."
attendu "$(api_jeton "$JETON_FUSEAU" POST /rest/v1/rpc/workspace_set_timezone \
	-d "$(jq -nc --arg w "$LUMEN_ID" '{p_workspace_id: $w, p_timezone: "America/Montreal"}')")" "fuseau de « Studio Lumen » (§57)" 200 204
[ "$(psql_seed -c "select timezone from public.workspaces where id = '$LUMEN_ID'")" = "America/Montreal" ] \
	|| die "« Studio Lumen » n'a pas son fuseau (§57)."
[ "$(psql_seed -c "select timezone from public.workspaces where id = '$WS_ID'")" = "Europe/Paris" ] \
	|| die "l'espace principal doit garder son fuseau par défaut, Europe/Paris (§57)."
info "Fuseaux : « Studio Lumen » à America/Montreal, l'espace principal à Europe/Paris — docs/SPEC-seed.md §57"


# --- §59. Les couloirs du board — CRM-130 T4, docs/SPEC-seed.md §59 ------------------------------------------------------
# @spec CRM-130 (docs/BACKLOG.md) — tranche T4 : le jeu démontre chaque nature de couloir et chaque état — un manuel, deux par règle,
#       l'un de portée track et importé, un replié et vide, des affaires hors couloir (docs/SPEC-seed.md §59 ; docs/SPEC-couloirs.md §10)
# @spec docs/SPEC-couloirs.md §5.2 et §5.4 (les fonctions et leurs droits), §8 (qui écrit)
#
# LE VRAI CHEMIN (§59.2) : le channel et les couloirs de règle s'écrivent sous le jeton de l'administratrice, par les FONCTIONS de la base
# (`lane_create`, `lane_import`), comme l'application les emploie ; les affaires naissent par `creer_affaire` et avancent par `move_card`
# sous le jeton de Driss, qui pose aussi les affectations du couloir manuel (`lane_place`) et l'état replié (`lane_set_collapsed`).
# RIEN n'est inséré dans `lanes`, `channel_lanes` ni `lane_members` à la main. Les étiquettes sont celles du §30.
CL_CHANNEL='5eed0000-0000-4000-8000-0000000c7041'
CL_TRACK_STUDIO='5eed0000-0000-4000-8000-000000000022'
CL_ESPACE='5eed0000-0000-4000-8000-000000000001'
CL_SIGNATURE='5eed0000-0000-4000-8000-000000000064'
CL_REALISATION='5eed0000-0000-4000-8000-000000000065'

echo
say "59. Couloirs du board"

# Des jetons FRAIS : le jeton interne vit 300 s, et ceux des sections précédentes ont pu expirer.
JETON_ADMIN_CL=$(sso_jeton_interne "$API" "$ANON_KEY" 'admin@p2enjoy.test' || true)
JETON_BIZDEV_CL=$(sso_jeton_interne "$API" "$ANON_KEY" 'bizdev@p2enjoy.test' || true)
[ -n "$JETON_ADMIN_CL" ] && [ -n "$JETON_BIZDEV_CL" ] || die "connexion d'un compte du jeu impossible : les couloirs s'écrivent sous le jeton
        de l'administratrice et de Driss (docs/SPEC-seed.md §59.2)."

# 1. Le channel « Couloirs », sous le jeton de l'administratrice, sur le workflow par défaut (convergence par présence, §59.3).
code=$(api GET "/rest/v1/channels?select=id&id=eq.$CL_CHANNEL")
attendu "$code" "lecture du channel « Couloirs »" 200
if [ "$(jq -r 'length' "$CORPS")" = "0" ]; then
	code=$(api_jeton "$JETON_ADMIN_CL" POST /rest/v1/channels -d "$(jq -nc --arg id "$CL_CHANNEL" --arg ws "$CL_ESPACE" --arg t "$CL_TRACK_STUDIO" \
		--arg wf "$WF_ID" '{id: $id, workspace_id: $ws, track_id: $t, name: "Couloirs", slug: "couloirs", workflow_id: $wf}')")
	attendu "$code" "channel « Couloirs »" 201
fi

# 2. Les dix affaires, sous le jeton de Driss : création, déplacements, étiquettes.
# Rend dans CL_RATTACHEMENT et CL_CARTE le rattachement et l'affaire au titre donné, créée si absente du channel ; CL_NOUVELLE vaut oui à la création.
cl_affaire() { # $1 = titre
	code=$(api GET "/rest/v1/card_placements?select=id,card_id,affaire:cards!inner(title)&channel_id=eq.$CL_CHANNEL&affaire.title=eq.$(jq -rn --arg t "$1" '$t|@uri')")
	attendu "$code" "lecture de l'affaire « $1 »" 200
	CL_RATTACHEMENT=$(jq -r '.[0].id // empty' "$CORPS")
	CL_CARTE=$(jq -r '.[0].card_id // empty' "$CORPS")
	CL_NOUVELLE=non
	[ -n "$CL_RATTACHEMENT" ] && return 0
	code=$(api_jeton "$JETON_BIZDEV_CL" POST /rest/v1/rpc/creer_affaire -d "$(jq -nc --arg c "$CL_CHANNEL" --arg t "$1" '{p_channel: $c, p_titre: $t}')")
	attendu "$code" "création de l'affaire « $1 »" 200
	CL_CARTE=$(jq -r '.' "$CORPS")
	code=$(api GET "/rest/v1/card_placements?select=id&card_id=eq.$CL_CARTE")
	attendu "$code" "rattachement de l'affaire « $1 »" 200
	CL_RATTACHEMENT=$(jq -r '.[0].id' "$CORPS")
	CL_NOUVELLE=oui
}
# La chaîne des étapes que traversent les affaires du jeu, dans l'ordre du workflow par défaut : une affaire y avance jusqu'à son étape cible.
CL_CHAINE=("$ETAPE_PROSPECT_GLOBAL" "$ETAPE_RELANCE" "$ETAPE_NEGOCIATION" "$CL_SIGNATURE" "$CL_REALISATION")
cl_rang() { # $1 = étape → son rang dans la chaîne (ou -1)
	local rang
	for rang in "${!CL_CHAINE[@]}"; do
		[ "${CL_CHAINE[$rang]}" = "$1" ] && { echo "$rang"; return 0; }
	done
	echo -1
}
# CONVERGENT PAR L'ÉTAPE COURANTE : une première passe interrompue (une exigence manquante) laisse une affaire à mi-chemin, que la suivante achève —
# jamais « à la création seulement », qui laisserait l'affaire où elle s'est arrêtée.
cl_avancer() { # $1 = titre, $2 = étape cible
	local titre=$1 cible=$2 courant rang depart arrivee
	code=$(api GET "/rest/v1/card_placements?select=current_step_id&id=eq.$CL_RATTACHEMENT")
	attendu "$code" "lecture de l'étape de « $titre »" 200
	courant=$(jq -r '.[0].current_step_id' "$CORPS")
	depart=$(cl_rang "$courant")
	arrivee=$(cl_rang "$cible")
	[ "$depart" -ge 0 ] && [ "$arrivee" -ge 0 ] || die "« $titre » : l'étape courante ou cible n'est pas dans la chaîne du jeu (§59.1)."
	for (( rang = depart + 1; rang <= arrivee; rang++ )); do
		code=$(api_jeton "$JETON_BIZDEV_CL" POST /rest/v1/rpc/move_card -d "$(jq -nc --arg p "$CL_RATTACHEMENT" --arg e "${CL_CHAINE[$rang]}" '{p_placement: $p, to_step_id: $e}')")
		attendu "$code" "déplacement de « $titre »" 200
	done
}
cl_etiqueter() { # $1 = étiquette, $2 = libellé de l'étiquette (la carte courante)
	code=$(api GET "/rest/v1/card_labels?select=card_id&card_id=eq.$CL_CARTE&label_id=eq.$1")
	attendu "$code" "lecture de l'étiquette « $2 »" 200
	[ "$(jq -r 'length' "$CORPS")" != "0" ] && return 0
	code=$(api_jeton "$JETON_BIZDEV_CL" POST /rest/v1/card_labels -d "$(jq -nc --arg c "$CL_CARTE" --arg l "$1" '{card_id: $c, label_id: $l}')")
	attendu "$code" "étiquette « $2 »" 201
}

# Une valeur de formulaire de l'affaire courante, sous le jeton de Driss, posée si elle manque (convergence par présence) : entrer en Négociation exige « budget », et
# démarrer la réalisation exige « lien-proposition » (§1.4 du moteur) — le seed les renseigne au lieu de contourner la règle.
cl_valeur() { # $1 = champ, $2 = valeur JSON, $3 = libellé
	code=$(api GET "/rest/v1/card_field_values?select=field_id&card_id=eq.$CL_CARTE&field_id=eq.$1")
	attendu "$code" "lecture de la valeur « $3 »" 200
	[ "$(jq -r 'length' "$CORPS")" != "0" ] && return 0
	code=$(api_jeton "$JETON_BIZDEV_CL" POST /rest/v1/card_field_values -H 'Prefer: return=minimal,resolution=merge-duplicates' \
		-d "$(jq -nc --arg c "$CL_CARTE" --arg f "$1" --arg wf "$WF_ID" --arg ws "$CL_ESPACE" --argjson v "$2" \
		'{card_id: $c, field_id: $f, workflow_id: $wf, workspace_id: $ws, value: $v, updated_by: "5eed0000-0000-4000-8000-000000000012"}')")
	attendu "$code" "valeur « $3 » de l'affaire" 201 204
}
CL_CHAMP_BUDGET='5eed0000-0000-4000-8000-000000000081'
CL_CHAMP_LIEN='5eed0000-0000-4000-8000-000000000086'
CL_CHAMP_DATE_SIGNATURE='5eed0000-0000-4000-8000-000000000083'
CL_CHAMP_DECIDEUR='5eed0000-0000-4000-8000-000000000085'
# La valeur d'un champ de l'affaire (la partie commune, « siret »), sous le jeton de Driss, posée si elle manque.
cl_valeur_commune() { # $1 = champ, $2 = valeur JSON, $3 = libellé
	code=$(api GET "/rest/v1/card_common_field_values?select=field_id&card_id=eq.$CL_CARTE&field_id=eq.$1")
	attendu "$code" "lecture de la valeur « $3 »" 200
	[ "$(jq -r 'length' "$CORPS")" != "0" ] && return 0
	code=$(api_jeton "$JETON_BIZDEV_CL" POST '/rest/v1/card_common_field_values?select=field_id' -H 'Prefer: return=minimal' \
		-d "$(jq -nc --arg c "$CL_CARTE" --arg f "$1" --arg w "$CL_ESPACE" --argjson v "$2" '{card_id: $c, field_id: $f, workspace_id: $w, value: $v}')")
	attendu "$code" "valeur « $3 » de l'affaire" 201 204
}

cl_affaire 'Couloirs — Cerfrance, cadrage'
CL_CERFRANCE=$CL_RATTACHEMENT
cl_affaire 'Couloirs — Lycée Vauban, atelier'
cl_etiqueter "$ET_PRIORITAIRE" 'Prioritaire'
CL_VAUBAN=$CL_RATTACHEMENT
cl_affaire 'Couloirs — Atelier jeunesse'
CL_JEUNESSE=$CL_RATTACHEMENT

cl_affaire 'Couloirs — Mairie de Rennes, données'
cl_avancer 'Couloirs — Mairie de Rennes, données' "$ETAPE_RELANCE"
cl_affaire 'Couloirs — Nordis, assistant'
cl_avancer 'Couloirs — Nordis, assistant' "$ETAPE_RELANCE"
cl_etiqueter "$ET_PRIORITAIRE" 'Prioritaire'
CL_NORDIS=$CL_RATTACHEMENT
cl_affaire 'Couloirs — Dossier sans couloir'
cl_avancer 'Couloirs — Dossier sans couloir' "$ETAPE_RELANCE"

cl_affaire 'Couloirs — MGEN Loire, portail'
cl_valeur "$CL_CHAMP_BUDGET" 64000 budget
cl_avancer 'Couloirs — MGEN Loire, portail' "$ETAPE_NEGOCIATION"
cl_etiqueter "$ET_PARTENAIRE" 'Partenaire'
cl_affaire 'Couloirs — Ville de Lyon, intranet'
cl_valeur "$CL_CHAMP_BUDGET" 120000 budget
cl_avancer 'Couloirs — Ville de Lyon, intranet' "$ETAPE_NEGOCIATION"
cl_affaire 'Couloirs — Sogexia, partenariat'
cl_valeur "$CL_CHAMP_BUDGET" 95000 budget
cl_avancer 'Couloirs — Sogexia, partenariat' "$ETAPE_NEGOCIATION"
cl_etiqueter "$ET_PARTENAIRE" 'Partenaire'

cl_affaire 'Couloirs — Orange Cyberdefense, audit'
cl_valeur "$CL_CHAMP_BUDGET" 54000 budget
cl_valeur "$CL_CHAMP_LIEN" '"https://p2enjoy.fr/propositions/orange-cyberdefense-audit"' lien-proposition
cl_valeur "$CL_CHAMP_DATE_SIGNATURE" '"2026-12-15"' date-signature-prevue
cl_valeur "$CL_CHAMP_DECIDEUR" true decideur-identifie
cl_valeur_commune "$CHAMP_SIRET" '"55210055400013"' siret
cl_avancer 'Couloirs — Orange Cyberdefense, audit' "$CL_REALISATION"

# 3. Les quatre couloirs, dans cet ordre, par les fonctions de la base sous le jeton de l'administratrice.
# Un couloir est retrouvé par son nom dans sa portée ; sinon il est créé. Rend son identifiant dans CL_ID.
cl_couloir() { # $1 = nom, $2 = portée, $3 = cible, $4 = nature, $5 = règle JSON (vide pour un couloir manuel)
	code=$(api GET "/rest/v1/lanes?select=id&workspace_id=eq.$CL_ESPACE&scope=eq.$2&name=eq.$(jq -rn --arg n "$1" '$n|@uri')")
	attendu "$code" "lecture du couloir « $1 »" 200
	CL_ID=$(jq -r '.[0].id // empty' "$CORPS")
	[ -n "$CL_ID" ] && return 0
	local charge
	if [ -n "$5" ]; then
		charge=$(jq -nc --arg s "$2" --arg t "$3" --arg k "$4" --arg n "$1" --argjson r "$5" '{p_scope: $s, p_target: $t, p_kind: $k, p_name: $n, p_rule: $r}')
	else
		charge=$(jq -nc --arg s "$2" --arg t "$3" --arg k "$4" --arg n "$1" '{p_scope: $s, p_target: $t, p_kind: $k, p_name: $n}')
	fi
	code=$(api_jeton "$JETON_ADMIN_CL" POST /rest/v1/rpc/lane_create -d "$charge")
	attendu "$code" "couloir « $1 »" 200
	CL_ID=$(jq -r '.' "$CORPS")
}
cl_couloir 'À traiter cette semaine' channel "$CL_CHANNEL" manual ''
CL_L1=$CL_ID
cl_couloir 'Négociations' channel "$CL_CHANNEL" rule "$(jq -nc --arg e "$ETAPE_NEGOCIATION" '{step_id: $e}')"
CL_L2=$CL_ID
cl_couloir 'Prioritaires' track "$CL_TRACK_STUDIO" rule "$(jq -nc --arg l "$ET_PRIORITAIRE" '{label_id: $l}')"
CL_L3=$CL_ID
# L'import d'un couloir de track : un lien, jamais une copie ; il s'ajoute sous les couloirs du channel (troisième rang).
code=$(api GET "/rest/v1/channel_lanes?select=lane_id&channel_id=eq.$CL_CHANNEL&lane_id=eq.$CL_L3")
attendu "$code" "lecture de l'import de « Prioritaires »" 200
if [ "$(jq -r 'length' "$CORPS")" = "0" ]; then
	code=$(api_jeton "$JETON_ADMIN_CL" POST /rest/v1/rpc/lane_import -d "$(jq -nc --arg c "$CL_CHANNEL" --arg l "$CL_L3" '{p_channel: $c, p_lane: $l}')")
	attendu "$code" "import de « Prioritaires » dans « Couloirs »" 200 204
fi
cl_couloir 'Silencieuses depuis 30 jours' channel "$CL_CHANNEL" rule '{"inactive_for_days": 30}'
CL_L4=$CL_ID

# 4. Les affectations du couloir manuel et l'état replié, sous le jeton de Driss, qui écrit les affaires du channel (§8).
for rattachement in "$CL_JEUNESSE" "$CL_NORDIS"; do
	code=$(api GET "/rest/v1/lane_members?select=lane_id&lane_id=eq.$CL_L1&placement_id=eq.$rattachement")
	attendu "$code" "lecture d'une affectation de « À traiter cette semaine »" 200
	[ "$(jq -r 'length' "$CORPS")" != "0" ] && continue
	code=$(api_jeton "$JETON_BIZDEV_CL" POST /rest/v1/rpc/lane_place -d "$(jq -nc --arg l "$CL_L1" --arg p "$rattachement" '{p_lane: $l, p_placements: [$p]}')")
	attendu "$code" "affectation à « À traiter cette semaine »" 200
done
code=$(api GET "/rest/v1/channel_lanes?select=collapsed&channel_id=eq.$CL_CHANNEL&lane_id=eq.$CL_L4")
attendu "$code" "lecture de l'état replié de « Silencieuses depuis 30 jours »" 200
if [ "$(jq -r '.[0].collapsed' "$CORPS")" != "true" ]; then
	code=$(api_jeton "$JETON_BIZDEV_CL" POST /rest/v1/rpc/lane_set_collapsed \
		-d "$(jq -nc --arg c "$CL_CHANNEL" --arg l "$CL_L4" '{p_channel: $c, p_lane: $l, p_collapsed: true}')")
	attendu "$code" "repli de « Silencieuses depuis 30 jours »" 200 204
fi

# 5. LE CONSTAT (§59.4) : quatre couloirs liés au channel dans cet ordre, la répartition 2 / 3 / 1 / 0 / 4 rendue par la base, le quatrième replié.
code=$(api_jeton "$JETON_ADMIN_CL" POST /rest/v1/rpc/board_lanes -d "$(jq -nc --arg c "$CL_CHANNEL" '{p_channel: $c}')")
attendu "$code" "lecture des couloirs du channel « Couloirs »" 200
[ "$(jq -c '[.|sort_by(.position)[]|[.name,.kind,.scope,.is_imported,.collapsed]]' "$CORPS")" = '[["À traiter cette semaine","manual","channel",false,false],["Négociations","rule","channel",false,false],["Prioritaires","rule","track",true,false],["Silencieuses depuis 30 jours","rule","channel",false,true]]' ] \
	|| die "les couloirs du channel « Couloirs » ne sont pas ceux du jeu, dans l'ordre (§59.1) : $(head -c 600 "$CORPS")"
code=$(api_jeton "$JETON_ADMIN_CL" POST /rest/v1/rpc/board_lane_assignment -d "$(jq -nc --arg c "$CL_CHANNEL" '{p_channel: $c}')")
attendu "$code" "lecture de l'affectation du channel « Couloirs »" 200
repartition=$(jq -r --arg a "$CL_L1" --arg b "$CL_L2" --arg c "$CL_L3" --arg d "$CL_L4" \
	'[ (map(select(.lane_id == $a))|length), (map(select(.lane_id == $b))|length), (map(select(.lane_id == $c))|length), (map(select(.lane_id == $d))|length), (map(select(.lane_id == null))|length) ] | map(tostring) | join(",")' "$CORPS")
[ "$repartition" = "2,3,1,0,4" ] || die "la répartition des affaires du channel « Couloirs » doit être 2, 3, 1, 0 et 4 hors couloir (§59.1) : $repartition"
code=$(api GET "/rest/v1/card_placements?select=current_step_id&channel_id=eq.$CL_CHANNEL&archived_at=is.null")
attendu "$code" "lecture des étapes des affaires de « Couloirs »" 200
par_etape=$(jq -r --arg p "$ETAPE_PROSPECT_GLOBAL" --arg r "$ETAPE_RELANCE" --arg n "$ETAPE_NEGOCIATION" --arg z "$CL_REALISATION" \
	'[ (map(select(.current_step_id == $p))|length), (map(select(.current_step_id == $r))|length), (map(select(.current_step_id == $n))|length), (map(select(.current_step_id == $z))|length), length ] | map(tostring) | join(",")' "$CORPS")
[ "$par_etape" = "3,3,3,1,10" ] || die "les affaires du channel « Couloirs » doivent être 3 en Prospection, 3 en Relance, 3 en Négociation, 1 en Réalisation en cours (§59.1) : $par_etape"
printf '  %-36s %s\n' 'Couloirs' "4 couloirs (1 manuel, 3 par règle dont 1 de track importé, 1 replié et vide), 10 affaires : $repartition"
info "Couloirs : un channel de démonstration à soi, dix affaires par creer_affaire et move_card, quatre couloirs par les fonctions de la base
      (répartition 2 / 3 / 1 / 0 / 4 hors couloir) — docs/SPEC-seed.md §59"
