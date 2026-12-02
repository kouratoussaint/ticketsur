import 'dart:math' as math;
import 'dart:typed_data';

import 'package:flutter/foundation.dart' show compute, immutable;
import 'package:image/image.dart' as img;
import 'package:ticketsur/features/badges/domain/badge.dart';

/// Proportions de la photo d'un badge (portrait 3:4).
const double badgePhotoAspect = 3 / 4;

/// Cadrage choisi : alignement (-1 à 1, comme `Alignment`) et zoom (≥ 1).
@immutable
final class BadgeCrop {
  const new({this.x = 0, this.y = 0, this.zoom = 1});

  final double x;
  final double y;
  final double zoom;

  BadgeCrop copyWith({double? x, double? y, double? zoom}) =>
      BadgeCrop(x: x ?? this.x, y: y ?? this.y, zoom: zoom ?? this.zoom);
}

/// Rectangle découpé dans une image de [width] × [height] pour [crop] :
/// même calcul que l'aperçu (`BoxFit.cover` + alignement, puis zoom autour
/// du point d'alignement).
({int x, int y, int width, int height}) badgeCropRect(
  int width,
  int height,
  BadgeCrop crop,
) {
  final zoom = math.max(1, crop.zoom);
  var cropWidth = width.toDouble();
  var cropHeight = cropWidth / badgePhotoAspect;
  if (cropHeight > height) {
    cropHeight = height.toDouble();
    cropWidth = cropHeight * badgePhotoAspect;
  }
  cropWidth /= zoom;
  cropHeight /= zoom;
  final x = (width - cropWidth) * (crop.x.clamp(-1, 1) + 1) / 2;
  final y = (height - cropHeight) * (crop.y.clamp(-1, 1) + 1) / 2;
  return (
    x: x.round().clamp(0, width - 1),
    y: y.round().clamp(0, height - 1),
    width: math.max(1, cropWidth.round()),
    height: math.max(1, cropHeight.round()),
  );
}

/// Découpe, réduit (600 × 800 au plus) et compresse la photo (≤ 250 Ko),
/// avec sa vignette 150 × 200, dans un isolat. Image illisible :
/// [BadgeFailure.photoInvalid].
Future<BadgePhoto> prepareBadgePhoto(Uint8List bytes, BadgeCrop crop) async {
  final photo = await compute(_prepare, (bytes, crop));
  if (photo == null) throw BadgeFailure.photoInvalid;
  return photo;
}

BadgePhoto? _prepare((Uint8List, BadgeCrop) input) =>
    prepareBadgePhotoSync(input.$1, input.$2);

/// Version synchrone de [prepareBadgePhoto] (tests) ; `null` si l'image ne
/// se lit pas.
BadgePhoto? prepareBadgePhotoSync(Uint8List bytes, BadgeCrop crop) {
  final img.Image? decoded;
  try {
    decoded = img.decodeImage(bytes);
  } on Object {
    return null;
  }
  if (decoded == null) return null;
  final source = img.bakeOrientation(decoded);
  final rect = badgeCropRect(source.width, source.height, crop);
  final cut = img.copyCrop(
    source,
    x: rect.x,
    y: rect.y,
    width: math.min(rect.width, source.width - rect.x),
    height: math.min(rect.height, source.height - rect.y),
  );
  final opaque = cut.hasAlpha
      ? img.compositeImage(
          img.Image(width: cut.width, height: cut.height)
            ..clear(img.ColorRgb8(255, 255, 255)),
          cut,
        )
      : cut;
  final main = opaque.width > 600
      ? img.copyResize(
          opaque,
          width: 600,
          height: 800,
          interpolation: img.Interpolation.average,
        )
      : opaque;
  late Uint8List jpeg;
  for (final quality in const [85, 78, 70, 62, 55]) {
    jpeg = img.encodeJpg(main, quality: quality);
    if (jpeg.length <= 250 * 1024) break;
  }
  final thumbnail = img.copyResize(
    opaque,
    width: 150,
    height: 200,
    interpolation: img.Interpolation.average,
  );
  return BadgePhoto(
    bytes: jpeg,
    thumbnail: img.encodeJpg(thumbnail, quality: 78),
  );
}
