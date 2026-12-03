import 'dart:async';
import 'dart:collection';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:material_ui/material_ui.dart';
import 'package:ticketsur/features/badges/domain/badge_custom_design.dart';

/// Image d'un design importé : choisie sur le téléphone (pas encore
/// envoyée) ou enregistrée ; `null` si on ne la connaît pas.
ImageProvider? badgeLayoutImage(BadgeLayout layout) =>
    switch ((layout.localBytes, layout.imageUrl)) {
      (final Uint8List bytes?, _) => MemoryImage(bytes),
      (null, final String url?) => NetworkImage(url),
      _ => null,
    };

/// Image de fond telle qu'elle est dessinée : 1240 pixels de large au plus
/// (300 ppp sur un A6), pour ne pas décoder une image de 2400 pixels à
/// chaque badge.
ImageProvider badgeBackgroundProvider(ImageProvider image) =>
    ResizeImage(image, width: 1240);

/// Luminances déjà mesurées, par image (les plus récentes gardées).
final LinkedHashMap<ImageProvider, BadgeLuminance> _measured = LinkedHashMap();
const int _keep = 24;

/// Luminance déjà mesurée de [image] (sans attendre).
BadgeLuminance? cachedBadgeLuminance(ImageProvider image) => _measured[image];

/// Garde la luminance d'une image mesurée ailleurs (analyse à l'import).
void rememberBadgeLuminance(ImageProvider image, BadgeLuminance luminance) {
  _measured
    ..remove(image)
    ..[image] = luminance;
  while (_measured.length > _keep) {
    _measured.remove(_measured.keys.first);
  }
}

/// Mesure la luminance de [image] sur une version de 48 pixels de large ;
/// `null` si l'image ne se charge pas (le texte « Auto » reste alors en Nuit
/// avec un liseré blanc, lisible partout).
Future<BadgeLuminance?> badgeBackgroundLuminance(ImageProvider image) async {
  if (_measured[image] case final known?) return known;
  final completer = Completer<ui.Image?>();
  final stream = ResizeImage(
    image,
    width: 48,
  ).resolve(ImageConfiguration.empty);
  late final ImageStreamListener listener;
  listener = ImageStreamListener(
    (info, _) {
      if (!completer.isCompleted) completer.complete(info.image.clone());
      info.dispose();
      stream.removeListener(listener);
    },
    onError: (_, _) {
      if (!completer.isCompleted) completer.complete(null);
      stream.removeListener(listener);
    },
  );
  stream.addListener(listener);
  final decoded = await completer.future.timeout(
    const Duration(seconds: 20),
    onTimeout: () => null,
  );
  if (decoded == null) return null;
  try {
    final data = await decoded.toByteData();
    if (data == null) return null;
    final luminance = BadgeLuminance.fromRgba(
      data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes),
      decoded.width,
      decoded.height,
    );
    rememberBadgeLuminance(image, luminance);
    return luminance;
  } finally {
    decoded.dispose();
  }
}
