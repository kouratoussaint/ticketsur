import 'package:material_ui/material_ui.dart';
import 'package:ticketsur/design_system/components/cards.dart';
import 'package:ticketsur/design_system/ticketsur_colors.dart';
import 'package:ticketsur/design_system/tikeo_tints.dart';
import 'package:ticketsur/design_system/tikeo_tokens.dart';
import 'package:ticketsur/features/tickets/presentation/ticket_pdf.dart';
import 'package:ticketsur/l10n/l10n.dart';

/// Nombre de tickets par feuille proposé d'abord : le plus grand qui garde
/// les tickets en pleine largeur pour les thèmes intégrés.
const defaultTicketsPerSheet = 3;

/// Feuille « Imprimer des tickets » (#4) : 2 à 8 tickets par feuille A4
/// (décision du 2/12), disposition retenue (colonnes, orientation), aperçu,
/// nombre de feuilles et taille du QR ; avertissement sous 2 cm, refus sous
/// 1,2 cm. [shape] : proportions des modèles des tickets choisis. [cards] :
/// cartes d'invitation A6 parmi eux, imprimées à part, 4 par feuille
/// (ADR 0073). Rend le nombre choisi, ou null si la feuille est fermée.
Future<int?> showPrintSheet(
  BuildContext context, {
  required int count,
  TicketSheetShape? shape,
  int cards = 0,
  int? cardSheets,
}) => showModalBottomSheet<int>(
  context: context,
  useRootNavigator: true,
  isScrollControlled: true,
  showDragHandle: true,
  builder: (context) => PrintSheet(
    count: count,
    shape: shape,
    cards: cards,
    cardSheets: cardSheets,
  ),
);

class PrintSheet extends StatefulWidget {
  const new({
    required this.count,
    this.shape,
    this.cards = 0,
    this.cardSheets,
    super.key,
  });

  /// Nombre de tickets à imprimer.
  final int count;

  /// Cartes d'invitation parmi eux (à taille réelle, à part).
  final int cards;

  /// Feuilles de ces cartes ([cardSheetCount]) ; par défaut, 4 par feuille.
  final int? cardSheets;

  /// Proportions des modèles (thèmes intégrés par défaut).
  final TicketSheetShape? shape;

  @override
  State<PrintSheet> createState() => _PrintSheetState();
}

class _PrintSheetState extends State<PrintSheet> {
  int _perPage = defaultTicketsPerSheet;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final tints = context.tints;
    final shape = widget.shape ?? builtinSheetShape;
    final cards = widget.cards.clamp(0, widget.count);
    final bands = widget.count - cards;
    final cardSheets = widget.cardSheets ?? (cards / cardsPerSheet).ceil();
    final layout = sheetLayout(_perPage, aspectRatio: shape.aspectRatio);
    final sheets = (bands / _perPage).ceil() + cardSheets;
    final qrCm = sheetQrCm(_perPage, shape);
    final small = bands > 0 && qrCm < sheetQrWarningCm;
    final blocked = bands > 0 && qrCm < sheetQrMinimumCm;
    if (bands == 0) return _cardsOnly(context, cards, cardSheets);
    return SafeArea(
      child: SingleChildScrollView(
        key: const Key('print-sheet'),
        padding: const EdgeInsets.fromLTRB(
          TikeoSizes.screenMargin,
          0,
          TikeoSizes.screenMargin,
          TikeoSizes.screenMargin,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(l10n.printTitle, style: theme.textTheme.titleLarge),
            const SizedBox(height: 4),
            Text(
              l10n.printCount(widget.count),
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: TikeoSizes.cardGap),
            Text(l10n.printPerPage, style: theme.textTheme.titleSmall),
            const SizedBox(height: 8),
            SegmentedButton<int>(
              key: const Key('print-per-page'),
              showSelectedIcon: false,
              segments: [
                for (var n = minTicketsPerSheet; n <= maxTicketsPerSheet; n++)
                  ButtonSegment(
                    value: n,
                    label: Text('$n', key: Key('print-per-page-$n')),
                  ),
              ],
              selected: {_perPage},
              onSelectionChanged: (value) =>
                  setState(() => _perPage = value.single),
            ),
            const SizedBox(height: TikeoSizes.cardGap),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(
                  width: layout.landscape ? 150 : 120,
                  child: _A4Preview(
                    layout: layout,
                    shape: shape,
                    count: bands < _perPage ? bands : _perPage,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _Fact(
                        key: const Key('print-sheets'),
                        icon: Icons.description_rounded,
                        label: l10n.printSheets(sheets),
                      ),
                      const SizedBox(height: 12),
                      _Fact(
                        key: const Key('print-layout'),
                        icon: layout.landscape
                            ? Icons.crop_landscape_rounded
                            : Icons.crop_portrait_rounded,
                        label: layout.landscape
                            ? l10n.printLayoutLandscape(layout.columns)
                            : l10n.printLayoutPortrait(layout.columns),
                      ),
                      const SizedBox(height: 12),
                      _Fact(
                        key: const Key('print-qr'),
                        icon: Icons.qr_code_2_rounded,
                        label: l10n.printQrSize(qrCm),
                        tint: small ? tints.amber : null,
                      ),
                      const SizedBox(height: 12),
                      Text(
                        l10n.printHint,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            if (cards > 0) ...[
              const SizedBox(height: TikeoSizes.cardGap),
              TintedBanner(
                key: const Key('print-cards-apart'),
                tint: tints.blue,
                icon: Icons.style_rounded,
                title: l10n.printCardsApart(cards),
              ),
            ],
            if (small) ...[
              const SizedBox(height: TikeoSizes.cardGap),
              TintedBanner(
                key: Key(blocked ? 'print-qr-too-small' : 'print-qr-warning'),
                tint: blocked ? tints.red : tints.amber,
                icon: blocked
                    ? Icons.block_rounded
                    : Icons.warning_amber_rounded,
                title: blocked
                    ? l10n.printQrTooSmall
                    : l10n.printQrWarning(qrCm),
              ),
            ],
            const SizedBox(height: TikeoSizes.sectionGap),
            FilledButton.icon(
              key: const Key('print-generate'),
              onPressed: blocked
                  ? null
                  : () => Navigator.of(context).pop(_perPage),
              icon: const Icon(Icons.picture_as_pdf_rounded),
              label: Text(l10n.printGenerate),
            ),
          ],
        ),
      ),
    );
  }
}

extension on _PrintSheetState {
  /// Seulement des cartes d'invitation A6 : 4 par feuille, sans choix.
  Widget _cardsOnly(BuildContext context, int cards, int sheets) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    return SafeArea(
      child: SingleChildScrollView(
        key: const Key('print-sheet'),
        padding: const EdgeInsets.fromLTRB(
          TikeoSizes.screenMargin,
          0,
          TikeoSizes.screenMargin,
          TikeoSizes.screenMargin,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(l10n.printTitle, style: theme.textTheme.titleLarge),
            const SizedBox(height: TikeoSizes.cardGap),
            TintedBanner(
              key: const Key('print-cards-only'),
              tint: context.tints.blue,
              icon: Icons.style_rounded,
              title: l10n.printCardsOnly(cards, sheets),
            ),
            const SizedBox(height: 12),
            Text(
              l10n.printCardsHint,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: TikeoSizes.sectionGap),
            FilledButton.icon(
              key: const Key('print-generate'),
              onPressed: () => Navigator.of(context).pop(cardsPerSheet),
              icon: const Icon(Icons.picture_as_pdf_rounded),
              label: Text(l10n.printGenerate),
            ),
          ],
        ),
      ),
    );
  }
}

class _Fact extends StatelessWidget {
  const new({required this.icon, required this.label, this.tint, super.key});

  final IconData icon;
  final String label;

  /// Teinte d'alerte (QR petit) ; bleu sinon.
  final TikeoTint? tint;

  @override
  Widget build(BuildContext context) {
    final tint = this.tint ?? context.tints.blue;
    return Row(
      children: [
        Container(
          width: 36,
          height: 36,
          decoration: BoxDecoration(
            color: tint.background,
            shape: BoxShape.circle,
          ),
          child: Icon(icon, size: 20, color: tint.icon),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            label,
            style: Theme.of(context).textTheme.bodyMedium
                ?.copyWith(fontWeight: FontWeight.w600, color: this.tint?.text),
          ),
        ),
      ],
    );
  }
}

/// Aperçu à l'échelle de la première feuille A4, dans la disposition
/// retenue (colonnes, orientation).
class _A4Preview extends StatelessWidget {
  const new({required this.layout, required this.shape, required this.count});

  final SheetLayout layout;
  final TicketSheetShape shape;

  /// Tickets sur la première feuille.
  final int count;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final pageWidth = layout.landscape ? 297.0 : 210.0;
    final pageHeight = layout.landscape ? 210.0 : 297.0;
    return AspectRatio(
      aspectRatio: pageWidth / pageHeight,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final scale = constraints.maxWidth / pageWidth;
          final width = layout.widthMm * scale;
          final height = width / shape.aspectRatio;
          final qr = width * shape.qrRatio;
          final gap = 8 * scale;
          const line = Color(0xFF9CA3AF);
          Widget ticket() => Container(
            width: width,
            height: height,
            decoration: BoxDecoration(
              // Papier blanc dans les deux thèmes : ticket sombre.
              color: TicketSurColors.navy,
              borderRadius: BorderRadius.circular(2),
            ),
            alignment: Alignment.centerRight,
            padding: EdgeInsets.only(right: width * 0.06),
            child: Container(width: qr, height: qr, color: Colors.white),
          );
          Widget cut() => SizedBox(
            height: gap,
            child: Center(child: Container(height: 0.6, color: line)),
          );
          return DecoratedBox(
            key: const Key('print-preview'),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(4),
              border: Border.all(color: theme.colorScheme.outlineVariant),
              boxShadow: TikeoShadows.card,
            ),
            child: Padding(
              padding: EdgeInsets.all(12 * scale),
              child: Column(
                children: [
                  cut(),
                  for (var r = 0; r < count; r += layout.columns) ...[
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        ticket(),
                        if (layout.columns == 2) ...[
                          SizedBox(
                            width: gap,
                            height: height,
                            child: Center(
                              child: Container(width: 0.6, color: line),
                            ),
                          ),
                          if (r + 1 < count)
                            ticket()
                          else
                            SizedBox(width: width),
                        ],
                      ],
                    ),
                    cut(),
                  ],
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
