# ADR 0070 — Badges : « Mon design de badge » (design importé, B12)

- Statut : acceptée
- Date : 3 décembre 2026
- Décideur : Toussaint (décision 6 de `claude/specification-badges-acces.md` : « Import d'un design de badge par le promoteur » ; maquettes B11 et B12 ; « Continue » du 3/12 à 9 h 25 pris comme la suite logique, B12 étant la prochaine étape annoncée).

## Contexte

Le serveur accepte depuis la PR 1 (ADR 0062, migration 7200) un design importé : image A6 de l'espace public `badge-designs`, carte CR80 facultative, éléments placés en proportions (`private.badge_layout`), bandeau automatique, option de pack `badge_custom_design`. L'application le rendait jusqu'ici avec le design 01.

## Décisions

- **Aucune migration** : tout est dans l'application.
- **Entrée** : vignette « Mon design » en tête des 13 designs (onglet *Badges* de « Modèles et designs », B11), pour l'événement ou une catégorie. Si le pack ne comprend pas le design importé (`custom_design` faux), un message le dit et rien ne s'ouvre. Un design importé enregistré se modifie par « Modifier mon design » sous l'aperçu.
- **Import** (galerie, 2400 px au plus) : décodage dans le téléphone ; image recompressée en JPEG si elle n'est ni PNG ni JPEG ou dépasse 5 Mo ; refus avec un message clair si le rapport n'est pas celui du format à 6 % près (A6 vertical, carte verticale) ou si elle est trop étroite (600 px pour l'A6, 320 px pour la carte), comme le serveur.
- **Placement proposé** : Photo, Nom, Fonction, QR, Catégorie, Validité et N° à leur place type ; le QR va dans la plus grande zone claire de l'image si elle mesure au moins 3 cm et qu'il n'y couvre aucun autre élément (une zone claire au centre de l'image ne doit pas poser le QR sur la photo ou le nom). Société, Événement et Logo s'ajoutent par les puces « Éléments affichés » ; Nom et QR ne se retirent pas.
- **Éditeur B12** : le badge réel est dessiné (image, contenu d'exemple) avec un cadre pointillé menthe par élément ; toucher choisit, glisser déplace, la poignée redimensionne. Le nom d'un cadre n'apparaît que pour l'élément choisi ou masqué par « Informations affichées », pour ne pas cacher le contenu. Éléments toujours gardés dans l'image ; QR carré de 3 cm au moins. Réglages de l'élément choisi, en haut du panneau : couleur du texte (Auto, Nuit, Blanc, Catégorie), alignement, taille automatique ou réglée ; cadre de la photo (arrondi ou rond). Bandeau automatique (filet de la couleur de la catégorie en haut). « Changer l'image » garde les éléments à leurs proportions. Quitter avec des changements demande confirmation.
- **Taille d'un texte** (`size`, laissé libre par l'ADR 0062) : proportion de la **hauteur du badge** ; sans taille, le texte remplit son cadre et se réduit s'il est long.
- **Couleur « Auto »** : Nuit ou blanc selon le contraste mesuré sur l'image, sous l'élément (luminance d'une version de 48 à 120 pixels de large ; mesurée à l'import, puis à l'affichage ou avant chaque impression). Image pas encore mesurée ou introuvable : Nuit avec un liseré blanc, lisible partout.
- **Carte CR80** : image propre facultative, placée de la même façon ; sans elle, mise en page automatique : l'image A6 recadrée (au centre) avec les éléments de l'A6 à leur place type sur une carte. « Revenir à la mise en page automatique » retire l'image de carte.
- **Enregistrement** : images envoyées une seule fois (`<structure>/<16 hexadécimaux>.png|jpg`, même en cas de nouvel essai), puis `set_badge_design` avec les informations affichées de B11. Les adresses publiques des images sont ajoutées par le dépôt aux réglages lus (`image_url`) ; le serveur ignore cette clé. Une image remplacée reste dans l'espace de stockage.
- **Rendu** : le même dessin sert à l'aperçu de B11, à l'éditeur, au PDF (A6, CR80 ; QR redessiné en vecteur par-dessus), à l'image envoyée sur un téléphone et à l'aperçu de « Imprimer ou envoyer ». Image dessinée à 1240 px de large au plus. Pas de sceau d'authenticité sur un design importé (réservé aux designs Tikéo qui l'ont). Les informations masquées dans B11 restent masquées. Une image de design introuvable à l'impression arrête l'impression avec un message (jamais un badge sans son fond).

## Conséquences

- Nouveaux fichiers : `badges/domain/badge_custom_design.dart` (`BadgeFormat` y est déplacé, réexporté par `badge_artwork.dart`), `badges/application/badge_design_image.dart` (sélecteur et analyse, remplaçables en test), `badges/presentation/artwork/badge_background.dart` (image, luminance), part `badge_art_custom.dart`, `badges/presentation/badge_custom_design_page.dart`.
- `BadgeRepository` : `uploadDesignImage`, `designImageUrl` ; codes `badge_design_*` traduits.
- Audit des contrastes : les textes posés sur l'image importée sont hors de son champ (fond inconnu à l'avance) ; la couleur « Auto » en tient lieu.
- Tests : modèle (JSON, contrôles du serveur, placement, zone claire, adresses, luminance), rendu (A6, couleur Auto, carte automatique, image introuvable à l'impression), écran (import et enregistrement, images refusées, pack sans l'option, carte CR80, quitter sans enregistrer).
