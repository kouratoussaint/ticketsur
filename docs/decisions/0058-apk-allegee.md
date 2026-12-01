# ADR 0058 — APK allégée

- Statut : acceptée
- Date : 1er décembre 2026
- Décideur : Toussaint (1/12, 11 h 53 : « apk allégé validé » ; module de lecture des QR gardé dans l'APK)

## Contexte

L'APK 64 bits pesait 37,4 Mo (`pilote-209`) : code Dart 15,7 Mo, moteur Flutter 11,3 Mo, lecture des QR (ML Kit) 5,3 Mo, polices 1,2 Mo, logos 0,8 Mo. Les données mobiles coûtent cher au Burkina, et chaque version pilote est téléchargée en entier.

## Décisions

- **ML Kit reste embarqué.** Le prendre dans les services Google du téléphone économiserait 5 Mo, mais le scan et l'ajout d'un ticket par image ne marcheraient plus sur les téléphones sans services Google : écarté (aucune fonctionnalité retirée).
- **Code Dart compacté** : `flutter build apk --obfuscate --split-debug-info=build/symbols`. Les symboles sont gardés 90 jours en artefact du build (`…-symboles`) pour relire une trace de plantage (`flutter symbolize`). Le code ne dépend d'aucun nom de type à l'exécution (`runtimeType`, `toString()` d'une énumération) : rien ne change pour l'utilisateur.
- **Polices réduites** aux alphabets latins, à la ponctuation, aux symboles monétaires et mathématiques. Inter est figée à sa taille optique par défaut (14), que l'app utilisait déjà ; la graisse reste variable et les chiffres tabulaires restent disponibles. Un caractère absent (autre alphabet, émoji) s'affiche avec la police du téléphone. Inter : 877 → 410 Ko ; Nunito : 277 → 183 Ko. Les captures de référence sont inchangées.
- **Logos** : seuls les trois logos affichés par l'app sont embarqués ; `Tikeo_Icone.png` et `Tikeo_Symbole.png` restent dans le dépôt comme sources (−425 Ko).
- **Budget de taille** vérifié à chaque build : 36 Mio en 64 bits, 34 Mio en 32 bits. Au-delà, le build échoue.
