# ADR 0061 — Centre de notifications

- Statut : acceptée
- Date : 1er décembre 2026
- Décideur : Toussaint (1/12, 13 h 45 : « Je peux avoir un centre de notifications ? »)

## Contexte

Une notification balayée dans la barre du téléphone était perdue : rien dans l'app ne permettait de la relire.

## Décisions

- **Contenu** : les notifications des **30 derniers jours** (durée de conservation de la file `push_outbox`) reçues par le compte ou l'appareil :
  - messages personnels du compte connecté (support, rappels, alertes du tableau de bord, console…) ;
  - messages par sujet : annonces des publics du compte, calculés par le serveur (`private.my_audiences`, l'app ne peut pas demander ceux d'un autre public) ; nouveaux événements des villes et changements des événements suivis, selon les sujets de l'appareil (publics).
  - Un message remplacé dans la barre du téléphone (même `tag`) n'apparaît qu'une fois, le plus récent.
- **Migration 7100** : `my_notifications(sujets, limite ≤ 100)`, ouverte aux visiteurs (sans messages personnels) et aux comptes ; index sur `push_outbox`.
- **Écran** `/notifications` : regroupé par jour (Aujourd'hui, Hier, date), nouvelles marquées d'un trait menthe, un appui ouvre la page liée (routes sûres seulement), tirer pour actualiser, « Tout effacer » (avec confirmation).
- **Cloche** avec point rouge s'il y a du nouveau, dans les en-têtes de l'Explorer (avec ou sans compte), de l'Accueil du promoteur, de Mes tickets et du Contrôle ; ligne « Notifications » dans le Profil.
- **Lu et effacé** : gardés sur le téléphone, par compte (préférences `notifications.seen.<compte>` et `notifications.cleared.<compte>`, ou `…appareil` sans compte). Rien n'est ajouté côté serveur ; deux téléphones du même compte ont chacun leur état.
- La liste est relue à l'ouverture du centre, à l'arrivée d'un message app ouverte et au retour dans l'app.
- L'en-tête héros range ses actions dans un `Expanded` : une action `Flexible` (ville de l'Explorer) prend la place restante, pour loger la cloche sur un écran de 360 de large.
