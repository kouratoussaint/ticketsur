# ADR 0067 — Badges : 13 designs, impression et envoi (B4 à B6, B8)

- Statut : acceptée
- Date : 3 décembre 2026
- Décideur : Toussaint (spécification `claude/specification-badges-acces.md`, sections 4, 5 et 7 ; « Continue » du 2/12 à 23 h 08 pour la PR 3)

## Contexte

Depuis la PR 2 (ADR 0063, 0064), le promoteur choisit le design et les informations affichées, mais aucun badge ne sort de l'application : l'aperçu de B11 était simplifié et l'export des QR (`export_access_badges`, ADR 0062) n'était pas appelé. La PR 3a (ADR 0066) a ouvert le contrôle. Cette PR 3b rend les badges imprimables et envoyables. La PR 3c reste : design importé (B12) et tableau de bord.

## Décisions

- **Un seul rendu** (`BadgeArtwork`) pour l'aperçu de B11, le PDF et l'image : 13 gabarits dessinés en code (aucune image embarquée), 4 unités logiques par millimètre. Motifs (guillochage, rayures, trame, confettis, ornements Art déco, pagne, surpiqûre, étoiles) peints sous le contenu, jamais sur le QR ni sur la photo ; sceau holographique sur les designs 01 à 04, 06, 09, 11, 12. Les informations désactivées disparaissent et le bloc central se recentre (aucun trou) ; un nom long rétrécit (2 lignes au plus). Couleur de catégorie masquée : gris neutre. Badge sans nom : « N° 12 » à la place du nom.
- **Formats** : A6 vertical (105 × 148 mm) avec fente du cordon, QR de 3,6 cm ; carte CR80 verticale (54 × 85,6 mm) avec une mise en page compacte commune (photo et nom côte à côte, QR de 3 cm, bandeau de la catégorie) et l'en-tête, les couleurs et le motif du design choisi. Polices : Nunito, Inter, Bebas Neue (Sport) ; Playfair Display, citée dans la spécification, n'est pas embarquée (le Gala utilise Nunito en capitales espacées).
- **PDF A4** (B8) : 4 badges A6 à taille réelle par feuille (jointifs, coupes pointillées au milieu) ; **9 cartes CR80** par feuille (3 × 3, 4 mm d'écart, repères aux coins) — la spécification annonçait 8, mais 9 tiennent à taille réelle en vertical. Chaque badge est rendu à environ 200 points par pouce (JPEG qualité 90, encodé dans un isolat) et **le QR est redessiné en vecteur** par-dessus, à sa position relevée au rendu. Les QR viennent de `export_access_badges` (200 par appel, journal : nombre seulement) ; badges révoqués ignorés ; photo exigée absente → message (code `badge_photo_missing`).
- **Image** (B6) : 1080 × 1920, fond Nuit, logo Tikéo, le badge A6 dans son design, « Montrez ce badge à l'entrée ». Envoi en série dans B8 : WhatsApp ou SMS au téléphone du badge (même canal que l'envoi assisté des tickets, ADR 0010), ou partage. Le message ne contient jamais le QR. Aucun journal d'envoi pour les badges (pas de table, aucune donnée personnelle ajoutée).
- **Photos** : lues par l'adresse signée de la liste ; si elle a expiré, une adresse neuve est demandée une fois ; sinon le rendu s'arrête avec « La photo du badge n° 12 n'a pas pu être chargée » (jamais un badge imprimé sans sa photo à l'insu du promoteur). En mémoire seulement, jamais dans le cache disque.
- **Entrées** : B1 « Imprimer ou envoyer » (badges affichés), action « Imprimer » de la sélection multiple, B7 « Imprimer ou envoyer » (un badge). B11 : aperçu réel avec un badge d'exemple, en A6 ou en CR80.
- **Design importé** : rendu en design 01 jusqu'à la PR 3c.

## Conséquences

- Les badges générés, importés ou créés depuis la PR 2 s'impriment et s'envoient ; le contrôle (PR 3a) les accepte.
- Aucune migration. `renderWidgetImage` (rendu hors écran avec positions) rejoint `renderWidgetPng`, qui garde son comportement.
- Tests : 13 designs × 2 formats (toutes les informations, aucune), informations masquées, PDF (pages, emplacements), feuille B8 (PDF CR80 depuis B1, sélection, image par WhatsApp et partage, badge sans téléphone, photo introuvable), rendu réel (QR exportés, PDF d'une page, image 1080 × 1920) ; aperçu de B11 dans l'audit des contrastes.
