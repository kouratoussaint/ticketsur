# ADR 0075 — Design d'invitation importé : proportions libres, taille à l'impression

- Statut : acceptée
- Date : 3 décembre 2026
- Décideur : Toussaint (3/12, 18 h 24 : « la taille des designs d'invitation que j'importe est fixée ; ne la fixe pas, mais gère-la bien »).

## Contexte

Depuis l'ADR 0074, un design d'invitation importé devait avoir les proportions d'une carte A6 (à 6 % près, 600 px au moins) ou d'un ticket, et une carte s'imprimait toujours en A6. Une image carrée, une invitation A5 (mêmes proportions que l'A6, mais pensée plus grande) ou une affiche plus allongée étaient refusées ou imprimées trop petites.

## Décisions

- **Proportions libres** : toute image de 1:4 à 4:1, avec 400 px au moins sur le grand côté, est acceptée. Au-delà, l'app explique pourquoi l'image est refusée.
- **Taille à l'impression** (migration 8000, colonne `card_size`) : A6 (148 × 105 mm, 4 par feuille A4), A5 (210 × 148 mm, 2 par feuille) ou A4 (297 × 210 mm, 1 par feuille), dans l'orientation de l'image (`format` = `a6_landscape` pour une image plus large que haute, `a6_portrait` sinon, pour un design importé). Une image aux proportions d'un ticket (1,5:1 à 4:1) peut aussi s'imprimer en bande, de 2 à 8 par feuille ; c'est la proposition par défaut à partir de 2:1. La taille proposée par défaut d'une carte est A6. Le promoteur la change dans l'écran de placement.
- **Sans déformation** : l'image est posée dans le cadre de sa taille, en pleine largeur ou en pleine hauteur, et centrée. L'écran indique la taille réelle (« Carte imprimée à 14,8 × 14,8 cm »). Une carte plus petite que son cadre est entourée d'un trait de coupe fin. Les repères au bord de la feuille marquent les cadres.
- **QR** : toujours au moins 2,5 cm à l'impression, calculé sur la taille réelle de la carte. En changeant de taille, le QR grandit s'il le faut. La contrainte de table descend à 5 % de la hauteur (une carte A4 en hauteur). Le serveur refuse un QR trop petit (`template_qr_too_small`), une taille inconnue ou une taille sur une bande (`template_invalid`), une image trop petite ou trop allongée (`template_format_invalid`).
- **Netteté** : l'écran avertit, sans bloquer, quand l'image donne moins de 150 points par pouce à la taille choisie.
- **Données** : `card_size` vaut `a6` pour tout le reste (modèles d'invitation, thèmes, designs de tickets) ; `template_json` ne l'écrit que s'il n'est pas `a6`. Journal `ticket_template.updated` : `size` pour une carte A5 ou A4. Rien ne change pour les jetons, la validation, les quotas ni la facturation.

## Conséquences

- Migration 8000 ; test SQL `99_invitation_free_size.sql` (8 vérifications) ; deux cas de `99_invitation_custom_design.sql` adaptés (les proportions ne sont plus refusées).
- App : `CardSize` (`a6`, `a5`, `a4`, `perSheet`), `cardBoxMm`, `cardPrintSizeMm(…, size:)`, `templatePrintSizeMm`, `QrPlacement.minSizeFor(…, size:)`, `importableImage`, `importPrintOptions`, `CustomTemplate.cardSize|withPrint`, `TicketTemplate.cardSize` ; PDF : groupes par format et taille, `_addCardPages(…, size)` (feuille dans l'orientation qui loge le plus de cadres), `cardSheetCount` ; `showPrintSheet(cardSheets:)`.
- Les 8 modèles d'invitation restent en A6 ou en bande.
