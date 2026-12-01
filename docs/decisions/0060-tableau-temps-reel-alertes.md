# ADR 0060 — Tableau de bord en temps réel et alertes du promoteur

- Statut : acceptée
- Date : 1er décembre 2026
- Décideur : Toussaint (1/12, 11 h 53 : « tableau de bord … validé » ; proposition A6 de `claude/propositions-2026-12-01.md`)

## Contexte

Le tableau de bord se relisait toutes les 15 secondes. Pendant une soirée, le promoteur ne savait pas, sans regarder l'écran, que la salle approchait de sa capacité ou qu'une porte refusait beaucoup de monde.

## Décisions

### Temps réel (Supabase Realtime, inclus dans l'offre)

- Chaque tentative de scan envoie un signal sur le **canal privé** `dashboard:<événement>` (`realtime.send`, déclencheur `scan_attempts_live`). Le signal ne contient **aucune donnée** : l'app relit `event_dashboard`, avec les mêmes droits et le même pack qu'avant.
- Seuls le propriétaire et les gestionnaires peuvent écouter le canal : politique `tikeo_dashboard_live` sur `realtime.messages` (`private.can_watch_dashboard`).
- App : plusieurs scans rapprochés donnent une seule lecture (attente de 1,5 s). Quand le canal est ouvert, l'actualisation régulière passe de 15 s à 60 s (filet de sécurité) et la barre d'état indique « En temps réel » ; si le canal tombe, retour aux 15 s.
- Ni le signal ni les alertes ne peuvent faire échouer un scan : erreurs captées et seulement journalisées (`raise warning`).
- `realtime.messages` est partitionnée par jour et la partition n'est créée qu'une fois qu'un client s'est connecté (ou par le nettoyage périodique du service) : tant que personne n'écoute, `realtime.send` n'écrit rien (avertissement `WarnSendingBroadcastMessage`, « no partition … found »), sans effet sur les scans — et le message n'aurait atteint personne. Constaté sur le staging le 1/12, avant toute connexion d'un client Realtime (documentation Supabase : « Realtime: WarnSendingBroadcastMessage when broadcasting from the database »).

### Alertes (pendant le contrôle, statut `in_progress`)

| Alerte | Déclenchement | Fréquence |
| --- | --- | --- |
| 90 % de la capacité | personnes entrées ≥ 90 % de la capacité de l'événement | une fois par événement |
| Capacité atteinte | personnes entrées ≥ capacité | une fois par événement |
| Refus en hausse | 5 refus en 5 minutes à une même porte, doubles scans exclus (ADR 0057) | au plus une par porte et par 30 minutes |

- Destinataires : propriétaire et gestionnaires actifs dont le réglage personnel « Alertes du tableau de bord » est actif (Paramètres › Notifications, activé par défaut ; `profiles.dashboard_alerts`, `set_dashboard_alerts`). Notification dans la barre du téléphone, ouvrant le tableau de bord (`/evenements/<id>/tableau-de-bord`, ajoutée aux routes sûres) ; envoi immédiat (`private.push_kick`, pg_net) au lieu d'attendre la tâche des 5 minutes.
- Le tableau de bord affiche les alertes en bandeaux (`alerts` de `event_dashboard` : la plus haute alerte de capacité, les refus des 30 dernières minutes).
- Textes sans donnée personnelle : titre de l'événement, nom de la porte, nombres.
- Seuils fixes pour l'instant ; réglables plus tard si besoin.

### Migration 7000

`profiles.dashboard_alerts`, `set_dashboard_alerts`, `my_profile` recréée ; `private.dashboard_alerts` ; `private.push_kick`, `private.notify_dashboard_alert`, `private.dashboard_check_alerts`, `private.scan_attempt_live` (déclencheur) ; `private.can_watch_dashboard` et la politique Realtime ; `private.dashboard_alerts_json` ; `event_dashboard` recréée (`alerts`).
