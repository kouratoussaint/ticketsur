import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart' show compute;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image/image.dart' as img;
import 'package:material_ui/material_ui.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:ticketsur/design_system/widgets/offscreen_png.dart';
import 'package:ticketsur/features/badges/application/badge_providers.dart';
import 'package:ticketsur/features/badges/domain/badge.dart';
import 'package:ticketsur/features/badges/domain/badge_custom_design.dart';
import 'package:ticketsur/features/badges/presentation/artwork/badge_artwork.dart';
import 'package:ticketsur/features/badges/presentation/badge_widgets.dart';
import 'package:ticketsur/features/events/domain/event.dart';
import 'package:ticketsur/features/organizations/application/organization_providers.dart';
import 'package:ticketsur/features/ticket_templates/domain/ticket_template.dart'
    show TicketGeometry;
import 'package:ticketsur/l10n/l10n.dart';

/// Catégorie d'un badge dans les réglages de l'événement.
BadgeCategory? badgeCategoryOf(BadgeSetup setup, String categoryId) =>
    setup.category(categoryId);

/// Badges à imprimer, avec le logo de la structure active.
BadgePrintJob badgePrintJob(
  WidgetRef ref, {
  required TicketEvent event,
  required BadgeSetup setup,
  required List<AccessBadge> badges,
}) {
  final logo = ref.read(activeOrganizationProvider)?.logoUrl;
  return BadgePrintJob(
    event: event,
    setup: setup,
    badges: badges,
    logo: logo == null ? null : NetworkImage(logo),
  );
}

/// Design et informations affichées d'une catégorie (ceux de l'événement
/// par défaut) : numéro d'un design Tikéo, ou design importé (`custom`).
({int design, CustomBadgeDesign? custom, Map<String, bool> fields}) badgeLookOf(
  BadgeSetup setup,
  BadgeCategory? category,
) {
  final design = category?.design ?? setup.design;
  return (
    design: badgeDesignNumber(design) ?? 1,
    custom: CustomBadgeDesign.tryParse(design),
    fields: badgeFieldsOf(category?.fields ?? setup.fields),
  );
}

/// Image d'un design importé introuvable au moment du rendu (réseau).
final class BadgeDesignUnavailable implements Exception {
  const new();

  @override
  String toString() => 'BadgeDesignUnavailable()';
}

/// Prépare le fond d'un design importé avant un rendu hors écran : image
/// mesurée (couleur « Auto » des textes) ; renvoie l'image à précharger.
Future<ImageProvider?> prepareBadgeBackground(BadgeCustomArt? art) async {
  final image = art?.image;
  if (image == null) return null;
  await badgeBackgroundLuminance(image);
  return badgeBackgroundProvider(image);
}

/// Dates et ville de l'événement, pour l'en-tête des badges.
String badgeEventLine(
  AppLocalizations l10n,
  BadgeSetup setup,
  TicketEvent event,
) => [
  badgeValidityLabel(l10n, setup.eventFrom, setup.eventUntil),
  ?event.city,
].join(' · ');

/// Contenu affiché d'un badge réel.
BadgeArtData badgeArtDataOf(
  AppLocalizations l10n, {
  required AccessBadge badge,
  required BadgeSetup setup,
  required TicketEvent event,
  String? token,
  ImageProvider? photo,
  ImageProvider? logo,
  bool photoPlaceholder = false,
}) {
  final category = badgeCategoryOf(setup, badge.categoryId);
  return BadgeArtData(
    name: badge.holderName ?? l10n.badgeArtNumber(badge.number),
    named: badge.holderName != null,
    job: badge.jobTitle,
    company: badge.company,
    category: category?.name ?? l10n.badgeCategoryUnknown,
    color: badgeColor(category?.color ?? '#374151'),
    validity: badgeValidity(l10n, badge, setup),
    number: badge.number,
    eventTitle: event.title,
    eventLine: badgeEventLine(l10n, setup, event),
    photo: photo,
    logo: logo,
    qr: token,
    photoPlaceholder: photoPlaceholder,
  );
}

/// Badges à imprimer ou à envoyer.
final class BadgePrintJob {
  const new({
    required this.event,
    required this.setup,
    required this.badges,
    this.logo,
  });

  final TicketEvent event;
  final BadgeSetup setup;

  /// Badges choisis ; seuls les badges actifs sont rendus.
  final List<AccessBadge> badges;

  /// Logo de la structure (affiché si le design et le réglage le prévoient).
  final ImageProvider? logo;

  List<AccessBadge> get active => [
    for (final badge in badges)
      if (badge.isActive) badge,
  ]..sort((a, b) => a.number.compareTo(b.number));
}

/// Photo d'un badge introuvable au moment du rendu (adresse expirée,
/// réseau) : on n'imprime jamais un badge privé de sa photo sans le dire.
final class BadgePhotoUnavailable implements Exception {
  const new(this.number);

  final int number;

  @override
  String toString() => 'BadgePhotoUnavailable($number)';
}

/// Rendu des badges : PDF (B8) et image pour un téléphone (B6).
abstract interface class BadgePrinter {
  /// PDF A4 : 4 badges A6 ou 9 cartes CR80 par feuille, traits de coupe.
  Future<Uint8List> pdf(
    BuildContext context,
    BadgePrintJob job, {
    required BadgeFormat format,
    void Function(int done, int total)? onProgress,
  });

  /// Image PNG (1080 × 1920) d'un badge, à envoyer sur un téléphone.
  Future<Uint8List> image(
    BuildContext context,
    BadgePrintJob job,
    AccessBadge badge,
  );
}

/// Imprimante par défaut (remplacée dans les tests).
final badgePrinterProvider = Provider<BadgePrinter>(
  (ref) => RenderedBadgePrinter(ref.read(badgeRepositoryProvider)),
);

/// Rend chaque badge hors écran avec le design de sa catégorie.
class RenderedBadgePrinter implements BadgePrinter {
  const new(this.repository);

  final BadgeRepository repository;

  /// Environ 200 points par pouce : texte net, fichier raisonnable ; le QR
  /// est redessiné en vecteur dans le PDF.
  static const double printPixelRatio = 2;

  Future<Map<String, String>> _tokens(List<AccessBadge> badges) async {
    final tokens = <String, String>{};
    for (var start = 0; start < badges.length; start += 200) {
      final chunk = badges.sublist(start, math.min(start + 200, badges.length));
      for (final qr in await repository.exportQr([
        for (final b in chunk) b.id,
      ])) {
        tokens[qr.badgeId] = qr.token;
      }
    }
    return tokens;
  }

  /// Rendu d'un badge ; une photo qui ne se charge pas est redemandée une
  /// fois avec une adresse neuve, puis refusée. Un design importé dont
  /// l'image ne se charge pas est refusé ([BadgeDesignUnavailable]).
  Future<({ui.Image image, Map<GlobalKey, Rect> rects})> _render(
    BuildContext context, {
    required AccessBadge badge,
    required bool withPhoto,
    required Widget Function(ImageProvider? photo) build,
    required Size size,
    required double pixelRatio,
    ImageProvider? background,
    List<ImageProvider> extra = const [],
    List<GlobalKey> keys = const [],
  }) async {
    ImageProvider? photo = withPhoto && badge.photoUrl != null
        ? NetworkImage(badge.photoUrl!)
        : null;
    for (var attempt = 0; ; attempt++) {
      final failed = <ImageProvider>[];
      final rendered = await renderWidgetImage(
        context,
        child: build(photo),
        size: size,
        images: [?photo, ?background, ...extra],
        pixelRatio: pixelRatio,
        keys: keys,
        failedImages: failed,
      );
      if (background != null && failed.contains(background)) {
        rendered.image.dispose();
        throw const BadgeDesignUnavailable();
      }
      if (photo == null || !failed.contains(photo)) return rendered;
      rendered.image.dispose();
      final path = badge.photoPath;
      final fresh = attempt == 0 && path != null
          ? await repository.photoUrl(path)
          : null;
      if (fresh == null) throw BadgePhotoUnavailable(badge.number);
      photo = NetworkImage(fresh);
      if (!context.mounted) throw StateError('context unmounted');
    }
  }

  @override
  Future<Uint8List> pdf(
    BuildContext context,
    BadgePrintJob job, {
    required BadgeFormat format,
    void Function(int done, int total)? onProgress,
  }) async {
    final l10n = context.l10n;
    final badges = job.active;
    final tokens = await _tokens(badges);
    final items = <BadgeSheetItem>[];
    for (final (i, badge) in badges.indexed) {
      if (!context.mounted) throw StateError('context unmounted');
      final token = tokens[badge.id];
      if (token == null) continue;
      final look = badgeLookOf(
        job.setup,
        badgeCategoryOf(job.setup, badge.categoryId),
      );
      final custom = switch (look.custom) {
        final design? => badgeCustomArtOf(design, format),
        null => null,
      };
      final background = await prepareBadgeBackground(custom);
      if (!context.mounted) throw StateError('context unmounted');
      final qrKey = GlobalKey();
      final rendered = await _render(
        context,
        badge: badge,
        withPhoto: look.fields['photo'] ?? true,
        size: format.size,
        pixelRatio: printPixelRatio,
        background: background,
        extra: [?job.logo],
        keys: [qrKey],
        build: (photo) => ColoredBox(
          color: const Color(0xFFFFFFFF),
          child: BadgeArtwork(
            design: look.design,
            custom: custom,
            format: format,
            fields: look.fields,
            qrKey: qrKey,
            data: badgeArtDataOf(
              l10n,
              badge: badge,
              setup: job.setup,
              event: job.event,
              token: token,
              photo: photo,
              logo: job.logo,
            ),
          ),
        ),
      );
      final image = rendered.image;
      final (width, height) = (image.width, image.height);
      final ByteData? raw;
      try {
        raw = await image.toByteData();
      } finally {
        image.dispose();
      }
      final jpeg = await compute(_encodeJpeg, (
        rgba: raw!.buffer.asUint8List(raw.offsetInBytes, raw.lengthInBytes),
        width: width,
        height: height,
      ));
      items.add((jpeg: jpeg, qr: rendered.rects[qrKey], token: token));
      onProgress?.call(i + 1, badges.length);
    }
    return await buildBadgesPdf(items, format, title: job.event.title);
  }

  @override
  Future<Uint8List> image(
    BuildContext context,
    BadgePrintJob job,
    AccessBadge badge,
  ) async {
    final l10n = context.l10n;
    final tokens = await _tokens([badge]);
    final token = tokens[badge.id];
    if (token == null) throw BadgeFailure.notFound;
    if (!context.mounted) throw StateError('context unmounted');
    final look = badgeLookOf(
      job.setup,
      badgeCategoryOf(job.setup, badge.categoryId),
    );
    final custom = switch (look.custom) {
      final design? => badgeCustomArtOf(design, BadgeFormat.a6),
      null => null,
    };
    final background = await prepareBadgeBackground(custom);
    if (!context.mounted) throw StateError('context unmounted');
    final rendered = await _render(
      context,
      badge: badge,
      withPhoto: look.fields['photo'] ?? true,
      size: BadgePhoneCard.size,
      pixelRatio: 3,
      background: background,
      extra: [?job.logo, BadgePhoneCard.logo],
      build: (photo) => BadgePhoneCard(
        design: look.design,
        custom: custom,
        fields: look.fields,
        data: badgeArtDataOf(
          l10n,
          badge: badge,
          setup: job.setup,
          event: job.event,
          token: token,
          photo: photo,
          logo: job.logo,
        ),
      ),
    );
    try {
      final data = await rendered.image.toByteData(
        format: ui.ImageByteFormat.png,
      );
      return data!.buffer.asUint8List();
    } finally {
      rendered.image.dispose();
    }
  }
}

Uint8List _encodeJpeg(({Uint8List rgba, int width, int height}) raw) {
  final image = img.Image.fromBytes(
    width: raw.width,
    height: raw.height,
    bytes: raw.rgba.buffer,
    bytesOffset: raw.rgba.offsetInBytes,
    numChannels: 4,
  );
  return Uint8List.fromList(img.encodeJpg(image, quality: 90));
}

/// Image d'un badge pour un téléphone (B6) : fond Nuit, logo Tikéo, le
/// badge A6 dans son design, consigne. 360 × 640 (rendu à 1080 × 1920).
class BadgePhoneCard extends StatelessWidget {
  const new({
    required this.design,
    required this.fields,
    required this.data,
    this.custom,
    super.key,
  });

  static const Size size = Size(360, 640);
  static const ImageProvider logo = AssetImage(
    'assets/branding/Tikeo_Logo_Clair_480.png',
  );

  final int design;
  final Map<String, bool> fields;
  final BadgeArtData data;

  /// Design importé (format A6), à la place de [design].
  final BadgeCustomArt? custom;

  @override
  Widget build(BuildContext context) => MediaQuery.withNoTextScaling(
    child: SizedBox.fromSize(
      size: size,
      child: ColoredBox(
        color: const Color(0xFF022445),
        child: Column(
          children: [
            const SizedBox(height: 22),
            const Image(image: logo, height: 26),
            const SizedBox(height: 14),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 18),
                child: FittedBox(
                  child: BadgeArtwork(
                    design: design,
                    custom: custom,
                    format: BadgeFormat.a6,
                    fields: fields,
                    data: data,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 14),
            Text(
              context.l10n.badgePhoneShow,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontFamily: 'Nunito',
                fontWeight: FontWeight.w800,
                fontSize: 17,
                color: Color(0xFFFFFFFF),
                decoration: TextDecoration.none,
              ),
            ),
            const SizedBox(height: 22),
          ],
        ),
      ),
    ),
  );
}

// ---------------------------------------------------------------------------
// PDF A4
// ---------------------------------------------------------------------------

/// Badge rendu pour le PDF : image JPEG, position du QR (unités du badge)
/// et contenu du QR, redessiné en vecteur par-dessus l'image.
typedef BadgeSheetItem = ({Uint8List jpeg, Rect? qr, String token});

/// Coins hauts-gauches des badges sur une feuille A4, en millimètres :
/// A6 à taille réelle en 2 × 2 ; CR80 verticales en 3 × 3, 4 mm d'écart.
List<Offset> badgeSheetSlots(BadgeFormat format) => switch (format) {
  BadgeFormat.a6 => const [
    Offset(0, 0.5),
    Offset(105, 0.5),
    Offset(0, 148.5),
    Offset(105, 148.5),
  ],
  BadgeFormat.cr80 => [
    for (var row = 0; row < 3; row++)
      for (var col = 0; col < 3; col++)
        Offset(20 + col * 58, 16.1 + row * 89.6),
  ],
};

/// PDF des badges ([items] dans l'ordre), avec traits de coupe.
Future<Uint8List> buildBadgesPdf(
  List<BadgeSheetItem> items,
  BadgeFormat format, {
  String title = 'Badges',
}) {
  final doc = pw.Document(title: title, author: 'Tikéo');
  final slots = badgeSheetSlots(format);
  for (var start = 0; start < items.length; start += slots.length) {
    final page = items.sublist(
      start,
      math.min(start + slots.length, items.length),
    );
    doc.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        margin: pw.EdgeInsets.zero,
        build: (_) => pw.Stack(
          children: [
            for (final (i, item) in page.indexed)
              pw.Positioned(
                left: slots[i].dx * PdfPageFormat.mm,
                top: slots[i].dy * PdfPageFormat.mm,
                child: _pdfBadge(item, format),
              ),
            ..._cutMarks(format, slots.take(page.length).toList()),
          ],
        ),
      ),
    );
  }
  return doc.save();
}

pw.Widget _pdfBadge(BadgeSheetItem item, BadgeFormat format) {
  const mm = PdfPageFormat.mm;
  final width = format.widthMm * mm;
  final height = format.heightMm * mm;
  const scale = mm / badgeUnitsPerMm;
  final qr = item.qr;
  return pw.SizedBox(
    width: width,
    height: height,
    child: pw.Stack(
      children: [
        pw.Image(
          pw.MemoryImage(item.jpeg),
          width: width,
          height: height,
          fit: pw.BoxFit.fill,
        ),
        if (qr != null)
          pw.Positioned(
            left: qr.left * scale,
            top: qr.top * scale,
            child: pw.BarcodeWidget(
              barcode: pw.Barcode.qrCode(
                errorCorrectLevel: pw.BarcodeQRCorrectionLevel.medium,
              ),
              data: item.token,
              width: qr.width * scale,
              height: qr.height * scale,
              padding: pw.EdgeInsets.all(
                TicketGeometry.quietZone(qr.width) * scale,
              ),
              backgroundColor: PdfColors.white,
            ),
          ),
      ],
    ),
  );
}

List<pw.Widget> _cutMarks(BadgeFormat format, List<Offset> used) {
  const mm = PdfPageFormat.mm;
  const color = PdfColor.fromInt(0xFF9CA3AF);
  pw.Widget line(double left, double top, double width, double height) =>
      pw.Positioned(
        left: left * mm,
        top: top * mm,
        child: pw.Container(
          width: math.max(width * mm, 0.4),
          height: math.max(height * mm, 0.4),
          color: color,
        ),
      );
  if (format == BadgeFormat.a6) {
    // Badges jointifs : coupes au milieu de la feuille, pointillées.
    pw.Widget dashed({required bool vertical}) => pw.Positioned(
      left: vertical ? 105 * mm - 0.3 : 0,
      top: vertical ? 0 : 148.5 * mm - 0.3,
      child: pw.SizedBox(
        width: vertical ? 0.6 : 210 * mm,
        height: vertical ? 297 * mm : 0.6,
        child: vertical
            ? pw.VerticalDivider(
                color: color,
                thickness: 0.6,
                width: 0.6,
                borderStyle: pw.BorderStyle.dashed,
              )
            : pw.Divider(
                color: color,
                thickness: 0.6,
                height: 0.6,
                borderStyle: pw.BorderStyle.dashed,
              ),
      ),
    );
    return [
      if (used.length > 1) dashed(vertical: true),
      if (used.length > 2) dashed(vertical: false),
    ];
  }
  // Cartes CR80 : repères aux quatre coins, dans les marges.
  const mark = 2.5;
  final w = format.widthMm;
  final h = format.heightMm;
  return [
    for (final o in used) ...[
      line(o.dx - mark - 0.5, o.dy, mark, 0),
      line(o.dx, o.dy - mark - 0.5, 0, mark),
      line(o.dx + w + 0.5, o.dy, mark, 0),
      line(o.dx + w, o.dy - mark - 0.5, 0, mark),
      line(o.dx - mark - 0.5, o.dy + h, mark, 0),
      line(o.dx, o.dy + h + 0.5, 0, mark),
      line(o.dx + w + 0.5, o.dy + h, mark, 0),
      line(o.dx + w, o.dy + h + 0.5, 0, mark),
    ],
  ];
}
