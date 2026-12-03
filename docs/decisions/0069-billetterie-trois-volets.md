# ADR 0069 — Une seule billetterie : tickets, invitations et badges dans l'onglet Tickets

- Statut : acceptée
- Date : 3 décembre 2026
- Décideur : Toussaint (« La position et la manière de gérer les badges ne me convient pas trop. Ça devrait être au même endroit que les tickets, invitations », 3/12 à 1 h 03 ; réponses du 3/12 à 1 h 16 : recommandation validée, l'onglet garde le nom « Tickets », les invitations ont leur volet à part). Analyse : `claude/proposition-badges-billetterie.md`.

## Contexte

Les badges d'accès (ADR 0062 à 0068) avaient leur propre page, atteinte par une ligne discrète de la fiche d'un événement et une carte de l'Accueil. Elle refaisait ailleurs ce que fait l'onglet Tickets (choix de l'événement, liste, filtres, sélection, émission, import, impression). Les invitations n'étaient qu'une pastille parmi les catégories de tickets.

## Décisions (PR A)

- **Onglet « Tickets »** (nom inchangé) : sous le choix de l'événement, dans la même carte, trois volets de même largeur avec leur nombre : **Tickets** (émis hors invitations), **Invitations** (émises), **Badges** (actifs). Volet mémorisé (`tickets.volet`).
- **Tickets et Invitations** : même écran qu'avant, filtré par le serveur (migration 7600 : `event_tickets(…, p_invitation)`, null = tous, faux = tickets, vrai = invitations ; paramètre ajouté à la fin avec une valeur par défaut, les APK installées l'ignorent). Résumé, pastilles de catégories et feuille « Émettre » limités aux catégories du volet. Volet Invitations sans catégorie d'invitations : explication et lien vers la fiche de l'événement.
- **Badges** : l'ancienne page devient le volet (`BadgesVolet`) avec le même en-tête et la même carte d'événement et de volets ; résumé (actifs, utilisés aujourd'hui, révoqués), pastilles de catégories puis d'état (Actifs, Révoqués), recherche, lignes, sélection (imprimer, copier, révoquer) inchangés. Le **bouton « Émettre »** (même place, même clé que pour les tickets) propose : un badge nominatif, un lot sans nom, une liste Excel/CSV. Actions de l'en-tête : imprimer ou envoyer, design, catégories.
- **Accueil** : la carte « Badges d'accès » disparaît ; l'action rapide devient « Émettre » et propose Tickets · Invitations · Badges, puis ouvre le bon volet.
- **Fiche d'un événement** : la ligne « Badges d'accès » ouvre le volet Badges (elle sera retirée avec la section « Billetterie et accès », PR B).
- **Ancienne adresse** `/evenements/:id/badges` : redirigée par le routeur vers l'onglet Tickets, volet Badges de cet événement (liens déjà partagés). Les autres écrans des badges (fiche, création, catégories, design, import) gardent leurs adresses.

## Décisions (PR B)

- **Fiche d'un événement** : la section « Catégories » devient **« Billetterie et accès »**, en trois groupes avec chacun son « Ajouter » : *Tickets* (`category-add`), *Invitations* (`category-add-invitation`, marque « invitation » déjà posée) et *Badges d'accès* (`category-add-badge`, même feuille que la page des catégories de badges ; couleur, validité, photo obligatoire, nombre de badges ; « Voir les badges » ouvre le volet Badges). La ligne « Badges d'accès » de la carte d'informations disparaît.
- **« Modèles et designs »** : une seule entrée (`categories-templates`) et une page à deux onglets, *Tickets et invitations* (modèles des tickets) et *Badges* (13 designs, informations affichées). Les anciennes adresses (`…/modeles`, `…/badges/design`) ouvrent l'onglet correspondant.
- **Import** : chaque volet a déjà le sien (en-tête des tickets et des invitations ; « Émettre » des badges) ; pas de page d'import commune, qui n'ajouterait qu'un choix de plus.

## Conséquences

- Aucune donnée touchée, aucune fonctionnalité retirée ; un badge reste un objet distinct (règles, journal, facturation, contrôle).
- B12 (« Mon design de badge ») viendra dans l'onglet *Badges* de « Modèles et designs ».
- Tests : volets (compteurs, filtre du serveur, émission filtrée, invitations sans catégorie, badges, ancienne adresse), Accueil (« Émettre » → volet Badges) ; tests des badges passés par le volet ; captures de référence « accueil » et « tickets » refaites.
