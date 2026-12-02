# ADR 0064 — Badges d'accès : design des badges et import d'une liste (PR 2b)

- Statut : acceptée
- Date : 2 décembre 2026
- Décideur : Toussaint (« Continue » du 2/12 à 16 h 05 ; B11 prise telle que décrite dans `claude/specification-badges-acces.md`, sections 4, 5 et 7)

## Contexte

Seconde partie de la PR 2 de la spécification des badges (la première : ADR 0063). Le serveur enregistre déjà le design et les informations affichées par événement ou par catégorie (`set_badge_design`, ADR 0062) et crée des badges par lot de 500.

## Décisions

- **B11 · Design des badges** (`/evenements/:id/badges/design`, icône palette de B1) :
  - portée : « Tout l'événement » ou une catégorie ; pour une catégorie, « Comme l'événement » (réglage vide côté serveur) ou un design et des informations propres ;
  - les **13 designs** (nom et numéro, vignette), choix enregistré en `{kind: builtin, design: n}` ;
  - **informations affichées** (section 7) : photo, fonction, société ou média, nom et couleur de la catégorie, validité, numéro, événement, logo, « Strictement personnel » (non par défaut), sceau ; nom et QR toujours affichés (interrupteurs bloqués) ; avertissement si le nom de la catégorie est masqué ;
  - **aperçu simplifié** (couleurs du design, couleur de la catégorie, informations affichées, taille du texte du téléphone sans effet sur le dessin) ; le rendu final des 13 designs, « Mon design » (import d'une image, B12) et l'impression arrivent avec la PR 3. Un design importé déjà enregistré reste appliqué tant qu'aucun autre n'est choisi.
- **Import Excel/CSV** (`/evenements/:id/badges/importer`, bouton « Importer une liste » de B1) : même lecture que l'import des tickets (.xlsx et CSV, 5 Mo, 1 000 lignes) ; colonnes reconnues par leur en-tête : nom (ou prénom et nom), fonction (poste, rôle…), société ou média, téléphone, catégorie (sans casse ni accents) ; sans en-tête, la première colonne remplie est le nom ; catégorie par défaut au choix pour les lignes sans catégorie ; lignes en erreur listées (nom manquant ou trop long, téléphone invalide, fonction ou société trop longue, catégorie inconnue) ; aperçu ; création par lots de 500 ; quota du pack vérifié avant l'envoi. Validité : celle de la catégorie. Les photos s'ajoutent ensuite, badge par badge (la catégorie « photo obligatoire » bloque seulement l'export des QR, ADR 0062).

## Conséquences

- Aucune migration. Textes en français et en anglais ; écrans du design et de l'import dans l'audit des contrastes.
- La PR 2 de la spécification est terminée ; reste la PR 3 (13 designs en A6, CR80 et image, B12, impression B8, envoi, scanner B9 et B10, tableau de bord).
