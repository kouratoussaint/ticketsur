import 'dart:math' as math;
import 'dart:typed_data';

import 'package:material_ui/material_ui.dart';
import 'package:ticketsur/features/events/domain/event.dart';
import 'package:ticketsur/features/ticket_templates/domain/ticket_fields.dart';
import 'package:ticketsur/features/ticket_templates/domain/ticket_theme.dart';

export 'package:ticketsur/features/ticket_templates/domain/ticket_fields.dart';

part 'invitation_layout.dart';

/// Modèle visuel d'une catégorie de tickets (ADR 0022). Ce n'est qu'un fond :
/// le QR, son format et la validation à la porte ne changent pas.
sealed class TicketTemplate {
  const new();

  /// Format du ticket : bande, sauf pour un modèle d'invitation en carte.
  TicketFormat get format => TicketFormat.band;

  /// Taille à l'impression d'une carte : A6, sauf pour un design
  /// d'invitation importé (ADR 0075).
  CardSize get cardSize => CardSize.a6;
}

/// Taille à l'impression d'une carte (ADR 0075) : cadre, en millimètres, où
/// l'image est posée sans être déformée, et nombre de cartes par feuille A4.
enum CardSize {
  a6('a6', 148, 105, 4),
  a5('a5', 210, 148, 2),
  a4('a4', 297, 210, 1);

  new(this.wireName, this.longMm, this.shortMm, this.perSheet);

  final String wireName;
  final double longMm;
  final double shortMm;
  final int perSheet;

  static CardSize fromWire(Object? name) =>
      values.where((s) => s.wireName == name).firstOrNull ?? a6;
}

/// Cadre d'une carte de [size] dans l'orientation de [format], en mm.
({double width, double height}) cardBoxMm(TicketFormat format, CardSize size) =>
    format == TicketFormat.cardPortrait
    ? (width: size.shortMm, height: size.longMm)
    : (width: size.longMm, height: size.shortMm);

/// Format d'un ticket ou d'une invitation (ADR 0073) : bande (1080 × 450,
/// comme un ticket) ou carte A6 (148 × 105 mm) à l'horizontale ou en
/// hauteur, en unités de référence (largeur 1080).
enum TicketFormat {
  band('band', 1080, 450),
  cardLandscape('a6_landscape', 1080, 1080 * 105 / 148),
  cardPortrait('a6_portrait', 1080, 1080 * 148 / 105);

  new(this.wireName, this.width, this.height);

  /// Valeur côté serveur (`ticket_category_templates.format`).
  final String wireName;
  final double width;
  final double height;

  Size get size => Size(width, height);

  /// Carte A6 imprimée à taille réelle, 4 par feuille A4.
  bool get card => this != band;

  /// Largeur imprimée d'une carte, en millimètres (`null` pour la bande).
  double? get cardWidthMm => switch (this) {
    band => null,
    cardLandscape => 148,
    cardPortrait => 105,
  };

  static TicketFormat fromWire(Object? name) =>
      values.where((f) => f.wireName == name).firstOrNull ?? band;
}

/// Un des 8 modèles d'invitation (ADR 0073), dans un des trois formats.
@immutable
final class InvitationTemplate extends TicketTemplate {
  const new(this.design, {this.format = TicketFormat.cardLandscape});

  /// Numéro du modèle, de 1 à [count].
  final int design;

  @override
  final TicketFormat format;

  static const int count = 8;

  /// Style du modèle.
  InvitationDesign get style => invitationDesignById(design);

  InvitationTemplate copyWith({int? design, TicketFormat? format}) =>
      InvitationTemplate(design ?? this.design, format: format ?? this.format);

  @override
  bool operator ==(Object other) =>
      other is InvitationTemplate &&
      other.design == design &&
      other.format == format;

  @override
  int get hashCode => Object.hash(design, format);
}

/// Un des 12 thèmes intégrés.
@immutable
final class BuiltinTemplate extends TicketTemplate {
  const new(
    this.themeId, {
    this.singleFontTitle = false,
    this.coverX = 1,
    this.coverY = 0.5,
    this.coverZoom = 1,
  });

  final int themeId;

  /// Titre écrit d'une seule police (pas de manuscrit ni de condensé).
  final bool singleFontTitle;

  /// Cadrage de la photo : point gardé visible (0 à 1) et zoom (1 à 3).
  /// Par défaut, photo cadrée sur sa droite.
  final double coverX;
  final double coverY;
  final double coverZoom;

  static const double maxZoom = 3;

  TicketTheme get theme => themeById(themeId);

  /// Cadrage différent de celui par défaut.
  bool get cropped => coverX != 1 || coverY != 0.5 || coverZoom != 1;

  BuiltinTemplate copyWith({
    int? themeId,
    bool? singleFontTitle,
    double? coverX,
    double? coverY,
    double? coverZoom,
  }) => BuiltinTemplate(
    themeId ?? this.themeId,
    singleFontTitle: singleFontTitle ?? this.singleFontTitle,
    coverX: coverX ?? this.coverX,
    coverY: coverY ?? this.coverY,
    coverZoom: coverZoom ?? this.coverZoom,
  );

  @override
  bool operator ==(Object other) =>
      other is BuiltinTemplate &&
      other.themeId == themeId &&
      other.singleFontTitle == singleFontTitle &&
      other.coverX == coverX &&
      other.coverY == coverY &&
      other.coverZoom == coverZoom;

  @override
  int get hashCode =>
      Object.hash(themeId, singleFontTitle, coverX, coverY, coverZoom);
}

/// Design importé par le promoteur, QR et référence posés dessus.
///
/// Pour une catégorie d'invitations (ADR 0074), le design peut être une
/// carte A6 ([format]) et porte un [style] : le nom de l'invité et le numéro
/// sont écrits sur l'image, sans bloc blanc. Sans [style], c'est un design de
/// ticket (bande, blocs blancs), comme avant.
final class CustomTemplate extends TicketTemplate {
  const new({
    required this.width,
    required this.height,
    required this.placement,
    this.imagePath,
    this.imageUrl,
    this.localBytes,
    this.format = TicketFormat.band,
    this.style,
    this.cardSize = CardSize.a6,
  });

  /// Bande, ou carte : à l'horizontale (`cardLandscape`) ou en hauteur
  /// (`cardPortrait`), dans le cadre de [cardSize].
  @override
  final TicketFormat format;

  @override
  final CardSize cardSize;

  /// Couleurs et police d'un design d'invitation ; `null` pour un ticket.
  final CustomInvitationStyle? style;

  /// Design d'invitation (texte écrit sur l'image).
  bool get invitation => style != null;

  /// Chemin dans le bucket `event-covers` (`null` avant l'envoi).
  final String? imagePath;

  /// Adresse publique de l'image enregistrée.
  final String? imageUrl;

  /// Image choisie sur le téléphone, pas encore envoyée.
  final Uint8List? localBytes;

  /// Taille de l'image en pixels.
  final int width;
  final int height;

  final QrPlacement placement;

  double get aspectRatio => width / height;

  CustomTemplate withPlacement(QrPlacement next) => CustomTemplate(
    width: width,
    height: height,
    placement: next,
    imagePath: imagePath,
    imageUrl: imageUrl,
    localBytes: localBytes,
    format: format,
    style: style,
    cardSize: cardSize,
  );

  CustomTemplate withStyle(CustomInvitationStyle? next) => CustomTemplate(
    width: width,
    height: height,
    placement: placement,
    imagePath: imagePath,
    imageUrl: imageUrl,
    localBytes: localBytes,
    format: format,
    style: next,
    cardSize: cardSize,
  );

  /// Copie imprimée en [format] (et [cardSize] pour une carte).
  CustomTemplate withPrint(TicketFormat format, CardSize cardSize) =>
      CustomTemplate(
        width: width,
        height: height,
        placement: placement,
        imagePath: imagePath,
        imageUrl: imageUrl,
        localBytes: localBytes,
        format: format,
        style: style,
        cardSize: format.card ? cardSize : CardSize.a6,
      );

  CustomTemplate uploaded(String path, String url) => CustomTemplate(
    width: width,
    height: height,
    placement: placement,
    imagePath: path,
    imageUrl: url,
    format: format,
    style: style,
    cardSize: cardSize,
  );

  /// Taille minimale du QR (proportion de la hauteur) : 35 % pour une bande,
  /// 2,5 cm à l'impression pour une carte.
  double get minQrSize =>
      QrPlacement.minSizeFor(format, aspectRatio, size: cardSize);
}

/// Couleur d'un texte écrit sur un design d'invitation importé (ADR 0074).
/// « Auto » est gardé avec la couleur retenue d'après l'image sous le texte.
enum CustomInk {
  autoNuit('auto_nuit'),
  autoWhite('auto_white'),
  nuit('nuit'),
  white('white'),
  gold('gold');

  new(this.wireName);

  final String wireName;

  bool get auto => this == autoNuit || this == autoWhite;

  Color get color => switch (this) {
    autoNuit || nuit => const Color(0xFF022445),
    autoWhite || white => const Color(0xFFFFFFFF),
    gold => const Color(0xFFC9A227),
  };

  /// Couleur « Auto » sur un fond de [luminance] (0 noir, 1 blanc).
  static CustomInk autoOn(double luminance) =>
      luminance >= 0.5 ? autoNuit : autoWhite;

  static CustomInk? fromWire(Object? name) =>
      values.where((i) => i.wireName == name).firstOrNull;
}

/// Police du nom de l'invité sur un design importé.
enum CustomFont {
  /// Inter.
  simple('simple', InvitationFont.sansBold),

  /// Playfair Display.
  elegant('elegant', InvitationFont.serif),

  /// Yellowtail.
  script('script', InvitationFont.script);

  new(this.wireName, this.font);

  final String wireName;
  final InvitationFont font;

  static CustomFont? fromWire(Object? name) =>
      values.where((f) => f.wireName == name).firstOrNull;
}

/// Couleurs et police d'un design d'invitation importé.
@immutable
final class CustomInvitationStyle {
  const new({
    this.holderInk = CustomInk.autoNuit,
    this.holderFont = CustomFont.elegant,
    this.numberInk = CustomInk.autoNuit,
  });

  final CustomInk holderInk;
  final CustomFont holderFont;
  final CustomInk numberInk;

  CustomInvitationStyle copyWith({
    CustomInk? holderInk,
    CustomFont? holderFont,
    CustomInk? numberInk,
  }) => CustomInvitationStyle(
    holderInk: holderInk ?? this.holderInk,
    holderFont: holderFont ?? this.holderFont,
    numberInk: numberInk ?? this.numberInk,
  );

  @override
  bool operator ==(Object other) =>
      other is CustomInvitationStyle &&
      other.holderInk == holderInk &&
      other.holderFont == holderFont &&
      other.numberInk == numberInk;

  @override
  int get hashCode => Object.hash(holderInk, holderFont, numberInk);
}

/// Grand côté minimal d'un design d'invitation importé, en pixels.
const int minCardImageSide = 400;

/// Résolution conseillée à l'impression (points par pouce).
const double recommendedPrintDpi = 150;

/// Design d'invitation importé de [width] × [height] pixels (ADR 0075) :
/// proportions libres de 1:4 à 4:1 et 400 px au moins sur le grand côté.
bool importableImage(int width, int height) {
  if (width <= 0 || height <= 0) return false;
  final aspect = width / height;
  return aspect >= 0.25 &&
      aspect <= 4 &&
      math.max(width, height) >= minCardImageSide;
}

/// Format proposé pour un design d'invitation importé : bande pour une
/// image très allongée (2:1 à 4:1, comme un ticket), sinon carte à
/// l'horizontale ou en hauteur selon l'image. `null` : image refusée
/// ([importableImage]).
TicketFormat? detectImportFormat(int width, int height) {
  if (!importableImage(width, height)) return null;
  final aspect = width / height;
  if (aspect >= 2) return TicketFormat.band;
  return aspect >= 1 ? TicketFormat.cardLandscape : TicketFormat.cardPortrait;
}

/// Tailles à l'impression possibles pour une image de [width] × [height] :
/// carte A6, A5 ou A4 dans son orientation, et bande si l'image a les
/// proportions d'un ticket (1,5:1 à 4:1).
List<(TicketFormat, CardSize)> importPrintOptions(int width, int height) {
  if (!importableImage(width, height)) return const [];
  final aspect = width / height;
  final card = aspect >= 1
      ? TicketFormat.cardLandscape
      : TicketFormat.cardPortrait;
  return [
    for (final size in CardSize.values) (card, size),
    if (aspect >= 1.5) (TicketFormat.band, CardSize.a6),
  ];
}

/// Taille imprimée d'une carte de proportions [aspect], en millimètres :
/// posée sans être déformée dans le cadre de [size] (A6 par défaut), dans
/// l'orientation de [format].
({double width, double height}) cardPrintSizeMm(
  TicketFormat format,
  double aspect, {
  CardSize size = CardSize.a6,
}) {
  final box = cardBoxMm(format, size);
  final height = math.min(box.height, box.width / aspect);
  return (width: height * aspect, height: height);
}

/// Taille imprimée d'une carte ([TicketTemplate.format] carte), en mm.
({double width, double height}) templatePrintSizeMm(TicketTemplate template) =>
    cardPrintSizeMm(
      template.format,
      TicketGeometry.of(template).size.aspectRatio,
      size: template.cardSize,
    );

/// Position du QR et de la référence sur un design importé, en proportions :
/// [qrX] et [refX] de la largeur, [qrY], [refY] et [qrSize] de la hauteur.
@immutable
final class QrPlacement {
  const new({
    required this.qrX,
    required this.qrY,
    required this.qrSize,
    required this.refX,
    required this.refY,
    this.holderX,
    this.holderY,
  });

  /// Le QR occupe au moins 35 % de la hauteur du ticket (lisibilité).
  static const double minSize = 0.35;

  /// Minimum du QR selon le format : 35 % de la hauteur d'une bande ; sur
  /// une carte A6, 2,5 cm une fois imprimée à taille réelle (ADR 0074).
  static double minSizeFor(
    TicketFormat format,
    double aspect, {
    CardSize size = CardSize.a6,
  }) {
    // Bande : 35 % du petit côté (la hauteur d'une bande horizontale, la
    // largeur d'un design de ticket en hauteur, ADR 0076).
    if (!format.card) return minSize * math.min(1, aspect);
    return 25 / cardPrintSizeMm(format, aspect, size: size).height;
  }

  final double qrX;
  final double qrY;
  final double qrSize;

  /// Centre horizontal et haut du bloc de la référence.
  final double refX;
  final double refY;

  /// Centre horizontal et haut du nom du titulaire, s'il est placé à part
  /// (sinon il est écrit sous la référence).
  final double? holderX;
  final double? holderY;

  bool get holderPlaced => holderX != null && holderY != null;

  /// Copie avec le titulaire placé en ([x], [y]), ou de nouveau sous la
  /// référence ([x] et [y] nuls).
  QrPlacement withHolder(double? x, double? y) => QrPlacement(
    qrX: qrX,
    qrY: qrY,
    qrSize: qrSize,
    refX: refX,
    refY: refY,
    holderX: x,
    holderY: y,
  );

  /// Taille maximale du QR pour un ticket de proportions [aspect].
  static double maxSize(double aspect) => math.min(1, aspect);

  /// Placement ramené dans le ticket (taille comprise entre le minimum
  /// [min], 35 % du petit côté par défaut, et le maximum, QR entièrement
  /// visible).
  QrPlacement clamped(double aspect, {double? min}) {
    final size = qrSize.clamp(
      min ?? minSizeFor(TicketFormat.band, aspect),
      maxSize(aspect),
    );
    final widthShare = size / aspect;
    return QrPlacement(
      qrX: qrX.clamp(0, 1 - widthShare),
      qrY: qrY.clamp(0, 1 - size),
      qrSize: size,
      refX: refX.clamp(0, 1),
      refY: refY.clamp(0, 0.9),
      holderX: holderX?.clamp(0, 1),
      holderY: holderY?.clamp(0, 0.92),
    );
  }

  @override
  bool operator ==(Object other) =>
      other is QrPlacement &&
      other.qrX == qrX &&
      other.qrY == qrY &&
      other.qrSize == qrSize &&
      other.refX == refX &&
      other.refY == refY &&
      other.holderX == holderX &&
      other.holderY == holderY;

  @override
  int get hashCode =>
      Object.hash(qrX, qrY, qrSize, refX, refY, holderX, holderY);
}

/// Plus grand carré clair d'une image réduite (pixels RGBA), en pixels :
/// coin haut gauche et côté. `null` si l'image n'a aucun pixel clair.
({int x, int y, int side})? largestLightSquare(
  Uint8List rgba,
  int width,
  int height, {
  int threshold = 235,
}) {
  var best = 0;
  var bestX = 0;
  var bestY = 0;
  var previous = List<int>.filled(width, 0);
  var current = List<int>.filled(width, 0);
  for (var y = 0; y < height; y++) {
    for (var x = 0; x < width; x++) {
      final i = (y * width + x) * 4;
      final light =
          rgba[i] >= threshold &&
          rgba[i + 1] >= threshold &&
          rgba[i + 2] >= threshold;
      if (!light) {
        current[x] = 0;
        continue;
      }
      final int value;
      if (x == 0 || y == 0) {
        value = 1;
      } else {
        value =
            1 +
            math.min(previous[x], math.min(current[x - 1], previous[x - 1]));
      }
      current[x] = value;
      if (value > best) {
        best = value;
        bestX = x - value + 1;
        bestY = y - value + 1;
      }
    }
    final swap = previous;
    previous = current;
    current = swap;
  }
  return best == 0 ? null : (x: bestX, y: bestY, side: best);
}

/// Placement proposé sur un design de [width] × [height] pixels : dans le
/// plus grand carré clair [square] (mesuré sur une image réduite de
/// [sampleWidth] × [sampleHeight]) s'il fait au moins 35 % de la hauteur,
/// sinon sur le carré blanc de Tikéo, centré dans le dernier quart droit.
QrPlacement defaultPlacement({
  required int width,
  required int height,
  ({int x, int y, int side})? square,
  int? sampleWidth,
  int? sampleHeight,
}) {
  final aspect = width / height;
  final min = QrPlacement.minSizeFor(TicketFormat.band, aspect);
  double qrX;
  double qrY;
  double size;
  final share = (square != null && sampleHeight != null)
      ? square.side / sampleHeight
      : 0.0;
  if (square != null &&
      sampleWidth != null &&
      sampleHeight != null &&
      share >= min) {
    // Petite marge à l'intérieur du carré clair.
    size = math.max(min, share * 0.94);
    final centerX = (square.x + square.side / 2) / sampleWidth;
    final centerY = (square.y + square.side / 2) / sampleHeight;
    qrX = centerX - size / aspect / 2;
    qrY = centerY - size / 2;
  } else {
    // 60 % de la hauteur d'une bande, 60 % de la largeur d'un design en
    // hauteur.
    size = 0.6 * QrPlacement.maxSize(aspect);
    qrX = 0.875 - size / aspect / 2;
    qrY = (1 - size) / 2;
  }
  final placed = QrPlacement(
    qrX: qrX,
    qrY: qrY,
    qrSize: size,
    refX: 0,
    refY: 0,
  ).clamped(aspect);
  final below = placed.qrY + placed.qrSize + 0.02;
  return QrPlacement(
    qrX: placed.qrX,
    qrY: placed.qrY,
    qrSize: placed.qrSize,
    refX: placed.qrX + placed.qrSize / aspect / 2,
    refY: below <= 0.8 ? below : math.max(0, placed.qrY - 0.22),
  ).clamped(aspect);
}

/// Mise en page d'un ticket, en unités de référence (largeur 1080) :
/// partagée par le rendu Flutter et le PDF pour placer les éléments propres
/// à chaque ticket (QR, numéro, référence, titulaire).
@immutable
final class TicketGeometry {
  const new raw({required this.size, required this.qr, required this.custom});

  factory of(TicketTemplate template) => switch (template) {
    BuiltinTemplate() => const TicketGeometry.raw(
      size: Size(width, builtinHeight),
      qr: Rect.fromLTWH(stubLeft + 34, 76, 200, 200),
      custom: false,
    ),
    final InvitationTemplate invitation => () {
      final layout = InvitationLayout.of(invitation);
      return TicketGeometry.raw(
        size: layout.size,
        qr: layout.qr,
        custom: false,
      );
    }(),
    CustomTemplate(:final placement, :final aspectRatio) => () {
      final height = width / aspectRatio;
      final side = placement.qrSize * height;
      return TicketGeometry.raw(
        size: Size(width, height),
        qr: Rect.fromLTWH(
          placement.qrX * width,
          placement.qrY * height,
          side,
          side,
        ),
        custom: true,
      );
    }(),
  };

  /// Largeur de référence de tous les tickets.
  static const double width = 1080;

  /// Hauteur des thèmes intégrés (format 2,4:1).
  static const double builtinHeight = 450;

  /// Début du talon des thèmes intégrés (largeur 268).
  static const double stubLeft = 812;
  static const double stubWidth = 268;

  /// Trait vertical d'accent, juste avant le talon.
  static const double accentBarWidth = 7;

  /// Ligne du titulaire (thèmes intégrés) : à gauche, au-dessus du filet.
  static const Rect holder = Rect.fromLTWH(40, 312, 740, 26);

  /// Numéro et référence (thèmes intégrés), centrés dans le talon.
  static const double numberTop = 288;
  static const double referenceTop = 312;

  /// Bloc de la référence sur un design importé : largeur et tailles.
  static const double customBlockWidth = 320;

  /// Taille du ticket.
  final Size size;

  /// Carré du QR, marge blanche de 4 modules comprise.
  final Rect qr;
  final bool custom;

  /// Marge blanche de 4 modules d'un QR de 33 modules (format `TS1.`).
  static double quietZone(double side) => side * 4 / 41;
}

/// Numéro d'ordre affiché : « 000123 ».
String formatTicketNumber(int number) => number.toString().padLeft(6, '0');

/// Catégorie et numéro d'ordre d'un ticket (`ticket_art_info`).
typedef TicketArtInfo = ({String categoryId, int number});

/// Tout ce qu'il faut pour dessiner les tickets d'un événement.
@immutable
final class TicketArt {
  const new({
    required this.event,
    required this.organizationName,
    this.organizationLogoUrl,
    this.templates = const {},
    this.info = const {},
    this.display = const TicketDisplaySettings(),
  });

  final TicketEvent event;
  final String organizationName;
  final String? organizationLogoUrl;

  /// Modèles enregistrés, par catégorie.
  final Map<String, TicketTemplate> templates;

  /// Catégorie et numéro, par ticket.
  final Map<String, TicketArtInfo> info;

  /// Informations affichées (ADR 0072) : événement et catégories.
  final TicketDisplaySettings display;

  /// Ce qu'affiche le ticket d'une catégorie.
  TicketDisplay displayFor(String? categoryId, {bool invitation = false}) =>
      display.displayFor(categoryId, invitation: invitation);

  /// Ce qu'affiche le ticket [ticketId].
  TicketDisplay displayOfTicket(String ticketId, {bool invitation = false}) =>
      displayFor(info[ticketId]?.categoryId, invitation: invitation);

  /// Modèle d'une catégorie : enregistré, sinon proposé selon le type.
  TicketTemplate templateFor(String? categoryId) =>
      templates[categoryId] ?? BuiltinTemplate(defaultThemeFor(event.kind));

  /// Modèle du ticket [ticketId].
  TicketTemplate templateOfTicket(String ticketId) =>
      templateFor(info[ticketId]?.categoryId);
}

/// Modèle lu en JSON (`event_ticket_templates`, `my_tickets`) ; `null` si
/// absent ou illisible. [imageUrlOf] : adresse publique d'une image du
/// bucket `event-covers`.
TicketTemplate? templateFromJson(
  Object? json, {
  required String Function(String path) imageUrlOf,
}) {
  if (json is! Map) return null;
  double? share(String key) => (json[key] as num?)?.toDouble();
  try {
    if (json['kind'] == 'custom') {
      final path = json['image_path']! as String;
      final holderInk = CustomInk.fromWire(json['holder_color']);
      final holderFont = CustomFont.fromWire(json['holder_font']);
      final numberInk = CustomInk.fromWire(json['number_color']);
      return CustomTemplate(
        format: TicketFormat.fromWire(json['format']),
        cardSize: CardSize.fromWire(json['card_size']),
        style: holderInk == null || holderFont == null || numberInk == null
            ? null
            : CustomInvitationStyle(
                holderInk: holderInk,
                holderFont: holderFont,
                numberInk: numberInk,
              ),
        imagePath: path,
        imageUrl: imageUrlOf(path),
        width: (json['image_width']! as num).toInt(),
        height: (json['image_height']! as num).toInt(),
        placement: QrPlacement(
          qrX: share('qr_x')!,
          qrY: share('qr_y')!,
          qrSize: share('qr_size')!,
          refX: share('ref_x')!,
          refY: share('ref_y')!,
          holderX: share('holder_x'),
          holderY: share('holder_y'),
        ),
      );
    }
    if (json['kind'] == 'invitation') {
      final design = (json['invitation_design']! as num).toInt();
      if (design < 1 || design > InvitationTemplate.count) return null;
      return InvitationTemplate(
        design,
        format: TicketFormat.fromWire(json['format']),
      );
    }
    if (json['kind'] == 'builtin') {
      return BuiltinTemplate(
        (json['builtin_theme']! as num).toInt(),
        singleFontTitle: json['single_font_title'] == true,
        coverX: share('cover_x') ?? 1,
        coverY: share('cover_y') ?? 0.5,
        coverZoom: share('cover_zoom') ?? 1,
      );
    }
  } on Object {
    return null;
  }
  return null;
}

/// Modèle en JSON (`set_ticket_template`, cache de « Mes tickets »).
Map<String, Object?> templateToJson(TicketTemplate template) =>
    switch (template) {
      BuiltinTemplate(
        :final themeId,
        :final singleFontTitle,
        :final cropped,
        :final coverX,
        :final coverY,
        :final coverZoom,
      ) =>
        {
          'kind': 'builtin',
          'builtin_theme': themeId,
          'single_font_title': singleFontTitle,
          if (cropped) ...{
            'cover_x': coverX,
            'cover_y': coverY,
            'cover_zoom': coverZoom,
          },
        },
      InvitationTemplate(:final design, :final format) => {
        'kind': 'invitation',
        'invitation_design': design,
        'format': format.wireName,
      },
      CustomTemplate(
        :final imagePath,
        :final width,
        :final height,
        :final placement,
        :final format,
        :final style,
        :final cardSize,
      ) =>
        {
          'kind': 'custom',
          if (format != TicketFormat.band) 'format': format.wireName,
          if (cardSize != CardSize.a6) 'card_size': cardSize.wireName,
          if (style != null) ...{
            'holder_color': style.holderInk.wireName,
            'holder_font': style.holderFont.wireName,
            'number_color': style.numberInk.wireName,
          },
          'image_path': imagePath,
          'image_width': width,
          'image_height': height,
          'qr_x': placement.qrX,
          'qr_y': placement.qrY,
          'qr_size': placement.qrSize,
          'ref_x': placement.refX,
          'ref_y': placement.refY,
          if (placement.holderPlaced) ...{
            'holder_x': placement.holderX,
            'holder_y': placement.holderY,
          },
        },
    };

/// Échecs présentés au promoteur (codes de la migration 3100).
enum TemplateFailure implements Exception {
  /// QR sous 35 % de la hauteur (`template_qr_too_small`).
  qrTooSmall,

  /// Image absente ou mal placée (`template_image_invalid`).
  imageInvalid,

  /// Image trop lourde (plus de 2 Mo).
  imageTooLarge,

  /// Image illisible ou de mauvaises proportions.
  imageFormat,

  /// Événement clôturé (`event_locked`).
  locked,

  /// Droits insuffisants (`category_not_found`, `event_not_found`).
  notFound,

  /// Placement refusé (`template_invalid`).
  invalid,

  /// Mention libre ou formule trop longue (`ticket_fields_text_too_long`).
  textTooLong,

  /// Réseau.
  network;

  static TemplateFailure fromCode(String code) => switch (code) {
    'template_qr_too_small' => qrTooSmall,
    'template_image_invalid' => imageInvalid,
    'event_locked' => locked,
    'category_not_found' || 'event_not_found' => notFound,
    'template_invalid' || 'ticket_fields_invalid' => invalid,
    'ticket_fields_text_too_long' => textTooLong,
    _ => network,
  };
}

/// Modèles de tickets (migration 3100) et images importées.
abstract interface class TicketTemplateRepository {
  /// Modèles enregistrés des catégories de l'événement.
  Future<Map<String, TicketTemplate>> forEvent(String eventId);

  /// Enregistre le modèle d'une catégorie ; `null` : retour au modèle
  /// proposé. Lève [TemplateFailure].
  Future<void> save(String categoryId, TicketTemplate? template);

  /// Envoie l'image d'un design et renvoie son chemin. Lève
  /// [TemplateFailure].
  Future<String> uploadImage(
    TicketEvent event,
    Uint8List bytes,
    String mimeType,
  );

  /// Adresse publique d'une image enregistrée.
  String imageUrl(String path);

  /// Catégorie et numéro d'ordre des tickets.
  Future<Map<String, TicketArtInfo>> artInfo(List<String> ticketIds);

  /// Informations affichées de l'événement et de ses catégories.
  Future<TicketDisplaySettings> display(String eventId);

  /// Enregistre les informations affichées : de l'événement ([categoryId]
  /// null ; tickets ou invitations selon [invitation]) ou d'une catégorie
  /// ([fields] null : comme l'événement). Lève [TemplateFailure].
  Future<TicketDisplaySettings> saveFields(
    String eventId, {
    required TicketFields? fields,
    String? categoryId,
    bool invitation = false,
  });
}
