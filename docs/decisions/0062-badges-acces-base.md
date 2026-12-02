# ADR 0062 — Badges d'accès : base (PR 1)

- Statut : acceptée
- Date : 2 décembre 2026
- Décideur : Toussaint (décisions du 2/12 dans `claude/specification-badges-acces.md`, section 1 ; lancement de la PR 1 le 2/12 à 14 h 58)

## Contexte

Les équipes (staff, presse, artistes, prestataires, sécurité) entrent avec des **badges nominatifs**, distincts des tickets : non vendus, hors capacité, valables sur toute la durée de l'événement. La spécification découpe le travail en trois PR ; celle-ci pose le serveur (schéma, fonctions, scan, facturation, tests). Les écrans viennent dans les PR 2 et 3.

## Décisions

### Objets (migration 7200)

- `badge_categories` (par événement) : nom unique (casse ignorée), couleur `#RRGGBB`, photo obligatoire, validité par défaut, design et informations affichées propres (null : ceux de l'événement). 30 catégories au plus par événement.
- `badge_event_settings` : design et informations affichées de l'événement (absent : design 01, informations par défaut).
- `access_badges` : nom (obligatoire), fonction, société, téléphone (format international), photo, catégorie, validité, numéro dans l'événement (1, 2, 3…), référence `TB-XXXX-XXXX`, état `active` ou `revoked` (date, auteur, motif), badge remplacé, badge copié, compteurs de passages.
- `private.badge_secrets` : empreinte HMAC et copie chiffrée du QR (mêmes clés du Vault que les tickets).
- `badge_passages` : journal de toutes les tentatives sur un badge (acceptées avec le jour et le numéro du passage dans ce jour, refusées).
- Aucune lecture directe des tables (RLS sans politique, droits retirés) : tout passe par les fonctions.

### QR

- **`TB1.` + 43 caractères** (32 octets aléatoires en base64url), propre aux badges ; le format des tickets `TS1.` ne change pas (règle 8). Pas de QR dynamique ni de QR lien.
- Jamais de jeton en clair en base ni dans un journal ; `export_access_badges` (1 à 200 badges actifs, gestionnaires) le rend pour l'impression ou l'envoi et journalise le **nombre** seulement.
- Catégorie « photo obligatoire » : l'export refuse un badge sans photo (`badge_photo_missing`). La création reste possible sans photo, pour l'import d'une liste avant les photos.

### Validation au scan

- `validate_scan` reconnaît le préfixe `TB1.` **après** les contrôles communs (session, idempotence par `request_id`, débit, affectation à l'événement et à la porte, contrôle en cours) et passe la main à `private.scan_badge`. En ligne seulement, comme les tickets.
- **Entrées illimitées** : un badge actif dont le jour (fuseau de l'événement) est compris dans sa période est accepté à chaque passage, à toutes les portes de l'événement. Mise à jour atomique de la ligne (verrou) : la révocation simultanée est vue (le scan attend puis répond « révoqué »).
- **Période** en dates : validité du badge, sinon celle de la catégorie, sinon les dates de début et de fin de l'événement (fuseau de l'événement) ; toujours comprise dans les dates de l'événement.
- Réponse v1 (champs ajoutés, `ticket` absent) : `kind: "badge"`, `badge { public_reference, number, holder_name, job_title, company, category, color, photo_path, valid_from, valid_until, passage, revoked_at, revoked_reason }`. Résultats : `accepted` (numéro du passage du jour), `revoked`, `expired` (= **hors période**, avant ou après), `wrong_event` (rien du badge n'est révélé), `not_found`. Les valeurs de `scan_result` ne changent pas.
- Le contrôleur reçoit photo, nom, fonction et catégorie même si ces informations sont masquées sur le badge imprimé.
- **Journal à part** (`badge_passages`) : les passages ne comptent **ni dans les entrées réelles** de la facturation à l'usage (`billing_entries` lit `scan_attempts`), ni dans le tableau de bord et les alertes du public. Le débit de 120 scans par minute et par contrôleur compte tickets et badges ensemble.

### Gestion

- Création par lot (1 à 500, ligne fautive indiquée), modification d'un badge actif (clés présentes seulement), photo, révocation par lot avec motif (à tout moment, même événement clôturé), **réémission** (l'ancien est révoqué, un nouveau badge avec un nouveau QR le remplace ; une seule réémission par badge).
- **Copie vers un autre événement de la même structure** (les données personnelles ne passent pas d'une structure à l'autre) : nouveaux badges, nouveau QR, validité de l'événement cible ; catégorie choisie (`p_category_map`), sinon même nom, sinon créée à l'identique ; un badge déjà copié (copie active) est ignoré ; quotas de l'événement cible vérifiés.
- Duplication d'un événement : catégories de badges (design et informations affichées compris, validité par défaut remise aux dates du nouvel événement) et réglages copiés ; jamais les badges.
- Effacement d'une structure (corbeille, 30 jours) : nom, fonction, société, téléphone et photo des badges effacés, ainsi que le détail du badge dans les réponses de scan gardées pour l'idempotence.
- Maintenance : création, modification et révocation bloquées ; les passages à l'entrée continuent.

### Design et informations affichées

- Design Tikéo : numéro 1 à 13. Design importé : image PNG ou JPG de l'espace public `badge-designs` (dossier de la structure), format A6 vertical (rapport 148/105 à 6 % près, 600 px de large au moins) et carte CR80 verticale facultative (85,6/54, 320 px au moins) ; éléments `photo`, `name`, `job_title`, `company`, `category`, `validity`, `number`, `event`, `logo`, `qr` placés en proportions (0 à 1) ; nom et QR obligatoires ; QR carré d'**au moins 3 cm** (largeur × largeur du format) ; textes : couleur Auto, Nuit, Blanc ou Catégorie, alignement, taille facultative ; photo ronde ou arrondie ; bandeau automatique (activé par défaut).
- Informations affichées : photo, fonction, société, nom et couleur de catégorie, validité, numéro, événement, logo, sceau (oui par défaut), « Strictement personnel » (non par défaut). Nom et QR ne sont pas réglables.

### Photos

- Espace **privé** `badge-photos`, dossier `<structure>/<événement>/` ; dépôt et suppression par les propriétaires et gestionnaires ; lecture (URL signée) par eux et par les **contrôleurs affectés pendant le contrôle** (photo d'un badge de l'événement). Aucune pièce d'identité n'est demandée ni stockée.

### Packs

- Option chiffrée **`access_badges`** : badges non révoqués **par événement**, dans les deux systèmes (forfait et usage) ; supplément par tranche ; 0 sans supplément = indisponible. Absente d'un pack : illimitée (aucune fonctionnalité retirée ; les packs existants ne changent pas).
- Option oui / non **`badge_custom_design`** (design de badge importé), comme `custom_design` pour les tickets.
- Vérifiée après chaque insertion (création, réémission, copie) sous le verrou de l'événement. L'app connaît les deux options (console des packs, Mon pack).

### Journal d'audit

`badge_category.created|updated|deleted`, `badge_design.updated`, `badges.created`, `badge.updated` (noms des champs modifiés), `badges.revoked`, `badge.reissued`, `badges.copied`, `badges.exported` : compteurs et identifiants seulement, jamais de nom, téléphone, motif ni QR.

## Conséquences

- Aucun écran ne change dans cette PR, hors les deux options de pack et les libellés du journal. L'app refuse encore les QR `TB1.` avant l'envoi : le scan des badges s'ouvre avec la PR 3 (verdicts B9 et B10).
- Tests SQL (`99_access_badges.sql`, rejoués sur le staging) et de concurrence (`run_badge_concurrency.sh` : 30 scans simultanés d'un badge, révocation pendant un scan, réémissions et créations simultanées).
