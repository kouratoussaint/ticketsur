# ADR 0066 — Badges d'accès au contrôle (B9, B10)

- Statut : acceptée
- Date : 2 décembre 2026
- Décideur : Toussaint (spécification `claude/specification-badges-acces.md`, maquettes B9 et B10 validées le 2/12 ; « Continue » du 2/12 à 23 h 08 pour la PR 3)

## Contexte

Depuis l'ADR 0062, le serveur valide les QR des badges (`TB1.`) dans `validate_scan` et répond `kind: "badge"` avec le titulaire, la catégorie, la photo, la période et le numéro du passage du jour. L'application rejetait encore ces QR avant l'envoi : un badge ne pouvait pas être contrôlé. La PR 3 de la spécification est découpée : 3a contrôle (cette décision), 3b designs, impression et envoi, 3c design importé et tableau de bord.

## Décisions

- **Lecture** : le scanner (caméra et saisie manuelle) accepte `TS1.` et `TB1.` suivis de 43 caractères ; tout autre contenu reste refusé sans appel au serveur. Le jeton n'apparaît toujours dans aucun journal (`TicketQrPayload` le masque).
- **Verdict d'un badge** (`ScanVerdict.isBadge`, `BadgeScan`) : mêmes règles de sûreté que les tickets (version 1, même `request_id`, `validation_id` exigé pour un accepté, sinon « état à confirmer », jamais vert). Titres « ACCÈS AUTORISÉ » et « ACCÈS REFUSÉ » ; raisons propres : badge valide, révoqué, hors de sa période de validité, inconnu, d'un autre événement.
- **B9 accepté** : carte blanche à couleurs fixes avec le bandeau de la catégorie (texte blanc ou Nuit selon le contraste), **grande photo** (portrait 3:4, 168 de large) à comparer au porteur, nom (« Badge n° 12 » sans nom, ADR 0065), fonction et société ; puis « Passage n° 3 aujourd'hui · porte » et la référence. La photo est lue par une adresse signée (une heure) que le contrôleur affecté peut obtenir pendant le contrôle (politique de l'ADR 0062), en mémoire seulement, jamais dans le cache disque. Sans photo ou photo inaccessible : mention à la place.
- **B10 révoqué** : carte sans photo (nom, catégorie), « Révoqué le 2 déc. à 14:05 » (heure du fuseau de l'événement), motif, consigne « Retenez le badge et prévenez l'organisateur. ». **Hors période** : période de validité et « Le titulaire doit voir l'organisateur. ». **Autre événement** et **inconnu** : aucune carte (le serveur ne révèle rien).
- **Compteurs du poste** : un passage de badge compte comme une entrée ou un refus du poste sur ce téléphone (ce que voit le contrôleur à sa porte). Le tableau de bord du public et la facturation restent sans les badges (ADR 0062).
- **Historique du contrôleur** (migration 7400) : `my_recent_scans` ajoute les passages de badges (`badge_passages`) avec la colonne `kind` (`ticket` | `badge`), la référence et la catégorie seulement ; badge inconnu ou d'un autre événement sans référence. Fonction supprimée puis recréée (type de retour) ; les APK installées lisent les colonnes par leur nom.

## Conséquences

- Les badges générés depuis la PR 2 se contrôlent dès cette version, à condition d'avoir leur QR : l'impression et l'envoi arrivent avec la PR 3b (d'ici là, rien ne permet de sortir un QR de badge depuis l'app).
- La recherche à la porte (« QR perdu ? ») reste réservée aux tickets.
- Tests : lecture des réponses de badge, écrans B9 et B10 (clair, sombre, contrastes, 200 %), parcours du contrôleur avec un QR `TB1.`, historique ; SQL : historique avec passages de badges (3 contrôles ajoutés à `99_access_badges.sql`).
