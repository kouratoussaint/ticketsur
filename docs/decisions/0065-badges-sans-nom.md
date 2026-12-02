# ADR 0065 — Badges d'accès sans nom, générés en lot

- Statut : acceptée
- Date : 2 décembre 2026
- Décideur : Toussaint (« Les badges doivent pouvoir être générés par lot sans forcément entrer des infos (nom, prénoms, etc) », 2/12 à 22 h 12)

## Contexte

La spécification des badges (`claude/specification-badges-acces.md`) rendait le badge nominatif : nom obligatoire (ADR 0062). Toussaint veut aussi des badges génériques, produits en nombre, sans saisie (bénévoles, staff d'un prestataire, badges de réserve).

## Décisions

- **Nom facultatif** partout (migration 7300) : `access_badges.holder_name` accepte `null` ; `private.badge_check_texts` ne lève plus `badge_holder_required`. Création (un ou plusieurs), modification (ajouter le nom plus tard, ou le retirer), copie et réémission gardent l'absence de nom. Rien d'autre ne change : catégorie obligatoire, période, quota du pack, numérotation, QR `TB1.`, révocation, journal sans donnée personnelle.
- **Générer en lot** (B1, bouton « Générer en lot (sans nom) ») : catégorie, nombre (1 à 500 par génération ; 10, 25, 50 ou 100 en un appui), validité (celle de la catégorie par défaut) ; chaque badge a son numéro et son propre QR ; quota du pack vérifié avant l'envoi (et par le serveur). Les catégories « photo obligatoire » ne sont pas proposées : un badge sans photo n'y serait pas imprimable (l'export des QR l'exige, ADR 0062).
- **Affichage** : un badge sans nom s'appelle « Badge n° 12 » (liste, fiche, révocation), avec un pictogramme à la place des initiales ; dans B3, le nom devient « Nom et prénom (facultatif) ».
- **Scan** : inchangé ; la réponse ne contient pas `holder_name` pour un badge sans nom (catégorie, couleur, numéro, validité, photo s'il y en a une). Le verdict B9 (PR 3) affichera le numéro et la catégorie.
- **Import Excel/CSV** : inchangé (une liste sert à nommer les personnes ; une ligne sans nom reste signalée).
- **Impression** (PR 3) : sur un badge sans nom, la place du nom reçoit le numéro (« N° 12 ») ou reste vide selon le design.

## Conséquences

- Un badge sans nom ni photo se contrôle par sa catégorie, sa couleur et sa validité seulement : à réserver aux accès où l'identité importe peu. La spécification est mise à jour (décision 11).
- Tests SQL : génération de 3 badges sans nom, nom ajouté puis retiré, scan sans nom ; tests de l'app : génération de 25 badges, nom ajouté depuis la fiche ; fiche d'un badge sans nom dans l'audit des contrastes.
