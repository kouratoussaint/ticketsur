import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ticketsur/features/tickets/presentation/print_sheet.dart';

import '../../helpers/pump_app.dart';

/// Feuille « Imprimer des tickets » avec un design importé au petit QR :
/// avertissement, puis refus sous 1,2 cm.
void main() {
  testWidgets('design importé : QR trop petit à 8 par feuille', (tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.75;
    addTearDown(tester.view.reset);
    await tester.pumpApp(
      const Scaffold(
        body: PrintSheet(count: 16, shape: (aspectRatio: 1.6, qrRatio: 0.12)),
      ),
    );
    FilledButton generate() =>
        tester.widget<FilledButton>(find.byKey(const Key('print-generate')));

    // 3 par feuille : deux colonnes à l'horizontale (tickets plus larges
    // qu'en une colonne), QR de 1,6 cm permis avec un avertissement.
    expect(find.text("2 colonnes, feuille à l'horizontale"), findsOneWidget);
    expect(find.text("QR d'environ 1,6 cm"), findsOneWidget);
    expect(find.byKey(const Key('print-qr-warning')), findsOneWidget);
    expect(generate().onPressed, isNotNull);

    await tester.tap(find.byKey(const Key('print-per-page-8')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('print-qr-too-small')), findsOneWidget);
    expect(
      find.text(
        'QR trop petit pour ce design : choisissez moins de tickets par '
        'feuille.',
      ),
      findsOneWidget,
    );
    expect(generate().onPressed, isNull);
    expect(find.text('2 feuilles'), findsOneWidget);

    await tester.tap(find.byKey(const Key('print-per-page-2')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('print-qr-too-small')), findsNothing);
    expect(find.byKey(const Key('print-qr-warning')), findsNothing);
    expect(generate().onPressed, isNotNull);
    expect(tester.takeException(), isNull);
  });
}
