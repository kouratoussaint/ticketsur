# ADR 0063 — Badges d'accès : écrans du promoteur (PR 2a)

- Statut : acceptée
- Date : 2 décembre 2026
- Décideur : Toussaint (« Continue » du 2/12 à 16 h 05, après la PR 1 ; maquettes B1 à B10 validées, B11 et B12 prises telles que décrites dans `claude/specification-badges-acces.md`)

## Contexte

La PR 1 (ADR 0062) a posé le serveur des badges. La PR 2 de la spécification apporte les écrans du promoteur ; elle est livrée en deux parties : **2a** (cette décision) pour la liste, les catégories, la création avec photo et la fiche d'un badge ; **2b** pour le design des badges (B11) et l'import Excel/CSV.

## Décisions

- **Entrées** : ligne « Badges d'accès » sur la fiche d'un événement (propriétaire, gestionnaire) et raccourci sur l'Accueil (Organiser) vers les badges de l'événement mis en avant. Routes `/evenements/:id/badges`, `…/badges/categories`, `…/badges/nouveau`, `…/badges/:badge`, `…/badges/:badge/modifier` (zone du promoteur : un contrôleur n'y accède pas).
- **B1 · Badges de l'événement** : changement d'événement, chiffres (badges actifs, utilisés aujourd'hui, révoqués), quota du pack s'il y en a un, puces par catégorie et « Révoqués », recherche (nom, fonction, société, numéro, référence), liste (trait et pastille de la couleur de catégorie, photo, validité, passages du jour) ; appui long pour la sélection multiple : **copier vers un autre événement** de la structure, **révoquer** (motif proposé ou libre). Imprimer et envoyer arrivent avec la PR 3.
- **B2 · Catégories** : page de la liste et feuille de saisie (nom, 6 couleurs foncées lisibles en texte blanc, validité « toute la durée » ou du … au …, photo obligatoire, rappel « toutes les portes, entrées illimitées ») ; suppression d'une catégorie sans badge.
- **B3 · Créer ou modifier un badge** : catégorie, photo, nom, fonction, société, téléphone (format international, comme les tickets), validité (par défaut celle de la catégorie). Dans l'app, une catégorie « photo obligatoire » exige la photo à la création ; le serveur l'exige à l'export des QR (ADR 0062), pour garder l'import possible.
- **Photo** : prise ou importée, puis **cadrage du visage** (glisser, zoom, ovale de repère) ; découpe **portrait 3:4**, réduite à 600 × 800, JPEG ≤ 250 Ko, vignette 150 × 200 (isolat, paquet `image`) ; envoi dans `badge-photos/<structure>/<événement>/<aléa>.jpg`. Affichage par **adresse signée** (une heure), gardée en mémoire seulement : jamais dans le cache disque des images (donnée personnelle).
- **B7 · Fiche d'un badge** : photo, nom, fonction, pastilles, validité, « toutes les portes », nombre de passages (dont aujourd'hui), historique des passages (porte, heure, numéro du jour) ; Modifier ; Révoquer (avec motif, possible même événement terminé) ; Révoquer et réémettre (ouvre le nouveau badge) ; badge révoqué : date, motif, lien vers le badge qui le remplace.
- Événement clôturé, annulé ou archivé : consultation seule (bandeau), révocation toujours possible.

## Conséquences

- Aucune migration. Textes en français et en anglais ; écrans B1, B7 (actif et révoqué), catégories et création dans l'audit des contrastes (texte à 200 % compris).
- Restent : PR 2b (B11 design des badges, import Excel/CSV) et PR 3 (13 designs, B12, impression, envoi, scanner B9 et B10, tableau de bord).
