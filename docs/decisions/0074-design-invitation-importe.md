# ADR 0074 — Design d'invitation importé

- Statut : acceptée
- Date : 3 décembre 2026
- Décideur : Toussaint (décisions 3 et 4 de `claude/specification-invitations-impression.md`, maquette I6 validée le 2/12 ; « continue » du 3/12 à 17 h 05 pris comme la suite annoncée : PR 3b, import d'un design d'invitation).

## Contexte

Après les 8 modèles d'invitation (ADR 0073), la spécification demande que le promoteur puisse importer son propre carton : une image dont le format est reconnu d'après ses proportions, sur laquelle Tikéo pose le QR, le nom de l'invité et le numéro, dans une couleur et une police choisies. Le titre, la date et le lieu sont déjà dans l'image.

## Décisions

- **Données** (migration 7900) : un design importé (`kind = 'custom'`) a désormais un `format` (`band`, `a6_landscape`, `a6_portrait`) et, pour une invitation, `holder_color` et `number_color` (`auto_nuit`, `auto_white`, `nuit`, `white`, `gold`) et `holder_font` (`simple` = Inter, `elegant` = Playfair Display, `script` = Yellowtail). Les trois vont ensemble ; une carte les exige ; le style exige un nom placé (`holder_x/y`). Une carte ou un style n'est accepté que pour une catégorie d'invitations (`template_invalid`, « Design réservé aux catégories d'invitations. »). Le design de ticket importé ne change pas (bande, blocs blancs, aucun style).
- **Format** : carte si les proportions sont à 6 % près de l'A6 (148:105 ou 105:148) avec 600 px au moins sur le grand côté (sinon `template_format_invalid`) ; bande si elles sont celles d'un ticket (1,5:1 à 4:1). Autrement, l'app affiche « Format non reconnu » avec les trois formats acceptés.
- **Taille réelle** : une carte importée garde ses proportions ; elle est posée dans la carte A6 sans être déformée (pleine largeur ou pleine hauteur, centrée). Le QR doit mesurer au moins 2,5 cm une fois imprimé (`qr_size` × hauteur imprimée, `template_qr_too_small`) ; la contrainte de table passe à « 0,1 à 1, et 0,35 au moins pour une bande ». Une bande d'invitation garde la règle des tickets (35 % de la hauteur).
- **« Auto »** : l'app mesure la luminance de l'image réduite (240 px) et choisit Nuit sur un fond clair, blanc sur un fond sombre, sous chaque texte ; la couleur suit le texte quand on le déplace. Elle est enregistrée avec la couleur retenue (`auto_nuit`, `auto_white`), pour que l'écran, le PDF et « Mon ticket » l'écrivent sans relire l'image.
- **Rendu commun** : `customInvitationTexts` (domaine) donne la place, la police, la taille et la couleur du numéro, de la référence et du nom, partagées par l'écran et le PDF (polices TTF intégrées, ADR 0073). Pas de bloc blanc : le texte est écrit sur l'image. Le QR garde sa marge blanche.
- **Écran I6** : « Importer mon design » en tête de la grille des modèles d'invitation (avec les formats et tailles conseillés), puis l'écran de placement : format détecté, QR (glisser, pincer, curseur ; taille imprimée en cm sur une carte, message au minimum), numéro et référence, nom de l'invité, couleurs Auto, Nuit, Blanc, Or, polices Simple, Élégante, Manuscrite. Un design d'invitation enregistré rouvre l'éditeur sur les modèles d'invitation (« Mon design · format », « Placer les éléments »). La copie ne propose que les catégories d'invitations. Liste des modèles : « Design d'invitation importé · format ».
- **Stockage et pack** : comme les designs de tickets importés (bucket `event-covers`, option `custom_design`). Rien ne change pour les jetons `TS1.`, la validation, les quotas ni la facturation.

## Conséquences

- Migration 7900 ; test SQL `99_invitation_custom_design.sql` (16 vérifications), dans `db-test.sh` et l'acceptation du staging.
- App : `CustomTemplate.format|style|invitation|minQrSize|withStyle`, `CustomInk`, `CustomFont`, `CustomInvitationStyle`, `detectImportFormat`, `cardPrintSizeMm`, `QrPlacement.minSizeFor`, `clamped(min:)`, `customInvitationTexts`, `defaultInvitationPlacement`, `ImageLuma`, `imageLuma`, `lumaIn`, `withAutoInks` ; `AnalyzedImage.luma` ; `TemplatePlacementPage(luma:)` renvoie le design complet.
- **La spécification `claude/specification-invitations-impression.md` est livrée.**
