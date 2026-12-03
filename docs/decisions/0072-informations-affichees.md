# ADR 0072 — Informations affichées sur les tickets et les invitations

- Statut : acceptée
- Date : 3 décembre 2026
- Décideur : Toussaint (décision 5 de `claude/specification-invitations-impression.md`, maquettes I4 et I5 validées le 2/12 ; « continue » du 3/12 à 13 h 00 pris comme la suite logique : PR 2 de cette spécification, annoncée comme prochaine étape).

## Contexte

Le dessin d'un ticket (12 thèmes, design importé) montrait toujours les mêmes informations. La spécification demande de pouvoir les activer ou les désactiver, pour les tickets et pour les invitations, par catégorie, le réglage de l'événement servant de point de départ.

## Décisions

- **Données** (migration 7700) : `events.ticket_fields` et `events.invitation_fields` (réglages de l'événement), `ticket_categories.display_fields` (réglage propre d'une catégorie ; null = comme l'événement, selon que la catégorie est une invitation ou non). Le réglage est porté par la catégorie et non par `ticket_category_templates` (la spécification l'y suggérait à titre indicatif) : une catégorie sans modèle enregistré doit pouvoir être réglée. Null partout = valeurs par défaut de l'application.
- **Clés** fixes et booléennes : `photo, title, tagline, datetime, venue, category_name, price, holder, org_logo, org_name, scan_here, number, reference, personal_notice, free_text, formula, entries, invitation_mention, tikeo_logo, qr` ; textes `free_text_value` (80 caractères) et `formula_value` (120). Le serveur garde les clés connues, resserre les textes et refuse `title`, `qr` ou `tikeo_logo` à faux (`ticket_fields_invalid`) et les textes trop longs (`ticket_fields_text_too_long`).
- **Fonctions** : `event_ticket_display(événement)` (propriétaire, gestionnaire ; réglages de l'événement et, par catégorie, réglage propre, prix indicatif et règle d'entrée) ; `set_ticket_fields(événement, catégorie | null, invitation, réglage | null)` (événement clôturé, annulé ou archivé : `event_locked` ; catégorie d'un autre événement : `category_not_found`). Journal `ticket_fields.updated` : portée, type, noms des clés changées, jamais les textes. `my_tickets` reçoit une colonne `display` (réglage effectif, prix, règle d'entrée). `duplicate_event` recopie les réglages.
- **Valeurs par défaut** (spécification, section 5) : tout affiché sauf prix et mention libre ; « Strictement personnel » désactivé pour les tickets, activé pour les invitations ; formule, nombre d'entrées et mention « INVITATION » activés pour les invitations. Un ticket sans réglage garde exactement son dessin d'avant ; une invitation gagne par défaut la formule, le nombre d'entrées et « Strictement personnel ».
- **Ce qui concerne chaque type** : la formule, le nombre d'entrées et la mention « INVITATION » ne valent que pour les invitations ; le prix seulement pour les tickets (absent si la catégorie n'a pas de prix indicatif) ; « Scannez ici » reste sur les invitations ; la mention libre n'apparaît qu'avec un texte. Titre, logo Tikéo et QR toujours.
- **Formule** : texte libre où `{structure}` est remplacé par le nom de la structure ; par défaut « {structure} a le plaisir de vous inviter au » (traduit).
- **Dessin des thèmes, sans trou** : pastilles sombres « Strictement personnel » (en haut à droite), prix et nombre d'entrées (à droite du type ou de « INVITATION ») ; formule en italique au-dessus du titre (titre légèrement remonté) ; accroche puis mention libre sous le titre ; filet et ligne date, heure, lieu seulement s'il reste quelque chose à y montrer ; logo et nom de la structure, « Scannez ici », numéro, référence, nom de la catégorie et photo masquables un à un. **Design importé** : seuls le nom, le numéro et la référence sont réglables (« Déjà dans votre image » pour le reste) ; le bloc blanc disparaît s'il n'a plus rien à montrer.
- **Partout** : aperçus des modèles, image partagée, PDF (fond par catégorie et parties vectorielles), « Mon ticket » du spectateur (comme le promoteur l'a conçu). Le contrôleur voit au scan ce qu'il voyait avant.
- **Écrans** : « Modèles et designs » › onglet Tickets et invitations › carte « Informations affichées » (Sur les tickets, Sur les invitations : réglage de l'événement, I4) ; éditeur d'un modèle › « Informations affichées » (réglage de la catégorie, I5) avec « Comme l'événement » (réglage de l'événement montré, non modifiable ; désactivé, il sert de point de départ). Aperçu fixe en haut, mis à jour en direct ; avertissements si le nom de la catégorie ou la référence sont masqués ; « Informations affichées propres à cette catégorie » sur la liste des modèles.

## Conséquences

- Migration 7700 ; test SQL `99_ticket_fields.sql` (22 vérifications), dans `db-test.sh` et l'acceptation du staging.
- App : `ticket_templates/domain/ticket_fields.dart` (`TicketField`, `TicketFields`, `TicketDisplay`, `TicketDisplaySettings`), `TicketArt.display`, `TicketArtwork(display:)`, `TicketTemplateRepository.display|saveFields`, `eventTicketDisplayProvider`, `ticket_fields_page.dart` (`TicketFieldsPage`, `openTicketFields`), `WalletTicket.display`.
- Les modèles d'invitation (8 modèles, formats carte) viendront avec la PR 3 et reprendront ces réglages.
