import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' show Size;

import 'package:flutter/foundation.dart' show immutable;

/// Unités logiques par millimètre imprimé : un badge A6 mesure 420 × 592.
const double badgeUnitsPerMm = 4;

/// Format d'un badge imprimé (vertical).
enum BadgeFormat {
  /// Badge A6 pour tour de cou (105 × 148 mm), 4 par feuille A4.
  a6(105, 148, 600),

  /// Carte CR80 verticale (54 × 85,6 mm), 9 par feuille A4.
  cr80(54, 85.6, 320);

  new(this.widthMm, this.heightMm, this.minImageWidth);

  final double widthMm;
  final double heightMm;

  /// Largeur minimale d'une image importée (150 ppp), comme le serveur.
  final int minImageWidth;

  /// Taille logique du rendu ([badgeUnitsPerMm] unités par millimètre).
  Size get size => Size(widthMm * badgeUnitsPerMm, heightMm * badgeUnitsPerMm);

  /// Hauteur sur largeur.
  double get ratio => heightMm / widthMm;

  /// Largeur minimale du QR (3 cm), en proportion de la largeur.
  double get minQrWidth => 30 / widthMm;

  /// Nom côté serveur (`a6`, `cr80`).
  String get wireName => name;
}

/// Éléments d'un design importé (ordre de l'écran B12).
enum BadgeElementKind {
  photo('photo', 'photo'),
  name('name', null),
  jobTitle('job_title', 'job_title'),
  company('company', 'company'),
  category('category', 'category_name'),
  validity('validity', 'validity'),
  number('number', 'number'),
  event('event', 'event'),
  logo('logo', 'logo'),
  qr('qr', null);

  new(this.wireName, this.field);

  final String wireName;

  /// Information affichée qui le commande (section 7 de la spécification) ;
  /// `null` : toujours sur le badge (nom et QR).
  final String? field;

  bool get required => field == null;

  /// Élément de texte (couleur, taille, alignement réglables).
  bool get isText => switch (this) {
    photo || logo || qr => false,
    _ => true,
  };

  static BadgeElementKind? byWire(String name) =>
      values.where((k) => k.wireName == name).firstOrNull;
}

/// Couleur d'un texte posé sur l'image.
enum BadgeTextColor {
  /// Nuit ou blanc, selon le contraste mesuré sur l'image.
  auto,
  night,
  white,

  /// Couleur de la catégorie du badge.
  category;

  static BadgeTextColor byWire(Object? name) =>
      values.where((c) => c.name == name).firstOrNull ?? auto;
}

/// Alignement d'un texte dans son cadre.
enum BadgeTextAlign {
  start,
  center,
  end;

  static BadgeTextAlign byWire(Object? name) =>
      values.where((a) => a.name == name).firstOrNull ?? center;
}

/// Cadre de la photo.
enum BadgePhotoShape {
  rounded,
  round;

  static BadgePhotoShape byWire(Object? name) =>
      name == 'round' ? round : rounded;
}

/// Taille d'un texte réglée à la main (proportion de la hauteur du badge),
/// bornes du serveur.
const double badgeTextSizeMin = 0.01;
const double badgeTextSizeMax = 0.2;

/// Élément placé sur l'image, en proportions (0 à 1) de l'image. Pour le QR,
/// [h] vaut `w × largeur / hauteur de l'image` (carré) et n'est pas envoyé.
@immutable
final class BadgeElement {
  const new({
    required this.x,
    required this.y,
    required this.w,
    required this.h,
    this.color = BadgeTextColor.auto,
    this.align = BadgeTextAlign.center,
    this.size,
    this.shape = BadgePhotoShape.rounded,
  });

  final double x;
  final double y;
  final double w;
  final double h;
  final BadgeTextColor color;
  final BadgeTextAlign align;

  /// Taille du texte en proportion de la hauteur du badge ; `null` : le
  /// texte remplit son cadre (réduit s'il est long).
  final double? size;
  final BadgePhotoShape shape;

  BadgeElement copyWith({
    double? x,
    double? y,
    double? w,
    double? h,
    BadgeTextColor? color,
    BadgeTextAlign? align,
    double? Function()? size,
    BadgePhotoShape? shape,
  }) => BadgeElement(
    x: x ?? this.x,
    y: y ?? this.y,
    w: w ?? this.w,
    h: h ?? this.h,
    color: color ?? this.color,
    align: align ?? this.align,
    size: size == null ? this.size : size(),
    shape: shape ?? this.shape,
  );

  Map<String, Object?> toJson(BadgeElementKind kind) => {
    'x': _round(x),
    'y': _round(y),
    'w': _round(w),
    if (kind != BadgeElementKind.qr) 'h': _round(h),
    if (kind == BadgeElementKind.photo) 'shape': shape.name,
    if (kind.isText) ...{
      'color': color.name,
      'align': align.name,
      'size': ?switch (size) {
        final s? => _round(s),
        null => null,
      },
    },
  };

  @override
  bool operator ==(Object other) =>
      other is BadgeElement &&
      other.x == x &&
      other.y == y &&
      other.w == w &&
      other.h == h &&
      other.color == color &&
      other.align == align &&
      other.size == size &&
      other.shape == shape;

  @override
  int get hashCode => Object.hash(x, y, w, h, color, align, size, shape);
}

/// Quatre décimales suffisent (0,1 mm sur un A6) et gardent le JSON court.
double _round(double value) => (value * 10000).roundToDouble() / 10000;

double _num(Object? value) => value is num ? value.toDouble() : 0;

/// Mise en page d'un design importé pour un format : image et éléments.
@immutable
final class BadgeLayout {
  const new({
    required this.imageWidth,
    required this.imageHeight,
    required this.elements,
    this.imagePath,
    this.imageUrl,
    this.localBytes,
    this.mimeType,
  });

  /// Lit une mise en page enregistrée (`image_url` ajoutée par le dépôt).
  static BadgeLayout? tryParse(Object? json) {
    if (json is! Map) return null;
    final width = (json['image_width'] as num?)?.toInt() ?? 0;
    final height = (json['image_height'] as num?)?.toInt() ?? 0;
    if (width <= 0 || height <= 0) return null;
    final elements = <BadgeElementKind, BadgeElement>{};
    final raw = json['elements'];
    if (raw is Map) {
      for (final MapEntry(:key, :value) in raw.entries) {
        final kind = BadgeElementKind.byWire('$key');
        if (kind == null || value is! Map) continue;
        final w = _num(value['w']);
        elements[kind] = BadgeElement(
          x: _num(value['x']),
          y: _num(value['y']),
          w: w,
          h: kind == BadgeElementKind.qr
              ? w * width / height
              : _num(value['h']),
          color: BadgeTextColor.byWire(value['color']),
          align: BadgeTextAlign.byWire(value['align']),
          size: (value['size'] as num?)?.toDouble(),
          shape: BadgePhotoShape.byWire(value['shape']),
        );
      }
    }
    return BadgeLayout(
      imagePath: json['image_path'] as String?,
      imageUrl: json['image_url'] as String?,
      imageWidth: width,
      imageHeight: height,
      elements: elements,
    );
  }

  /// Chemin dans l'espace `badge-designs` (`<structure>/<nom>.png|jpg`) ;
  /// `null` tant que l'image choisie n'est pas envoyée.
  final String? imagePath;

  /// Adresse publique de l'image enregistrée.
  final String? imageUrl;

  /// Image choisie sur le téléphone, pas encore envoyée.
  final Uint8List? localBytes;
  final String? mimeType;

  final int imageWidth;
  final int imageHeight;
  final Map<BadgeElementKind, BadgeElement> elements;

  /// Largeur sur hauteur de l'image.
  double get imageAspect => imageWidth / imageHeight;

  /// Image choisie sur le téléphone, pas encore envoyée.
  bool get needsUpload => imagePath == null;

  BadgeLayout withElements(Map<BadgeElementKind, BadgeElement> elements) =>
      BadgeLayout(
        imagePath: imagePath,
        imageUrl: imageUrl,
        localBytes: localBytes,
        mimeType: mimeType,
        imageWidth: imageWidth,
        imageHeight: imageHeight,
        elements: elements,
      );

  /// Après l'envoi de l'image : chemin et adresse (les octets restent pour
  /// l'aperçu, sans nouvel envoi).
  BadgeLayout uploaded(String path, String url) => BadgeLayout(
    imagePath: path,
    imageUrl: url,
    localBytes: localBytes,
    mimeType: mimeType,
    imageWidth: imageWidth,
    imageHeight: imageHeight,
    elements: elements,
  );

  /// JSON pour `set_badge_design` (image déjà envoyée).
  Map<String, Object?> toJson() => {
    'image_path': imagePath,
    'image_width': imageWidth,
    'image_height': imageHeight,
    'elements': {
      for (final kind in BadgeElementKind.values)
        if (elements[kind] case final element?)
          kind.wireName: element.toJson(kind),
    },
  };
}

/// Design importé par le promoteur (B12, ADR 0070) : image A6, image de
/// carte CR80 facultative (sinon mise en page automatique depuis l'A6),
/// bandeau automatique de la couleur de catégorie.
@immutable
final class CustomBadgeDesign {
  const new({required this.a6, this.cr80, this.autoBand = true});

  /// Design importé d'un réglage enregistré ; `null` pour un design Tikéo.
  static CustomBadgeDesign? tryParse(Map<String, Object?>? design) {
    if (design == null || design['kind'] != 'custom') return null;
    final a6 = BadgeLayout.tryParse(design['a6']);
    if (a6 == null) return null;
    return CustomBadgeDesign(
      a6: a6,
      cr80: BadgeLayout.tryParse(design['cr80']),
      autoBand: design['auto_band'] != false,
    );
  }

  final BadgeLayout a6;
  final BadgeLayout? cr80;
  final bool autoBand;

  BadgeLayout? layoutFor(BadgeFormat format) =>
      format == BadgeFormat.a6 ? a6 : cr80;

  Map<String, Object?> toJson() => {
    'kind': 'custom',
    'a6': a6.toJson(),
    if (cr80 case final card?) 'cr80': card.toJson(),
    'auto_band': autoBand,
  };
}

/// Ajoute l'adresse publique des images (`image_url`) aux designs importés
/// d'une réponse `event_badge_setup` : celui de l'événement et ceux des
/// catégories.
Map<String, Object?> withBadgeDesignUrls(
  Map<String, Object?> setup,
  String Function(String path) urlOf,
) {
  Object? design(Object? value) {
    if (value is! Map || value['kind'] != 'custom') return value;
    Object? layout(Object? json) => json is Map && json['image_path'] is String
        ? {...json, 'image_url': urlOf(json['image_path']! as String)}
        : json;
    return {
      ...value,
      'a6': layout(value['a6']),
      'cr80': ?layout(value['cr80']),
    };
  }

  return {
    ...setup,
    'design': design(setup['design']),
    'categories': [
      for (final category in (setup['categories'] as List?) ?? const [])
        if (category is Map)
          {...category, 'design': design(category['design'])}
        else
          category,
    ],
  };
}

/// Ce qui empêche d'utiliser une image comme design.
enum BadgeImageProblem {
  /// Rapport largeur / hauteur trop loin du format (6 % au plus).
  format,

  /// Trop petite pour une impression nette.
  resolution,

  /// Plus de 5 Mo même après compression.
  tooLarge,

  /// Fichier illisible.
  unreadable,
}

/// Contrôle du format et de la résolution, comme le serveur.
BadgeImageProblem? badgeImageProblem(
  BadgeFormat format,
  int width,
  int height,
) {
  if (width <= 0 || height <= 0) return BadgeImageProblem.unreadable;
  if ((height / width - format.ratio).abs() > format.ratio * 0.06) {
    return BadgeImageProblem.format;
  }
  if (width < format.minImageWidth) return BadgeImageProblem.resolution;
  return null;
}

/// Éléments posés à l'import (B12 : Photo, Nom, Fonction, QR, Catégorie,
/// Validité, N°) ; les autres s'ajoutent depuis les puces.
const Set<BadgeElementKind> badgeDefaultElements = {
  BadgeElementKind.photo,
  BadgeElementKind.name,
  BadgeElementKind.jobTitle,
  BadgeElementKind.category,
  BadgeElementKind.validity,
  BadgeElementKind.number,
  BadgeElementKind.qr,
};

/// Place type d'un élément sur un badge du format [format] (proportions),
/// pour une image de rapport [imageAspect] (largeur / hauteur).
BadgeElement badgeDefaultSlot(
  BadgeFormat format,
  BadgeElementKind kind,
  double imageAspect,
) {
  final a6 = format == BadgeFormat.a6;
  BadgeElement box(double x, double y, double w, double h) =>
      BadgeElement(x: x, y: y, w: w, h: h);
  final slot = switch (kind) {
    BadgeElementKind.category => box(0.08, a6 ? 0.045 : 0.04, 0.84, 0.05),
    BadgeElementKind.photo =>
      a6 ? box(0.33, 0.11, 0.34, 0.32) : box(0.34, 0.1, 0.32, 0.27),
    BadgeElementKind.name =>
      a6 ? box(0.06, 0.45, 0.88, 0.07) : box(0.06, 0.385, 0.88, 0.06),
    BadgeElementKind.jobTitle =>
      a6 ? box(0.08, 0.52, 0.84, 0.04) : box(0.08, 0.445, 0.84, 0.04),
    BadgeElementKind.qr =>
      a6 ? box(0.34, 0.58, 0.32, 0) : box(0.222, 0.495, 0.556, 0),
    BadgeElementKind.validity =>
      a6 ? box(0.08, 0.84, 0.56, 0.04) : box(0.06, 0.875, 0.58, 0.04),
    BadgeElementKind.number =>
      a6 ? box(0.64, 0.84, 0.28, 0.04) : box(0.64, 0.875, 0.3, 0.04),
    BadgeElementKind.company =>
      a6 ? box(0.16, 0.885, 0.68, 0.035) : box(0.08, 0.92, 0.84, 0.035),
    BadgeElementKind.event =>
      a6 ? box(0.08, 0.93, 0.76, 0.035) : box(0.08, 0.955, 0.84, 0.035),
    BadgeElementKind.logo =>
      a6 ? box(0.86, 0.88, 0.09, 0.064) : box(0.78, 0.1, 0.16, 0.1),
  };
  return clampBadgeElement(format, kind, slot, imageAspect);
}

/// Éléments proposés à l'import ; le QR va dans la plus grande zone claire
/// de l'image ([lightSquare], proportions de la largeur et de la hauteur)
/// si elle est assez grande et qu'il n'y couvre aucun autre élément, sinon
/// à sa place type.
Map<BadgeElementKind, BadgeElement> badgeDefaultLayout(
  BadgeFormat format,
  double imageAspect, {
  ({double x, double y, double side})? lightSquare,
  Set<BadgeElementKind> kinds = badgeDefaultElements,
}) {
  final elements = {
    for (final kind in BadgeElementKind.values)
      if (kinds.contains(kind) || kind.required)
        kind: badgeDefaultSlot(format, kind, imageAspect),
  };
  if (lightSquare case final square?) {
    // Marge de quatre modules autour du QR déjà comprise dans son cadre.
    final side = math.min(square.side * 0.92, 0.6);
    if (side >= format.minQrWidth) {
      final qr = clampBadgeElement(
        format,
        BadgeElementKind.qr,
        BadgeElement(
          x: square.x + (square.side - side) / 2,
          y: square.y + (square.side - side) * imageAspect / 2,
          w: side,
          h: 0,
        ),
        imageAspect,
      );
      final free = elements.entries.every(
        (entry) =>
            entry.key == BadgeElementKind.qr ||
            !_overlaps(qr, qr.w * imageAspect, entry.value, entry.value.h),
      );
      if (free) elements[BadgeElementKind.qr] = qr;
    }
  }
  return elements;
}

bool _overlaps(BadgeElement a, double ah, BadgeElement b, double bh) =>
    a.x < b.x + b.w && b.x < a.x + a.w && a.y < b.y + bh && b.y < a.y + ah;

/// Mise en page automatique d'une carte CR80 sans image propre : l'image A6
/// recadrée, avec les éléments de l'A6 à leur place type sur une carte.
BadgeLayout automaticCardLayout(BadgeLayout a6) => a6.withElements({
  for (final MapEntry(:key, :value) in a6.elements.entries)
    key:
        badgeDefaultSlot(
          BadgeFormat.cr80,
          key,
          BadgeFormat.cr80.widthMm / BadgeFormat.cr80.heightMm,
        ).copyWith(
          color: value.color,
          align: value.align,
          shape: value.shape,
          size: () => value.size,
        ),
});

/// Garde un élément dans l'image, à une taille utilisable : QR carré de
/// 3 cm au moins, textes et images de 3 % au moins.
BadgeElement clampBadgeElement(
  BadgeFormat format,
  BadgeElementKind kind,
  BadgeElement element,
  double imageAspect,
) {
  if (kind == BadgeElementKind.qr) {
    // Le carré doit tenir dans l'image et dans le format (rendu étiré).
    final heightPerWidth = math.max(imageAspect, 1 / format.ratio);
    final maxW = math.min<double>(1, 1 / heightPerWidth);
    final w = element.w.clamp(format.minQrWidth, maxW);
    final h = w * heightPerWidth;
    return element.copyWith(
      w: w,
      h: w * imageAspect,
      x: element.x.clamp(0, 1 - w),
      y: element.y.clamp(0, math.max(0, 1 - h)),
    );
  }
  final w = element.w.clamp(0.03, 1.0);
  final h = element.h.clamp(0.02, 1.0);
  final size = switch (element.size) {
    final s? => s.clamp(badgeTextSizeMin, badgeTextSizeMax),
    null => null,
  };
  return element.copyWith(
    w: w,
    h: h,
    x: element.x.clamp(0, 1 - w),
    y: element.y.clamp(0, 1 - h),
    size: () => size,
  );
}

/// Luminance relative d'une image réduite (une valeur par pixel), pour
/// choisir la couleur « Auto » d'un texte.
@immutable
final class BadgeLuminance {
  const new(this.width, this.height, this.values);

  /// Depuis des pixels RGBA.
  factory fromRgba(Uint8List rgba, int width, int height) {
    double linear(int channel) {
      final c = channel / 255;
      return c <= 0.04045
          ? c / 12.92
          : math.pow((c + 0.055) / 1.055, 2.4).toDouble();
    }

    final values = Float32List(width * height);
    for (var i = 0; i < values.length; i++) {
      final p = i * 4;
      values[i] =
          0.2126 * linear(rgba[p]) +
          0.7152 * linear(rgba[p + 1]) +
          0.0722 * linear(rgba[p + 2]);
    }
    return BadgeLuminance(width, height, values);
  }

  final int width;
  final int height;
  final Float32List values;

  /// Luminance moyenne d'une zone (proportions de l'image).
  double average(double x, double y, double w, double h) {
    final x0 = (x * width).floor().clamp(0, width - 1);
    final y0 = (y * height).floor().clamp(0, height - 1);
    final x1 = ((x + w) * width).ceil().clamp(x0 + 1, width);
    final y1 = ((y + h) * height).ceil().clamp(y0 + 1, height);
    var sum = 0.0;
    for (var row = y0; row < y1; row++) {
      for (var col = x0; col < x1; col++) {
        sum += values[row * width + col];
      }
    }
    return sum / ((x1 - x0) * (y1 - y0));
  }
}

/// Luminance du Nuit `#022445`.
const double _nightLuminance = 0.0170;

/// Vrai si un texte blanc se lit mieux que du Nuit sur un fond de
/// luminance [luminance].
bool badgeWhiteReadsBetter(double luminance) =>
    1.05 / (luminance + 0.05) > (luminance + 0.05) / (_nightLuminance + 0.05);
