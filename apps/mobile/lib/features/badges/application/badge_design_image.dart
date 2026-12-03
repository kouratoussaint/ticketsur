import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart' show compute;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image/image.dart' as img;
import 'package:ticketsur/features/badges/domain/badge_custom_design.dart';
import 'package:ticketsur/features/events/application/cover_picker.dart';
import 'package:ticketsur/features/events/domain/event.dart' show CoverImage;
import 'package:ticketsur/features/ticket_templates/domain/ticket_template.dart'
    show largestLightSquare;

/// Image choisie pour un design importé, prête à placer : octets (PNG ou
/// JPEG), taille, luminance (couleur « Auto ») et plus grande zone claire
/// (proportions de la largeur et de la hauteur), où l'on propose le QR.
typedef BadgeDesignImage = ({
  Uint8List bytes,
  String mimeType,
  int width,
  int height,
  BadgeLuminance luminance,
  ({double x, double y, double side})? lightSquare,
});

/// Choix de l'image d'un design (galerie ; faux sélecteur en test).
final badgeDesignPickerProvider = Provider<Future<CoverImage?> Function()>(
  // 2400 px au plus : net à l'impression, sous la limite de 5 Mo.
  (ref) =>
      () => pickImage(CoverSource.gallery, maxDimension: 2400),
);

/// Analyse d'une image de design (décodage réel ; fausse analyse en test).
final badgeDesignAnalyzerProvider =
    Provider<
      Future<BadgeDesignImage> Function(Uint8List bytes, String mimeType)
    >((ref) => analyzeBadgeDesignImage);

/// Limite de l'espace `badge-designs`.
const int _maxBytes = 5 * 1024 * 1024;

/// Largeur de l'image réduite pour la luminance et la zone claire.
const int _sampleWidth = 120;

/// Décode l'image (taille, échantillon) ; la recompresse en JPEG si elle
/// n'est ni PNG ni JPEG, ou trop lourde. Lève une erreur si illisible.
Future<BadgeDesignImage> analyzeBadgeDesignImage(
  Uint8List bytes,
  String mimeType,
) async {
  var data = bytes;
  var type = mimeType;
  if ((type != 'image/png' && type != 'image/jpeg') ||
      data.length > _maxBytes) {
    data = await compute(_toJpeg, data);
    type = 'image/jpeg';
  }
  final buffer = await ui.ImmutableBuffer.fromUint8List(data);
  final descriptor = await ui.ImageDescriptor.encoded(buffer);
  final width = descriptor.width;
  final height = descriptor.height;
  final sampleWidth = width < _sampleWidth ? width : _sampleWidth;
  final sampleHeight = (height * sampleWidth / width).round().clamp(1, height);
  final codec = await descriptor.instantiateCodec(
    targetWidth: sampleWidth,
    targetHeight: sampleHeight,
  );
  final frame = await codec.getNextFrame();
  final pixels = await frame.image.toByteData();
  frame.image.dispose();
  codec.dispose();
  descriptor.dispose();
  buffer.dispose();
  if (pixels == null) throw const FormatException('image illisible');
  final rgba = pixels.buffer.asUint8List(
    pixels.offsetInBytes,
    pixels.lengthInBytes,
  );
  final square = largestLightSquare(rgba, sampleWidth, sampleHeight);
  return (
    bytes: data,
    mimeType: type,
    width: width,
    height: height,
    luminance: BadgeLuminance.fromRgba(rgba, sampleWidth, sampleHeight),
    lightSquare: square == null
        ? null
        : (
            x: square.x / sampleWidth,
            y: square.y / sampleHeight,
            side: square.side / sampleWidth,
          ),
  );
}

Uint8List _toJpeg(Uint8List bytes) {
  final image = img.decodeImage(bytes);
  if (image == null) throw const FormatException('image illisible');
  return Uint8List.fromList(img.encodeJpg(image, quality: 88));
}
