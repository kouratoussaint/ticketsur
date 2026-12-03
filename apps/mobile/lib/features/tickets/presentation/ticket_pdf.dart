import 'dart:math' as math;
import 'dart:typed_data';

import 'package:flutter/services.dart' show rootBundle;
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

/// Polices des modèles d'invitation dans le PDF (ADR 0073) : Playfair
/// Display, Yellowtail et Bebas Neue, intégrées au document. Nunito et
/// Inter (polices variables) deviennent Helvetica.
final class InvitationPdfFonts {
  const new({
    required this.serif,
    required this.serifBold,
    required this.serifItalic,
    required this.script,
    required this.condensed,
  });

  final pw.Font serif;
  final pw.Font serifBold;
  final pw.Font serifItalic;
  final pw.Font script;
  final pw.Font condensed;

  pw.Font of(InvitationFont font) => switch (font) {
    InvitationFont.serif => serif,
    InvitationFont.serifBold => serifBold,
    InvitationFont.serifItalic => serifItalic,
    InvitationFont.script => script,
    InvitationFont.condensed => condensed,
    InvitationFont.rounded ||
    InvitationFont.sansBold => pw.Font.helveticaBold(),
    InvitationFont.sans => pw.Font.helvetica(),
  };
}

/// Police standard qui remplace [font] quand les polices des invitations
/// ne sont pas chargées.
pw.Font _standardFont(InvitationFont font) => switch (font) {
  InvitationFont.serifBold ||
  InvitationFont.rounded ||
  InvitationFont.sansBold ||
  InvitationFont.condensed => pw.Font.helveticaBold(),
  InvitationFont.serifItalic ||
  InvitationFont.script => pw.Font.helveticaOblique(),
  InvitationFont.serif || InvitationFont.sans => pw.Font.helvetica(),
};

/// Charge les polices des invitations depuis les ressources de l'app ;
/// `null` si l'une manque (le PDF utilise alors Helvetica).
Future<InvitationPdfFonts?> loadInvitationPdfFonts() async {
  Future<pw.Font> ttf(String file) async =>
      pw.Font.ttf(await rootBundle.load('assets/fonts/$file'));
  try {
    return InvitationPdfFonts(
      serif: await ttf('PlayfairDisplay-Regular.ttf'),
      serifBold: await ttf('PlayfairDisplay-Bold.ttf'),
      serifItalic: await ttf('PlayfairDisplay-Italic.ttf'),
      script: await ttf('Yellowtail-Regular.ttf'),
      condensed: await ttf('BebasNeue-Regular.ttf'),
    );
  } on Object {
    return null;
  }
}

/// Page d'un ticket seul : 18 cm de large pour une bande, taille réelle
/// pour une carte A6.
PdfPageFormat _singlePageFormat(TicketTemplate template) {
  final format = template.format;
  if (format.card) {
    // Un design importé garde ses proportions, posé dans le cadre de sa
    // taille à l'impression (A6, A5 ou A4).
    final size = templatePrintSizeMm(template);
    return PdfPageFormat(
      size.width * PdfPageFormat.mm,
      size.height * PdfPageFormat.mm,
    );
  }
  return PdfPageFormat(
    _pageWidth,
    _pageWidth / TicketGeometry.of(template).size.aspectRatio,
  );
}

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
  String guestLabel = _frenchGuestLabel,
  InvitationPdfFonts? fonts,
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
    guestLabel: guestLabel,
    fonts: fonts,
  );
  for (final ticket in tickets) {
    final page = _singlePageFormat(resolved.templateOf(ticket));
    doc.addPage(
      pw.Page(
        pageFormat: page,
        margin: pw.EdgeInsets.zero,
        build: (context) => _ticketArt(resolved, ticket, page.width),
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
    required this.guestLabel,
    required this.fonts,
  }) : dates = pdfSafe(pdfEventDates(event)),
       fallback = BuiltinTemplate(defaultThemeFor(event.kind));

  final TicketEvent event;
  final TicketArt? art;
  final pw.ImageProvider? mark;
  final Map<String, pw.ImageProvider> images;
  final String Function(String number) numberText;
  final String Function(String name) holderText;

  /// « À l'attention de » (invitations).
  final String guestLabel;
  final InvitationPdfFonts? fonts;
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
        // Design d'invitation importé (ADR 0074) : textes sur l'image.
        if (template case CustomTemplate(invitation: true)) ...[
          if (number != null)
            _invitationText(
              r,
              customInvitationTexts(template).number,
              r.numberText(formatTicketNumber(number)),
              scale: scale,
            ),
          if (reference != null)
            _invitationText(
              r,
              customInvitationTexts(
                template,
                showNumber: number != null,
              ).reference,
              reference,
              scale: scale,
            ),
          if (holder?.trim() case final name? when name.isNotEmpty)
            _invitationText(
              r,
              customInvitationTexts(template).guest,
              name,
              scale: scale,
            ),
        ],
        if (template is CustomTemplate &&
            !template.invitation &&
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
            !template.invitation &&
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
        if (template is InvitationTemplate)
          ..._invitationOverlay(
            r,
            InvitationLayout.of(template),
            template.style,
            scale: scale,
            number: number,
            reference: reference,
            holder: holder,
          ),
        if (template is BuiltinTemplate) ...[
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
  // Les cartes d'invitation A6 sont imprimées à part (4 par feuille).
  final geometries = [
    for (final t in templates)
      if (!t.format.card) TicketGeometry.of(t),
  ];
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
///
/// Les cartes d'invitation A6 (ADR 0073) sont imprimées à taille réelle,
/// 4 par feuille, sur leurs propres pages : chaque format a ses pages, dans
/// l'ordre où il apparaît dans la sélection.
Future<Uint8List> buildTicketsSheetPdf({
  required TicketEvent event,
  required List<TicketSecret> tickets,
  required String organizationName,
  Uint8List? logo,
  TicketArt? art,
  Map<String, Uint8List> backgrounds = const {},
  String Function(String number) numberText = _frenchNumber,
  String Function(String name) holderText = _frenchHolder,
  String guestLabel = _frenchGuestLabel,
  InvitationPdfFonts? fonts,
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
    guestLabel: guestLabel,
    fonts: fonts,
  );
  // Un groupe par format et taille à l'impression, dans l'ordre où il
  // apparaît dans la sélection.
  final byFormat = <(TicketFormat, CardSize), List<TicketSecret>>{};
  for (final ticket in tickets) {
    final template = resolved.templateOf(ticket);
    (byFormat[(template.format, template.cardSize)] ??= []).add(ticket);
  }
  for (final MapEntry(key: (format, size), value: group) in byFormat.entries) {
    if (format.card) {
      _addCardPages(doc, resolved, group, format, size);
    } else if (perPage != null) {
      _addBandPages(doc, resolved, group, perPage);
    } else {
      _addStackedPages(doc, resolved, group);
    }
  }
  return await doc.save();
}

/// Bandes à [perPage] par feuille (2 à 8), selon [sheetLayout].
void _addBandPages(
  pw.Document doc,
  _Resolved resolved,
  List<TicketSecret> tickets,
  int perPage,
) {
  const margin = _sheetMarginMm * PdfPageFormat.mm;
  const gap = _sheetGapMm * PdfPageFormat.mm;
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
}

/// Bandes les unes sous les autres, en pleine largeur.
void _addStackedPages(
  pw.Document doc,
  _Resolved resolved,
  List<TicketSecret> tickets,
) {
  const margin = _sheetMarginMm * PdfPageFormat.mm;
  const gap = _sheetGapMm * PdfPageFormat.mm;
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
        pageFormat: PdfPageFormat.a4,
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
}

/// Nombre de cartes d'invitation A6 par feuille A4.
const int cardsPerSheet = 4;

/// Feuilles A4 nécessaires pour imprimer les cartes de [templates] (un
/// modèle par carte) : chaque format et chaque taille sur ses pages.
int cardSheetCount(Iterable<TicketTemplate> templates) {
  final counts = <(TicketFormat, CardSize), int>{};
  for (final t in templates) {
    if (!t.format.card) continue;
    counts.update((t.format, t.cardSize), (n) => n + 1, ifAbsent: () => 1);
  }
  return counts.entries.fold(
    0,
    (sum, e) => sum + (e.value / e.key.$2.perSheet).ceil(),
  );
}

/// Cartes à taille réelle sur des feuilles A4 (ADR 0073 et 0075) : 4 cartes
/// A6, 2 cartes A5 ou 1 carte A4 par feuille, dans des cadres jointifs, avec
/// des repères de coupe au bord de la feuille. Une carte aux proportions
/// libres est centrée dans son cadre, sans être déformée, et entourée d'un
/// trait de coupe fin. Les cartes gardent une zone de sécurité de 5 mm.
void _addCardPages(
  pw.Document doc,
  _Resolved resolved,
  List<TicketSecret> cards,
  TicketFormat format,
  CardSize size,
) {
  const mm = PdfPageFormat.mm;
  final box = cardBoxMm(format, size);
  final slotWidth = box.width * mm;
  final slotHeight = box.height * mm;
  // Orientation de la feuille qui loge le plus de cadres.
  ({PdfPageFormat page, int columns, int rows}) grid(PdfPageFormat page) => (
    page: page,
    columns: ((page.width + mm) / slotWidth).floor(),
    rows: ((page.height + mm) / slotHeight).floor(),
  );
  final portrait = grid(PdfPageFormat.a4);
  final landscape = grid(PdfPageFormat.a4.landscape);
  final layout =
      landscape.columns * landscape.rows > portrait.columns * portrait.rows
      ? landscape
      : portrait;
  final page = layout.page;
  final perSheet = math.max(1, layout.columns * layout.rows);
  final left = (page.width - layout.columns * slotWidth) / 2;
  final top = (page.height - layout.rows * slotHeight) / 2;
  const mark = 8 * mm;
  final markColor = _pdfColor(0xFF9CA3AF);
  pw.Widget line(double x, double y, double w, double h) => pw.Positioned(
    left: x,
    top: y,
    child: pw.Container(width: w, height: h, color: markColor),
  );
  for (var i = 0; i < cards.length; i += perSheet) {
    final group = cards.sublist(i, math.min(i + perSheet, cards.length));
    doc.addPage(
      pw.Page(
        pageFormat: page,
        margin: pw.EdgeInsets.zero,
        build: (context) => pw.Stack(
          children: [
            pw.SizedBox(width: page.width, height: page.height),
            for (final (index, card) in group.indexed)
              if (templatePrintSizeMm(resolved.templateOf(card))
                  case final printed) ...[
                pw.Positioned(
                  left:
                      left +
                      (index % layout.columns) * slotWidth +
                      (slotWidth - printed.width * mm) / 2,
                  top:
                      top +
                      (index ~/ layout.columns) * slotHeight +
                      (slotHeight - printed.height * mm) / 2,
                  child: _ticketArt(resolved, card, printed.width * mm),
                ),
                // Carte plus petite que son cadre : trait de coupe autour.
                if (box.width - printed.width > 1 ||
                    box.height - printed.height > 1)
                  pw.Positioned(
                    left:
                        left +
                        (index % layout.columns) * slotWidth +
                        (slotWidth - printed.width * mm) / 2,
                    top:
                        top +
                        (index ~/ layout.columns) * slotHeight +
                        (slotHeight - printed.height * mm) / 2,
                    child: pw.Container(
                      width: printed.width * mm,
                      height: printed.height * mm,
                      decoration: pw.BoxDecoration(
                        border: pw.Border.all(color: markColor, width: 0.4),
                      ),
                    ),
                  ),
              ],
            // Repères de coupe entre les cadres, sur les bords de la feuille.
            for (var c = 1; c < layout.columns; c++) ...[
              line(left + c * slotWidth - 0.3, 0, 0.6, mark),
              line(left + c * slotWidth - 0.3, page.height - mark, 0.6, mark),
            ],
            for (var r = 1; r < layout.rows; r++) ...[
              line(0, top + r * slotHeight - 0.3, mark, 0.6),
              line(page.width - mark, top + r * slotHeight - 0.3, mark, 0.6),
            ],
          ],
        ),
      ),
    );
  }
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

const _frenchGuestLabel = "À l'attention de";

/// Texte d'une invitation posé dans son cadre ([InvitationText]), réduit
/// s'il est trop long, comme à l'écran.
pw.Widget _invitationText(
  _Resolved r,
  InvitationText slot,
  String text, {
  required double scale,
}) {
  final font = r.fonts?.of(slot.font) ?? _standardFont(slot.font);
  final alignment = slot.centered
      ? pw.Alignment.center
      : pw.Alignment.centerLeft;
  return pw.Positioned(
    left: slot.rect.left * scale,
    top: slot.rect.top * scale,
    child: pw.SizedBox(
      width: slot.rect.width * scale,
      height: slot.rect.height * scale,
      child: pw.Align(
        alignment: alignment,
        child: pw.FittedBox(
          fit: pw.BoxFit.scaleDown,
          alignment: alignment,
          child: pw.Text(
            pdfSafe(text),
            maxLines: 1,
            style: pw.TextStyle(
              font: font,
              fontSize: slot.size * scale,
              color: _pdfColor(slot.color.toARGB32()),
              letterSpacing: slot.letterSpacing * scale,
            ),
          ),
        ),
      ),
    ),
  );
}

/// Numéro, référence et invité d'une invitation (ADR 0073), aux places
/// de [InvitationLayout] ; le QR est posé à part.
List<pw.Widget> _invitationOverlay(
  _Resolved r,
  InvitationLayout layout,
  InvitationDesign design, {
  required double scale,
  required int? number,
  required String? reference,
  required String? holder,
}) {
  final name = holder?.trim();
  return [
    if (number != null)
      _invitationText(
        r,
        layout.number,
        r.numberText(formatTicketNumber(number)),
        scale: scale,
      ),
    if (reference != null)
      _invitationText(r, layout.reference, reference, scale: scale),
    if (name != null && name.isNotEmpty) ...[
      if (layout.guestPanel case final panel?) ...[
        pw.Positioned(
          left: panel.left * scale,
          top: panel.top * scale,
          child: pw.Opacity(
            opacity: 0.10,
            child: pw.Container(
              width: panel.width * scale,
              height: panel.height * scale,
              decoration: pw.BoxDecoration(
                color: PdfColors.white,
                borderRadius: pw.BorderRadius.all(
                  pw.Radius.circular(18 * scale),
                ),
              ),
            ),
          ),
        ),
        pw.Positioned(
          left: panel.left * scale,
          top: panel.top * scale,
          child: pw.Opacity(
            opacity: 0.22,
            child: pw.Container(
              width: panel.width * scale,
              height: panel.height * scale,
              decoration: pw.BoxDecoration(
                border: pw.Border.all(color: PdfColors.white, width: scale),
                borderRadius: pw.BorderRadius.all(
                  pw.Radius.circular(18 * scale),
                ),
              ),
            ),
          ),
        ),
      ],
      _invitationText(r, layout.guestLabel, r.guestLabel, scale: scale),
      _invitationText(r, layout.guestName, name, scale: scale),
      if (layout.guestUnderline case final line?)
        pw.Positioned(
          left: line.left * scale,
          top: line.top * scale,
          child: pw.Container(
            width: line.width * scale,
            height: line.height * scale,
            color: _pdfColor(design.guestUnderline!.toARGB32()),
          ),
        ),
    ],
  ];
}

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
  if (template case InvitationTemplate(:final style)) {
    final ink = _pdfColor(style.ink.toARGB32());
    final layout = InvitationLayout.of(template);
    return [
      pw.Positioned(
        left: 0,
        top: 0,
        child: pw.Container(
          width: width,
          height: height,
          color: _pdfColor(style.background.toARGB32()),
        ),
      ),
      pw.Positioned(
        left: layout.contentLeft * scale,
        top: layout.headlineTop * scale,
        child: pw.SizedBox(
          width: layout.contentWidth * scale,
          child: pw.Text(
            pdfSafe(event.title),
            maxLines: 3,
            style: pw.TextStyle(
              fontSize: 48 * scale,
              fontWeight: pw.FontWeight.bold,
              color: _pdfColor(style.titleColor.toARGB32()),
            ),
          ),
        ),
      ),
      pw.Positioned(
        left: layout.contentLeft * scale,
        top: layout.infoTop * scale,
        child: pw.SizedBox(
          width: layout.contentWidth * scale,
          child: pw.Text(
            dates,
            style: pw.TextStyle(fontSize: 18 * scale, color: ink),
          ),
        ),
      ),
      pw.Positioned(
        left: layout.qrCard.left * scale,
        top: layout.qrCard.top * scale,
        child: pw.Container(
          width: layout.qrCard.width * scale,
          height: layout.qrCard.height * scale,
          color: PdfColors.white,
        ),
      ),
    ];
  }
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
