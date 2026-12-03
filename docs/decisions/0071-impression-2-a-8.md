# ADR 0071 — Impression A4 : de 2 à 8 tickets par feuille

- Statut : acceptée
- Date : 3 décembre 2026
- Décideur : Toussaint (décisions 1 et 2 de `claude/specification-invitations-impression.md`, maquettes I1 et I2 validées le 2/12 ; demande du 3/12 à 11 h 47 : « Les tickets aussi doivent pouvoir être imprimés entre 2 et 8 par planche A4 »). PR 1 de cette spécification.

## Contexte

La feuille « Imprimer des tickets » (#4, ADR 0029) proposait de 1 à 5 tickets par feuille A4, empilés en une colonne, avec la règle « QR jamais sous 2 cm ».

## Décisions

- **2 à 8 tickets par feuille** (défaut 3). Le choix 1 disparaît : un seul ticket se partage déjà en PDF à sa taille. Une valeur hors bornes est ramenée entre 2 et 8.
- **Disposition automatique** : pour n tickets, une ou deux colonnes, feuille en hauteur ou à l'horizontale ; on garde la disposition qui donne les tickets les plus larges (à égalité : moins de colonnes, puis feuille en hauteur). Marges de 12 mm, 8 mm entre les tickets, 186 mm de large au plus ; le ticket le plus haut décide de la largeur commune. Thèmes Tikéo : 2 et 3 → 1 colonne, 186 mm (QR 3,4 cm) ; 4 → 1 colonne, 140 mm (2,6 cm) ; 5 et 6 → 2 colonnes × 3 à l'horizontale, 123 mm (2,3 cm) ; 7 et 8 → 2 colonnes × 4 en hauteur, 89 mm (1,6 cm). Un design importé suit le même calcul avec ses proportions.
- **Traits de coupe** : en pointillés entre les lignes (sur toute la largeur) et entre les deux colonnes.
- **QR** : la règle « jamais sous 2 cm » est remplacée. Sous 2 cm, la taille passe en ambre avec un encadré (« QR de 1,6 cm. Il reste lisible au scanner… ») ; **sous 1,2 cm** (certains designs importés), la génération est refusée (« QR trop petit pour ce design : choisissez moins de tickets par feuille »).
- La feuille connaît les modèles des tickets choisis (chargés avant de l'ouvrir, puis réutilisés pour le PDF) : la disposition, l'aperçu et la taille du QR affichés sont ceux de la planche réelle.
- L'aperçu montre la disposition retenue (colonnes, orientation) ; une ligne la décrit (« 2 colonnes, feuille à l'horizontale »).

## Conséquences

- `ticket_pdf.dart` : `minTicketsPerSheet` = 2, `maxTicketsPerSheet` = 8, `clampTicketsPerSheet`, `sheetLayout`, `SheetLayout`, `TicketSheetShape`, `ticketSheetShape`, `builtinSheetShape`, `sheetQrCm`, `sheetQrWarningCm`, `sheetQrMinimumCm` ; pages à l'horizontale possibles. `showPrintSheet(…, shape:)` ; `shareTicketsPdf` et `buildTicketsPdfFor` acceptent des modèles déjà chargés (`art`).
- Aucune migration ; rien ne change pour les jetons, la validation ni la facturation (option `print_sheet` inchangée).
- Les invitations « bande » suivront cette planche ; les cartes A6 (4 par feuille) viendront avec les modèles d'invitation (PR 3 de la spécification).
- Tests : disposition et QR pour chaque n, design importé (proportions, refus sous 1,2 cm), mélange de modèles, PDF (pages en hauteur et à l'horizontale, bornes), feuille (choix 2 à 8, avertissement, refus), parcours depuis la sélection.
