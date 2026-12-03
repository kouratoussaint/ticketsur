# ADR 0068 — Passages des badges au tableau de bord

- Statut : acceptée
- Date : 3 décembre 2026
- Décideur : Toussaint (spécification `claude/specification-badges-acces.md`, section 4 : « passages de badges par catégorie et par porte (séparés des entrées du public) »)

## Contexte

Les passages des badges ont leur propre journal (`badge_passages`, ADR 0062) : ils ne comptent ni dans le tableau de bord du public, ni dans les alertes, ni dans la facturation. Le promoteur doit pourtant voir combien de personnes accréditées sont passées, et par où.

## Décisions

- **Serveur** (migration 7500) : `event_badge_stats(événement)` → JSON v1 : badges actifs et révoqués ; aujourd'hui (jour du fuseau de l'événement) et depuis le début : passages acceptés, personnes distinctes, refus ; dernier passage ; par catégorie (badges actifs, passages et personnes du jour, passages au total) ; par porte (passages du jour et au total). Propriétaire et gestionnaires (`event_not_found` sinon). Que des compteurs : ni nom, ni téléphone, ni photo, ni QR. Pas de contrôle du pack (lire les badges ne l'exige pas ; `event_dashboard` reste inchangé).
- **Application** : carte « Badges d'accès » en bas du tableau de bord (`dashboard-badges`), affichée seulement s'il y a des badges ou des passages ; barres par catégorie (couleur de la catégorie) et par porte ; rappel « séparés des entrées du public ». Relue avec l'actualisation régulière et le tirer pour actualiser ; le canal temps réel (scans des tickets) ne la relit pas. Une erreur masque la carte sans gêner le tableau du public.

## Conséquences

- Tests SQL : refus au contrôleur, compteurs du jour et totaux, catégories et portes, aucune donnée personnelle (4 contrôles ajoutés à `99_access_badges.sql`). Tests de l'app : carte et actualisation, aucune carte sans badge ; carte dans l'audit des contrastes.
- Reste de la spécification : le design importé (B12) et « Mes badges » côté titulaire (plus tard).
