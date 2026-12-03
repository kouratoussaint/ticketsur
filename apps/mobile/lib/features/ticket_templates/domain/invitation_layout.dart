part of 'ticket_template.dart';

/// Police d'un texte d'invitation, la même à l'écran et dans le PDF
/// (Nunito et Inter, polices variables, deviennent Helvetica dans le PDF).
enum InvitationFont {
  /// Playfair Display.
  serif,
  serifBold,
  serifItalic,

  /// Yellowtail (manuscrit).
  script,

  /// Bebas Neue (capitales condensées).
  condensed,

  /// Nunito 900.
  rounded,

  /// Inter.
  sans,
  sansBold,
}

/// Texte posé ticket par ticket sur une invitation (invité, numéro,
/// référence) : cadre, police, taille et couleur, en unités de référence.
/// Le rendu à l'écran et le PDF l'écrivent au même endroit.
@immutable
final class InvitationText {
  const new({
    required this.rect,
    required this.font,
    required this.size,
    required this.color,
    this.align = TextAlign.left,
    this.letterSpacing = 0,
  });

  final Rect rect;
  final InvitationFont font;
  final double size;
  final Color color;
  final TextAlign align;
  final double letterSpacing;

  bool get centered => align == TextAlign.center;
}

/// Style d'un des 8 modèles d'invitation (section 4.2 de la spécification
/// « Impression A4, modèles d'invitation et informations affichées »).
@immutable
final class InvitationDesign {
  const new({
    required this.id,
    required this.background,
    required this.ink,
    required this.muted,
    required this.accent,
    required this.titleFont,
    required this.titleColor,
    required this.labelFont,
    required this.labelColor,
    required this.guestFont,
    required this.guestColor,
    this.dark = false,
    this.titleCaps = false,
    this.guestUnderline,
    this.guestPanel = false,
    this.darkStub = false,
  });

  final int id;

  /// Couleur dominante du fond (fond simple du PDF, vignettes).
  final Color background;

  /// Fond sombre : textes clairs.
  final bool dark;

  /// Texte principal et texte secondaire.
  final Color ink;
  final Color muted;
  final Color accent;

  final InvitationFont titleFont;
  final Color titleColor;
  final bool titleCaps;

  /// « À l'attention de ».
  final InvitationFont labelFont;
  final Color labelColor;

  /// Nom de l'invité.
  final InvitationFont guestFont;
  final Color guestColor;

  /// Trait sous le nom de l'invité (Faso Dan Fani).
  final Color? guestUnderline;

  /// Encart translucide derrière l'invité (Nuit étoilée).
  final bool guestPanel;

  /// Talon sombre en format bande (Gala, Moderne).
  final bool darkStub;
}

const _nuit = Color(0xFF022445);
const _menthe = Color(0xFF00C9A7);
const _etincelle = Color(0xFFFF6B3D);

/// Les 8 modèles, dans l'ordre de la grille.
const List<InvitationDesign> invitationDesigns = [
  InvitationDesign(
    id: 1, // Élégance
    background: Color(0xFFFBF7EE),
    ink: Color(0xFF2B2418),
    muted: Color(0xFF7A6A4F),
    accent: Color(0xFFB08A3E),
    titleFont: InvitationFont.serifBold,
    titleColor: Color(0xFF2B2418),
    labelFont: InvitationFont.serifItalic,
    labelColor: Color(0xFF7A6A4F),
    guestFont: InvitationFont.serif,
    guestColor: Color(0xFF2B2418),
  ),
  InvitationDesign(
    id: 2, // Nuit étoilée
    background: Color(0xFF022445),
    dark: true,
    ink: Color(0xFFFFFFFF),
    muted: Color(0xFFB9C8DB),
    accent: _menthe,
    titleFont: InvitationFont.rounded,
    titleColor: Color(0xFFFFFFFF),
    labelFont: InvitationFont.sans,
    labelColor: Color(0xFFB9C8DB),
    guestFont: InvitationFont.rounded,
    guestColor: Color(0xFFFFFFFF),
    guestPanel: true,
  ),
  InvitationDesign(
    id: 3, // Gala noir et or
    background: Color(0xFF0F0F10),
    dark: true,
    ink: Color(0xFFF5EBD0),
    muted: Color(0xFFBFA46A),
    accent: Color(0xFFD9B860),
    titleFont: InvitationFont.serifBold,
    titleColor: Color(0xFFD9B860),
    titleCaps: true,
    labelFont: InvitationFont.serifItalic,
    labelColor: Color(0xFFBFA46A),
    guestFont: InvitationFont.serif,
    guestColor: Color(0xFFF5EBD0),
    darkStub: true,
  ),
  InvitationDesign(
    id: 4, // Faso Dan Fani
    background: Color(0xFFF6F1E7),
    ink: Color(0xFF1A1A1A),
    muted: Color(0xFF5C5446),
    accent: Color(0xFFC0392B),
    titleFont: InvitationFont.condensed,
    titleColor: Color(0xFF1A1A1A),
    labelFont: InvitationFont.condensed,
    labelColor: Color(0xFFC0392B),
    guestFont: InvitationFont.condensed,
    guestColor: Color(0xFF1A1A1A),
    guestUnderline: Color(0xFFE8B51F),
  ),
  InvitationDesign(
    id: 5, // Floral
    background: Color(0xFFFFF8F5),
    ink: Color(0xFF3A2A2E),
    muted: Color(0xFF8C6A70),
    accent: Color(0xFFB5475B),
    titleFont: InvitationFont.serifBold,
    titleColor: Color(0xFF3A2A2E),
    labelFont: InvitationFont.serifItalic,
    labelColor: Color(0xFF8C6A70),
    guestFont: InvitationFont.script,
    guestColor: Color(0xFFB5475B),
  ),
  InvitationDesign(
    id: 6, // Moderne
    background: Color(0xFFFFFFFF),
    ink: _nuit,
    muted: Color(0xFF52627A),
    accent: _menthe,
    titleFont: InvitationFont.rounded,
    titleColor: _nuit,
    labelFont: InvitationFont.sansBold,
    labelColor: Color(0xFF006B5B),
    guestFont: InvitationFont.rounded,
    guestColor: _nuit,
    darkStub: true,
  ),
  InvitationDesign(
    id: 7, // Officiel
    background: Color(0xFFFBFCFF),
    ink: Color(0xFF1B2E5A),
    muted: Color(0xFF4B5563),
    accent: Color(0xFF1F4FB8),
    titleFont: InvitationFont.serifBold,
    titleColor: Color(0xFF1F4FB8),
    labelFont: InvitationFont.serifItalic,
    labelColor: Color(0xFF4B5563),
    guestFont: InvitationFont.serifBold,
    guestColor: Color(0xFF1B2E5A),
  ),
  InvitationDesign(
    id: 8, // Photo
    background: _nuit,
    dark: true,
    ink: Color(0xFFFFFFFF),
    muted: Color(0xFFD6DEE8),
    accent: _etincelle,
    titleFont: InvitationFont.rounded,
    titleColor: Color(0xFFFFFFFF),
    labelFont: InvitationFont.sans,
    labelColor: Color(0xFFD6DEE8),
    guestFont: InvitationFont.rounded,
    guestColor: Color(0xFFFFFFFF),
  ),
];

/// Modèle d'invitation [id] (le premier si le numéro est inconnu).
InvitationDesign invitationDesignById(int id) =>
    invitationDesigns[(id - 1).clamp(0, invitationDesigns.length - 1)];

/// Taille relative d'un nom écrit dans [font] (le manuscrit et le condensé
/// paraissent plus petits à taille égale).
double invitationFontScale(InvitationFont font) => switch (font) {
  InvitationFont.script => 1.3,
  InvitationFont.condensed => 1.2,
  InvitationFont.rounded => 0.92,
  _ => 1,
};

/// Mise en page d'une invitation, en unités de référence (largeur 1080) :
/// emplacement du QR et des textes propres à chaque invitation (invité,
/// numéro, référence), partagée par le rendu Flutter et le PDF.
///
/// Les cartes gardent une zone de sécurité de 5 mm (37 unités en paysage,
/// 52 en portrait) et un QR d'au moins 2,5 cm à taille réelle.
@immutable
final class InvitationLayout {
  const new raw({
    required this.format,
    required this.qr,
    required this.qrCard,
    required this.number,
    required this.reference,
    required this.guestLabel,
    required this.guestName,
    required this.contentLeft,
    required this.contentRight,
    required this.headlineTop,
    required this.headlineBottom,
    required this.headlineBottomWithoutGuest,
    required this.infoTop,
    this.guestPanel,
    this.guestUnderline,
  });

  factory of(InvitationTemplate template) {
    final design = template.style;
    final darkStub = design.darkStub;
    final officialBand = design.id == 7;
    switch (template.format) {
      case TicketFormat.band:
        const qr = Rect.fromLTWH(TicketGeometry.stubLeft + 34, 76, 200, 200);
        return InvitationLayout.raw(
          format: TicketFormat.band,
          qr: qr,
          qrCard: qr.inflate(4),
          number: InvitationText(
            rect: const Rect.fromLTWH(
              TicketGeometry.stubLeft,
              TicketGeometry.numberTop,
              TicketGeometry.stubWidth,
              22,
            ),
            font: InvitationFont.sansBold,
            size: 16,
            color: darkStub ? const Color(0xFFFFFFFF) : const Color(0xFF111827),
            align: TextAlign.center,
          ),
          reference: InvitationText(
            rect: const Rect.fromLTWH(
              TicketGeometry.stubLeft,
              TicketGeometry.referenceTop,
              TicketGeometry.stubWidth,
              18,
            ),
            font: InvitationFont.sans,
            size: 12,
            color: darkStub ? const Color(0xFFCBD5E1) : const Color(0xFF6B7280),
            align: TextAlign.center,
            letterSpacing: 1,
          ),
          guestLabel: InvitationText(
            rect: const Rect.fromLTWH(52, 272, 724, 22),
            font: design.labelFont,
            size: 16,
            color: design.labelColor,
          ),
          guestName: InvitationText(
            rect: const Rect.fromLTWH(52, 294, 724, 44),
            font: design.guestFont,
            size: 30 * invitationFontScale(design.guestFont),
            color: design.guestColor,
          ),
          guestPanel: design.guestPanel
              ? const Rect.fromLTWH(38, 266, 750, 78)
              : null,
          guestUnderline: design.guestUnderline == null
              ? null
              : const Rect.fromLTWH(52, 339, 120, 5),
          contentLeft: 52,
          contentRight: 776,
          headlineTop: officialBand ? 88 : 76,
          headlineBottom: 266,
          headlineBottomWithoutGuest: 340,
          infoTop: 362,
        );
      case TicketFormat.cardLandscape:
        const card = Rect.fromLTWH(780, 372, 228, 318);
        return InvitationLayout.raw(
          format: TicketFormat.cardLandscape,
          qr: const Rect.fromLTWH(790, 382, 208, 208),
          qrCard: card,
          number: const InvitationText(
            rect: Rect.fromLTWH(780, 596, 228, 28),
            font: InvitationFont.sansBold,
            size: 22,
            color: Color(0xFF111827),
            align: TextAlign.center,
          ),
          reference: const InvitationText(
            rect: Rect.fromLTWH(780, 626, 228, 22),
            font: InvitationFont.sans,
            size: 15,
            color: Color(0xFF4B5563),
            align: TextAlign.center,
            letterSpacing: 1,
          ),
          guestLabel: InvitationText(
            rect: const Rect.fromLTWH(96, 432, 648, 30),
            font: design.labelFont,
            size: 21,
            color: design.labelColor,
          ),
          guestName: InvitationText(
            rect: const Rect.fromLTWH(96, 464, 648, 60),
            font: design.guestFont,
            size: 42 * invitationFontScale(design.guestFont),
            color: design.guestColor,
          ),
          guestPanel: design.guestPanel
              ? const Rect.fromLTWH(78, 420, 684, 114)
              : null,
          guestUnderline: design.guestUnderline == null
              ? null
              : const Rect.fromLTWH(96, 526, 150, 7),
          contentLeft: 96,
          contentRight: 744,
          headlineTop: officialBand ? 168 : 128,
          headlineBottom: 414,
          headlineBottomWithoutGuest: 530,
          infoTop: 548,
        );
      case TicketFormat.cardPortrait:
        final ink = design.id == 6 ? const Color(0xFFFFFFFF) : design.ink;
        final muted = design.id == 6 ? const Color(0xFFCBD5E1) : design.muted;
        return InvitationLayout.raw(
          format: TicketFormat.cardPortrait,
          qr: const Rect.fromLTWH(110, 1122, 296, 296),
          qrCard: const Rect.fromLTWH(100, 1112, 316, 316),
          number: InvitationText(
            rect: const Rect.fromLTWH(452, 1146, 528, 54),
            font: InvitationFont.sansBold,
            size: 42,
            color: ink,
          ),
          reference: InvitationText(
            rect: const Rect.fromLTWH(452, 1206, 528, 38),
            font: InvitationFont.sans,
            size: 28,
            color: muted,
            letterSpacing: 1.5,
          ),
          guestLabel: InvitationText(
            rect: const Rect.fromLTWH(120, 750, 840, 40),
            font: design.labelFont,
            size: 30,
            color: design.labelColor,
            align: TextAlign.center,
          ),
          guestName: InvitationText(
            rect: const Rect.fromLTWH(120, 794, 840, 86),
            font: design.guestFont,
            size: 60 * invitationFontScale(design.guestFont),
            color: design.guestColor,
            align: TextAlign.center,
          ),
          guestPanel: design.guestPanel
              ? const Rect.fromLTWH(100, 734, 880, 160)
              : null,
          guestUnderline: design.guestUnderline == null
              ? null
              : const Rect.fromLTWH(450, 884, 180, 8),
          contentLeft: 120,
          contentRight: 960,
          headlineTop: officialBand ? 330 : 262,
          headlineBottom: 726,
          headlineBottomWithoutGuest: 884,
          infoTop: 908,
        );
    }
  }

  final TicketFormat format;

  Size get size => format.size;

  /// Carré du QR, marge blanche de 4 modules comprise.
  final Rect qr;

  /// Carte blanche sous le QR (en bande : cadre du talon).
  final Rect qrCard;

  final InvitationText number;
  final InvitationText reference;

  /// « À l'attention de » et nom de l'invité.
  final InvitationText guestLabel;
  final InvitationText guestName;

  /// Encart translucide derrière l'invité (Nuit étoilée).
  final Rect? guestPanel;

  /// Trait sous le nom de l'invité (Faso Dan Fani).
  final Rect? guestUnderline;

  /// Colonne des textes (hors QR).
  final double contentLeft;
  final double contentRight;

  /// Zone de la mention, de la formule, du titre et de l'accroche : elle
  /// s'étend jusqu'à [headlineBottomWithoutGuest] quand le nom de l'invité
  /// est masqué (pas de trou).
  final double headlineTop;
  final double headlineBottom;
  final double headlineBottomWithoutGuest;

  /// Haut des informations pratiques (date, lieu, catégorie, entrées).
  final double infoTop;

  double get contentWidth => contentRight - contentLeft;
}
