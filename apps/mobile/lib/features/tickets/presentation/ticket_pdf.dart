import 'dart:math' as math;
import 'dart:typed_data';

import 'package:intl/intl.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:ticketsur/app/app_locale.dart';
import 'package:ticketsur/design_system/brand_pdf.dart';
import 'package:ticketsur/features/events/domain/event.dart';
import 'package:ticketsur/features/events/domain/event_time.dart';
import 'package:ticketsur/features/ticket_templates/domain/ticket_template.dart';
import 'package:ticketsur/features/ticket_templates/domain/ticket_theme.dart';
import 'package:ticketsur/features/tickets/domain/ticket.dart';

/// Texte compatible avec la police PDF standard (Helvetica, Latin-1) :
/// accents français conservés, ponctuation typographique simplifiée, tout
/// autre symbole remplacé par « ? ».
String pdfSafe(String text) {
  const replacements = {
    '–': '-',
    '—': '-',
    '→': '-',
    '‘': "'",
    '’': "'",
    '“': '"',
    '”': '"',
    '…': '...',
    'œ': 'oe',
    'Œ': 'OE',
    '€': 'EUR',
    '\u202F': ' ',
  };
  final buffer = StringBuffer();
  for (final rune in text.runes) {
    final char = String.fromCharCode(rune);
    if (rune < 0x80 || (rune >= 0xA0 && rune <= 0xFF)) {
      buffer.write(char);
    } else {
      buffer.write(replacements[char] ?? '?');
    }
  }
  return buffer.toString();
}

/// Date et heures de l'événement, dans son fuseau, pour le PDF.
String pdfEventDates(TicketEvent event) {
  final start = wallTimeIn(event.timezone, event.startsAt);
  final end = wallTimeIn(event.timezone, event.endsAt);
  final day = DateFormat.yMMMMEEEEd(appLocaleTag);
  final time = DateFormat('HH:mm', appLocaleTag);
  final sameDay =
      start.year == end.year &&
      start.month == end.month &&
      start.day == end.day;
  return sameDay
      ? '${day.format(start)}, ${time.format(start)} – ${time.format(end)}'
      : '${day.format(start)} ${time.format(start)} – '
            '${day.format(end)} ${time.format(end)}';
}

/// Clé du fond d'un ticket : sa catégorie (ou, à défaut, son nom).
String ticketBackgroundKey(TicketArt? art, TicketSecret ticket) =>
    art?.info[ticket.ticketId]?.categoryId ??
    '${ticket.categoryName}|${ticket.isInvitation}';

/// Largeur des pages : 18 cm, hauteur selon le modèle (2,4:1 pour les
/// thèmes intégrés).
const double _pageWidth = 180 * PdfPageFormat.mm;

PdfColor _pdfColor(int argb) => PdfColor.fromInt(argb);

/// Un ticket par page, au format du modèle de sa catégorie (ADR 0022).
///
/// [backgrounds] : fond de chaque catégorie ([ticketBackgroundKey]), rendu
/// une seule fois en image ; sans lui, un fond simple est dessiné. Le QR,
/// le numéro, la référence et le titulaire sont dessinés par-dessus, en
/// vecteurs. [logo] : logo Tikéo du fond simple.
Future<Uint8List> buildTicketsPdf({
  required TicketEvent event,
  required List<TicketSecret> tickets,
  required String organizationName,
  Uint8List? logo,
  TicketArt? art,
  Map<String, Uint8List> backgrounds = const {},
  String Function(String number) numberText = _frenchNumber,
  String Function(String name) holderText = _frenchHolder,
}) async {
  final doc = pw.Document(
    title: pdfSafe('Tickets - ${event.title}'),
    author: pdfSafe(organizationName),
    creator: 'Tikeo',
  );
  // Une image par fond et une pour le logo, même avec 500 tickets.
  final resolved = _Resolved(
    event: event,
    art: art,
    mark: logo == null ? null : pw.MemoryImage(logo),
    images: {
      for (final entry in backgrounds.entries)
        entry.key: pw.MemoryImage(entry.value),
    },
    numberText: numberText,
    holderText: holderText,
  );
  for (final ticket in tickets) {
    final template = resolved.templateOf(ticket);
    final height = _pageWidth / TicketGeometry.of(template).size.aspectRatio;
    doc.addPage(
      pw.Page(
        pageFormat: PdfPageFormat(_pageWidth, height),
        margin: pw.EdgeInsets.zero,
        build: (context) => _ticketArt(resolved, ticket, _pageWidth),
      ),
    );
  }
  return await doc.save();
}

/// Ce qui sert à dessiner tous les tickets d'un document.
final class _Resolved {
  new({
    required this.event,
    required this.art,
    required this.mark,
    required this.images,
    required this.numberText,
    required this.holderText,
  }) : dates = pdfSafe(pdfEventDates(event)),
       fallback = BuiltinTemplate(defaultThemeFor(event.kind));

  final TicketEvent event;
  final TicketArt? art;
  final pw.ImageProvider? mark;
  final Map<String, pw.ImageProvider> images;
  final String Function(String number) numberText;
  final String Function(String name) holderText;
  final String dates;
  final TicketTemplate fallback;

  TicketTemplate templateOf(TicketSecret ticket) =>
      art?.templateOfTicket(ticket.ticketId) ?? fallback;

  /// Informations affichées du ticket (ADR 0072).
  TicketDisplay displayOf(TicketSecret ticket) =>
      art?.displayOfTicket(ticket.ticketId, invitation: ticket.isInvitation) ??
      TicketDisplay(invitation: ticket.isInvitation);
}

/// Un ticket de [width] de large, au format de son modèle.
pw.Widget _ticketArt(_Resolved r, TicketSecret ticket, double width) {
  final event = r.event;
  final art = r.art;
  final mark = r.mark;
  final dates = r.dates;
  final numberText = r.numberText;
  final holderText = r.holderText;
  final template = r.templateOf(ticket);
  final geometry = TicketGeometry.of(template);
  final scale = width / TicketGeometry.width;
  final height = geometry.size.height * scale;
  final background = r.images[ticketBackgroundKey(art, ticket)];
  final shown = r.displayOf(ticket);
  final number = shown.show(TicketField.number)
      ? art?.info[ticket.ticketId]?.number
      : null;
  final reference = shown.show(TicketField.reference) ? ticket.reference : null;
  final holder = shown.show(TicketField.holder) ? ticket.holderName : null;
  final qr = geometry.qr;
  return pw.SizedBox(
    width: width,
    height: height,
    child: pw.Stack(
      children: [
        if (background != null)
          pw.Positioned(
            left: 0,
            top: 0,
            child: pw.Image(
              background,
              width: width,
              height: height,
              fit: pw.BoxFit.fill,
            ),
          )
        else
          ..._fallbackBackground(
            template,
            width: width,
            scale: scale,
            height: height,
            event: event,
            dates: shown.show(TicketField.datetime) ? dates : '',
            categoryName: ticket.categoryName,
            mark: mark,
          ),
        pw.Positioned(
          left: qr.left * scale,
          top: qr.top * scale,
          child: pw.BarcodeWidget(
            barcode: pw.Barcode.qrCode(
              errorCorrectLevel: pw.BarcodeQRCorrectionLevel.medium,
            ),
            data: ticket.token,
            width: qr.width * scale,
            height: qr.height * scale,
            padding: pw.EdgeInsets.all(
              TicketGeometry.quietZone(qr.width) * scale,
            ),
            backgroundColor: PdfColors.white,
          ),
        ),
        if (template is CustomTemplate &&
            (number != null ||
                reference != null ||
                (holder != null && !template.placement.holderPlaced)))
          pw.Positioned(
            left:
                (template.placement.refX * geometry.size.width -
                    TicketGeometry.customBlockWidth / 2) *
                scale,
            top: template.placement.refY * geometry.size.height * scale,
            child: pw.SizedBox(
              width: TicketGeometry.customBlockWidth * scale,
              child: pw.Center(
                child: pw.Container(
                  padding: pw.EdgeInsets.symmetric(
                    horizontal: 14 * scale,
                    vertical: 8 * scale,
                  ),
                  decoration: pw.BoxDecoration(
                    color: PdfColors.white,
                    borderRadius: pw.BorderRadius.all(
                      pw.Radius.circular(10 * scale),
                    ),
                  ),
                  child: pw.Column(
                    mainAxisSize: pw.MainAxisSize.min,
                    children: [
                      if (number != null)
                        pw.Text(
                          pdfSafe(numberText(formatTicketNumber(number))),
                          style: pw.TextStyle(
                            fontSize: 22 * scale,
                            fontWeight: pw.FontWeight.bold,
                          ),
                        ),
                      if (reference != null)
                        pw.Text(
                          reference,
                          style: pw.TextStyle(
                            fontSize: 16 * scale,
                            color: _pdfColor(0xFF4B5563),
                          ),
                        ),
                      if (holder case final name?
                          when !template.placement.holderPlaced)
                        pw.Text(
                          pdfSafe(name),
                          maxLines: 1,
                          style: pw.TextStyle(
                            fontSize: 16 * scale,
                            fontWeight: pw.FontWeight.bold,
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        if (template is CustomTemplate &&
            template.placement.holderPlaced &&
            holder != null)
          pw.Positioned(
            left:
                (template.placement.holderX! * geometry.size.width -
                    TicketGeometry.customBlockWidth / 2) *
                scale,
            top: template.placement.holderY! * geometry.size.height * scale,
            child: pw.SizedBox(
              width: TicketGeometry.customBlockWidth * scale,
              child: pw.Center(
                child: pw.Container(
                  padding: pw.EdgeInsets.symmetric(
                    horizontal: 14 * scale,
                    vertical: 6 * scale,
                  ),
                  decoration: pw.BoxDecoration(
                    color: PdfColors.white,
                    borderRadius: pw.BorderRadius.all(
                      pw.Radius.circular(10 * scale),
                    ),
                  ),
                  child: pw.Text(
                    pdfSafe(holder),
                    maxLines: 1,
                    style: pw.TextStyle(
                      fontSize: 18 * scale,
                      fontWeight: pw.FontWeight.bold,
                    ),
                  ),
                ),
              ),
            ),
          ),
        if (template is! CustomTemplate) ...[
          if (number != null)
            pw.Positioned(
              left: TicketGeometry.stubLeft * scale,
              top: TicketGeometry.numberTop * scale,
              child: pw.SizedBox(
                width: TicketGeometry.stubWidth * scale,
                child: pw.Text(
                  pdfSafe(numberText(formatTicketNumber(number))),
                  textAlign: pw.TextAlign.center,
                  style: pw.TextStyle(
                    fontSize: 16 * scale,
                    fontWeight: pw.FontWeight.bold,
                    color: _pdfColor(0xFF111827),
                  ),
                ),
              ),
            ),
          if (reference != null)
            pw.Positioned(
              left: TicketGeometry.stubLeft * scale,
              top: TicketGeometry.referenceTop * scale,
              child: pw.SizedBox(
                width: TicketGeometry.stubWidth * scale,
                child: pw.Text(
                  reference,
                  textAlign: pw.TextAlign.center,
                  style: pw.TextStyle(
                    fontSize: 12 * scale,
                    color: _pdfColor(0xFF6B7280),
                  ),
                ),
              ),
            ),
          if (holder case final name?)
            pw.Positioned(
              left: TicketGeometry.holder.left * scale,
              top: TicketGeometry.holder.top * scale,
              child: pw.SizedBox(
                width: TicketGeometry.holder.width * scale,
                child: pw.Text(
                  pdfSafe(holderText(name)),
                  maxLines: 1,
                  style: pw.TextStyle(
                    fontSize: 15 * scale,
                    fontWeight: pw.FontWeight.bold,
                    color: PdfColors.white,
                  ),
                ),
              ),
            ),
        ],
      ],
    ),
  );
}

/// Nombre de tickets par feuille A4 proposé : de 2 à 8 (décision du 2/12,
/// `claude/specification-invitations-impression.md`). Le PDF ticket par
/// ticket sert pour un seul ticket.
const minTicketsPerSheet = 2;
const maxTicketsPerSheet = 8;

/// Ramène un nombre de tickets par feuille entre 2 et 8.
int clampTicketsPerSheet(int perPage) =>
    perPage.clamp(minTicketsPerSheet, maxTicketsPerSheet);

/// Proportion largeur / hauteur des thèmes intégrés (1080 × 450).
const double builtinTicketAspect =
    TicketGeometry.width / TicketGeometry.builtinHeight;

/// Côté du QR des thèmes intégrés, rapporté à la largeur du ticket.
final double builtinQrRatio =
    TicketGeometry.of(const BuiltinTemplate(0)).qr.width / TicketGeometry.width;

/// QR imprimé sous lequel la feuille avertit (lisible, mais à vérifier).
const double sheetQrWarningCm = 2;

/// QR imprimé sous lequel la planche est refusée (certains designs
/// importés à 7 ou 8 par feuille).
const double sheetQrMinimumCm = 1.2;

const double _sheetMarginMm = 12;
const double _sheetGapMm = 8;
const double _sheetMaxWidthMm = 186;

/// Proportions des tickets d'une planche : la plus petite proportion
/// largeur / hauteur (le ticket le plus haut décide de la largeur commune)
/// et le plus petit QR rapporté à la largeur.
typedef TicketSheetShape = ({double aspectRatio, double qrRatio});

/// Thèmes intégrés seulement.
TicketSheetShape get builtinSheetShape =>
    (aspectRatio: builtinTicketAspect, qrRatio: builtinQrRatio);

/// Proportions d'une planche de tickets aux modèles [templates].
TicketSheetShape ticketSheetShape(Iterable<TicketTemplate> templates) {
  final geometries = [for (final t in templates) TicketGeometry.of(t)];
  if (geometries.isEmpty) return builtinSheetShape;
  return (
    aspectRatio: geometries.map((g) => g.size.aspectRatio).reduce(math.min),
    qrRatio: geometries.map((g) => g.qr.width / g.size.width).reduce(math.min),
  );
}

/// Disposition d'une feuille A4 : colonnes, lignes, orientation et largeur
/// commune des tickets (mm).
typedef SheetLayout = ({int columns, int rows, bool landscape, double widthMm});

/// Disposition retenue pour [perPage] tickets de proportion [aspectRatio] :
/// une ou deux colonnes, feuille en hauteur ou à l'horizontale, celle qui
/// donne les tickets les plus larges (à égalité : moins de colonnes, puis
/// feuille en hauteur). Marges de 12 mm, 8 mm entre les tickets (traits
/// de coupe), 186 mm de large au plus.
SheetLayout sheetLayout(
  int perPage, {
  double aspectRatio = builtinTicketAspect,
}) {
  final n = clampTicketsPerSheet(perPage);
  SheetLayout? best;
  for (final landscape in const [false, true]) {
    final pageWidth = landscape ? 297.0 : 210.0;
    final pageHeight = landscape ? 210.0 : 297.0;
    for (final columns in const [1, 2]) {
      final rows = (n / columns).ceil();
      final byWidth =
          (pageWidth - 2 * _sheetMarginMm - (columns - 1) * _sheetGapMm) /
          columns;
      // Chaque ligne entre deux traits de coupe.
      final slot =
          (pageHeight - 2 * _sheetMarginMm - (rows + 1) * _sheetGapMm) / rows;
      final width = [
        _sheetMaxWidthMm,
        byWidth,
        slot * aspectRatio,
      ].reduce(math.min);
      if (best == null || width > best.widthMm + 0.01) {
        best = (
          columns: columns,
          rows: rows,
          landscape: landscape,
          widthMm: width,
        );
      }
    }
  }
  return best!;
}

/// Largeur d'un ticket (mm) quand la feuille A4 en porte [perPage].
double sheetTicketWidthMm(
  int perPage, {
  double aspectRatio = builtinTicketAspect,
}) => sheetLayout(perPage, aspectRatio: aspectRatio).widthMm;

/// Côté du plus petit QR imprimé (cm) à [perPage] tickets par feuille.
double sheetQrCm(int perPage, [TicketSheetShape? shape]) {
  final s = shape ?? builtinSheetShape;
  return sheetTicketWidthMm(perPage, aspectRatio: s.aspectRatio) *
      s.qrRatio /
      10;
}

/// Planche A4 avec traits de coupe. Sans [perPage], tickets les uns sous
/// les autres, autant que la page en contient en pleine largeur ; avec
/// [perPage] (ramené entre 2 et 8), ce nombre par feuille selon
/// [sheetLayout] : une ou deux colonnes, feuille en hauteur ou à
/// l'horizontale.
Future<Uint8List> buildTicketsSheetPdf({
  required TicketEvent event,
  required List<TicketSecret> tickets,
  required String organizationName,
  Uint8List? logo,
  TicketArt? art,
  Map<String, Uint8List> backgrounds = const {},
  String Function(String number) numberText = _frenchNumber,
  String Function(String name) holderText = _frenchHolder,
  int? perPage,
}) async {
  final doc = pw.Document(
    title: pdfSafe('Tickets - ${event.title}'),
    author: pdfSafe(organizationName),
    creator: 'Tikeo',
  );
  final resolved = _Resolved(
    event: event,
    art: art,
    mark: logo == null ? null : pw.MemoryImage(logo),
    images: {
      for (final entry in backgrounds.entries)
        entry.key: pw.MemoryImage(entry.value),
    },
    numberText: numberText,
    holderText: holderText,
  );
  const margin = _sheetMarginMm * PdfPageFormat.mm;
  const gap = _sheetGapMm * PdfPageFormat.mm;
  if (perPage != null) {
    final shape = ticketSheetShape([
      for (final t in tickets) resolved.templateOf(t),
    ]);
    final layout = sheetLayout(perPage, aspectRatio: shape.aspectRatio);
    final n = clampTicketsPerSheet(perPage);
    final width = layout.widthMm * PdfPageFormat.mm;
    double heightOf(TicketSecret t) =>
        width / TicketGeometry.of(resolved.templateOf(t)).size.aspectRatio;
    for (var i = 0; i < tickets.length; i += n) {
      final group = tickets.sublist(i, math.min(i + n, tickets.length));
      final rows = [
        for (var r = 0; r < group.length; r += layout.columns)
          group.sublist(r, math.min(r + layout.columns, group.length)),
      ];
      doc.addPage(
        pw.Page(
          pageFormat: layout.landscape
              ? PdfPageFormat.a4.landscape
              : PdfPageFormat.a4,
          margin: const pw.EdgeInsets.all(margin),
          build: (context) => pw.Column(
            children: [
              _cutLine(gap),
              for (final row in rows) ...[
                if (layout.columns == 1)
                  _ticketArt(resolved, row.single, width)
                else
                  pw.Row(
                    mainAxisSize: pw.MainAxisSize.min,
                    crossAxisAlignment: pw.CrossAxisAlignment.start,
                    children: [
                      _ticketArt(resolved, row.first, width),
                      // Trait de coupe entre les deux colonnes.
                      _verticalCutLine(gap, row.map(heightOf).reduce(math.max)),
                      if (row.length > 1)
                        _ticketArt(resolved, row[1], width)
                      else
                        pw.SizedBox(width: width),
                    ],
                  ),
                _cutLine(gap),
              ],
            ],
          ),
        ),
      );
    }
    return await doc.save();
  }
  const page = PdfPageFormat.a4;
  const usable = (297 - 2 * _sheetMarginMm) * PdfPageFormat.mm;
  const width = _sheetMaxWidthMm * PdfPageFormat.mm;
  // Répartition par page : chaque ticket entre deux traits de coupe.
  final pages = <List<TicketSecret>>[];
  var current = <TicketSecret>[];
  var used = gap;
  for (final ticket in tickets) {
    final height =
        width / TicketGeometry.of(resolved.templateOf(ticket)).size.aspectRatio;
    if (current.isNotEmpty && used + height + gap > usable) {
      pages.add(current);
      current = [];
      used = gap;
    }
    used += height + gap;
    current.add(ticket);
  }
  if (current.isNotEmpty) pages.add(current);
  for (final group in pages) {
    doc.addPage(
      pw.Page(
        pageFormat: page,
        margin: const pw.EdgeInsets.all(margin),
        build: (context) => pw.Column(
          children: [
            _cutLine(gap),
            for (final ticket in group) ...[
              _ticketArt(resolved, ticket, width),
              _cutLine(gap),
            ],
          ],
        ),
      ),
    );
  }
  return await doc.save();
}

/// Trait de coupe vertical en pointillés, entre deux colonnes.
pw.Widget _verticalCutLine(double gap, double height) => pw.SizedBox(
  width: gap,
  height: height,
  child: pw.Center(
    child: pw.VerticalDivider(
      color: _pdfColor(0xFF9CA3AF),
      thickness: 0.6,
      borderStyle: pw.BorderStyle.dashed,
      width: 0.6,
    ),
  ),
);

/// Trait de coupe en pointillés, au milieu de l'espace entre deux tickets.
pw.Widget _cutLine(double gap) => pw.SizedBox(
  height: gap,
  child: pw.Center(
    child: pw.Divider(
      color: _pdfColor(0xFF9CA3AF),
      thickness: 0.6,
      borderStyle: pw.BorderStyle.dashed,
      height: 0.6,
    ),
  ),
);

String _frenchNumber(String number) => 'N° $number';

String _frenchHolder(String name) => 'Titulaire : $name';

/// Fond simple, sans image : couleurs du thème, titre, dates, talon blanc.
List<pw.Widget> _fallbackBackground(
  TicketTemplate template, {
  required double width,
  required double scale,
  required double height,
  required TicketEvent event,
  required String dates,
  required String categoryName,
  required pw.ImageProvider? mark,
}) {
  if (template is! BuiltinTemplate) {
    return [
      pw.Positioned(
        left: 0,
        top: 0,
        child: pw.Container(
          width: width,
          height: height,
          color: _pdfColor(0xFFE5E7EB),
        ),
      ),
    ];
  }
  final theme = template.theme;
  final dark = _pdfColor(theme.dark.toARGB32());
  final accent = _pdfColor(theme.accent.toARGB32());
  return [
    pw.Positioned(
      left: 0,
      top: 0,
      child: pw.Container(width: width, height: height, color: dark),
    ),
    pw.Positioned(
      left: (TicketGeometry.stubLeft - TicketGeometry.accentBarWidth) * scale,
      top: 0,
      child: pw.Container(
        width: TicketGeometry.accentBarWidth * scale,
        height: height,
        color: accent,
      ),
    ),
    pw.Positioned(
      left: TicketGeometry.stubLeft * scale,
      top: 0,
      child: pw.Container(
        width: TicketGeometry.stubWidth * scale,
        height: height,
        color: PdfColors.white,
      ),
    ),
    pw.Positioned(
      left: 40 * scale,
      top: 120 * scale,
      child: pw.SizedBox(
        width: 700 * scale,
        child: pw.Text(
          pdfSafe(event.title),
          maxLines: 2,
          style: pw.TextStyle(
            fontSize: 40 * scale,
            fontWeight: pw.FontWeight.bold,
            color: PdfColors.white,
          ),
        ),
      ),
    ),
    pw.Positioned(
      left: 40 * scale,
      top: 378 * scale,
      child: pw.Text(
        dates,
        style: pw.TextStyle(fontSize: 15 * scale, color: PdfColors.white),
      ),
    ),
    pw.Positioned(
      left: TicketGeometry.stubLeft * scale,
      top: 346 * scale,
      child: pw.SizedBox(
        width: TicketGeometry.stubWidth * scale,
        child: pw.Text(
          pdfSafe(categoryName.toUpperCase()),
          textAlign: pw.TextAlign.center,
          style: pw.TextStyle(
            fontSize: 14 * scale,
            fontWeight: pw.FontWeight.bold,
            color: _pdfColor(theme.ink.toARGB32()),
          ),
        ),
      ),
    ),
    if (mark != null)
      pw.Positioned(
        left:
            (TicketGeometry.stubLeft + (TicketGeometry.stubWidth - 70) / 2) *
            scale,
        top: 398 * scale,
        child: pw.Container(
          color: BrandPdf.navy,
          padding: pw.EdgeInsets.all(2 * scale),
          child: pw.Image(mark, width: 66 * scale, height: 24 * scale),
        ),
      ),
  ];
}
