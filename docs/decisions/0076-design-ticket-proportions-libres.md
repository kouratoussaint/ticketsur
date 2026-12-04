# ADR 0076 — Design importé : plus aucune image en 2,4 × 1 imposée

- Statut : acceptée
- Date : 4 décembre 2026
- Décideur : Toussaint (4/12, 11 h 14 : « j'ai essayé mon propre design mais ça demande toujours une image en 2,4 × 1 »).

## Contexte

L'ADR 0075 a libéré les proportions du design d'invitation importé depuis « Importer mon design », dans la grille des modèles d'invitation. Mais deux chemins demandaient encore une bande de 2,4 × 1 (de 1,5:1 à 4:1) :

- le bouton « Importer un design » des thèmes de tickets, qu'une catégorie d'invitations atteint par « Utiliser un thème de ticket » (ou directement, si elle avait déjà un thème) ;
- l'import d'un design pour une catégorie de tickets.

## Décisions

- **Catégorie d'invitations** : tous les boutons d'import mènent à l'import d'un design d'invitation (proportions libres, taille à l'impression A6, A5, A4 ou bande, ADR 0075), avec le même texte d'aide. Après l'import, l'éditeur montre « Mon design ». Un design de ticket déjà enregistré sur une catégorie d'invitations reste affiché et imprimé comme avant.
- **Catégorie de tickets** (migration 8100) : un design importé accepte des proportions de 1:4 à 4:1 et 400 px au moins sur le grand côté. Une bande horizontale d'environ 2,4 × 1 reste conseillée. Le ticket s'imprime comme une bande, de 2 à 8 par feuille : la planche choisit déjà colonnes et orientation d'après les proportions, et avertit ou bloque si le QR est trop petit. Le QR occupe au moins 35 % du **petit côté**. Pour une bande horizontale, c'est la hauteur : rien ne change pour les designs existants. Le serveur refuse des proportions hors de 1:4 à 4:1 (`template_format_invalid`) et un QR trop petit (`template_qr_too_small`). La contrainte de table suit la même règle.
- Rien ne change pour les jetons, la validation, les quotas ni la facturation.

## Conséquences

- Migration 8100 ; test SQL `99_ticket_design_free_size.sql` (6 vérifications).
- App : `QrPlacement.minSizeFor(band, aspect)` = 35 % × min(1, proportions) ; `clamped(aspect)` utilise ce minimum par défaut ; `defaultPlacement` place un QR à 60 % du petit côté si aucune zone claire ne convient ; `_import` renvoie vers `_importInvitation` pour une catégorie d'invitations et accepte `importableImage` pour un ticket. Textes `templateImportHint`, `templateErrorFormat`, `templateErrorQrTooSmall` et `placementMinReached` mis à jour.
