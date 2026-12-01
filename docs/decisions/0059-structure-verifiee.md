# ADR 0059 — Badge « Structure vérifiée »

- Statut : acceptée
- Date : 1er décembre 2026
- Décideur : Toussaint (1/12, 11 h 53 : « Badge … validé » ; proposition A4 de `claude/propositions-2026-12-01.md`)

## Contexte

N'importe qui peut créer une structure et publier un événement. Le public n'a aucun moyen de distinguer un promoteur connu d'un faux compte qui imite son nom.

## Décisions

- **Vérification hors de l'app** (documents, contacts), puis badge donné depuis la console : fiche d'une structure › « Marquer comme vérifiée » (motif facultatif). Retrait par « Retirer le badge vérifié », motif obligatoire. Permission « org_status » (super administrateur, support, modération). Le propriétaire est prévenu (réglage « Prévenir » de la console).
- **Migration 6900** : `organizations.verified_at`, `verified_by` ; `admin_set_organization_verified(structure, vérifiée, motif, prévenir)` ; journal `admin.organization_verified` / `admin.organization_unverified` sans détail (motif dans le journal de la console seulement).
- **Changer le nom retire le badge** (déclencheur `organizations_verification_lapse`, journal `organization.verification_lapsed`) : un badge ne doit pas pouvoir passer à un autre nom. Le formulaire de la structure prévient le propriétaire avant ; l'équipe peut redonner le badge.
- **Où il s'affiche** : à côté du nom de la structure sur la fiche publique d'un événement, sur la page publique de la structure, dans le Profil du promoteur et dans la console (liste et fiche). Un appui explique ce que le badge garantit (l'identité de la structure, pas chaque événement). Pas dans les tuiles des listes, qui ne montrent pas la structure.
- Lectures : `public_event` (`organization.verified`), `public_organization` (`verified`, `verified_at`), `my_organizations`, `admin_organizations`, `admin_organization_detail` (`verified_at`).
