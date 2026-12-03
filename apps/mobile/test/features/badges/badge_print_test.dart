import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:barcode_widget/barcode_widget.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:image/image.dart' as img;
import 'package:material_ui/material_ui.dart';
import 'package:ticketsur/app/app.dart';
import 'package:ticketsur/app/routes.dart';
import 'package:ticketsur/features/auth/domain/auth_repository.dart';
import 'package:ticketsur/features/badges/domain/badge.dart';
import 'package:ticketsur/features/badges/presentation/artwork/badge_artwork.dart';
import 'package:ticketsur/features/badges/presentation/badge_print.dart';
import 'package:ticketsur/features/events/domain/event.dart';
import 'package:ticketsur/features/tickets/domain/ticket_delivery.dart';

import '../../helpers/app_harness.dart';
import '../../helpers/fake_auth_repository.dart';
import '../../helpers/fake_badge_repository.dart';
import '../../helpers/fake_event_repository.dart';
import '../../helpers/fake_ticket_sender.dart';
import '../../helpers/pump_app.dart';

/// Designs, impression et envoi des badges (B4 à B6, B8 ; ADR 0067).
const _user = AuthUser(id: 'u1', email: 'chef@exemple.bf');

/// Imprimante de test : note les demandes, rend des octets factices.
class _FakePrinter implements BadgePrinter {
  final List<String> calls = [];
  Exception? failure;

  @override
  Future<Uint8List> pdf(
    BuildContext context,
    BadgePrintJob job, {
    required BadgeFormat format,
    void Function(int done, int total)? onProgress,
  }) async {
    calls.add('pdf ${format.name} ${[for (final b in job.active) b.id]}');
    if (failure case final error?) throw error;
    final total = job.active.length;
    for (var i = 1; i <= total; i++) {
      onProgress?.call(i, total);
    }
    return Uint8List.fromList(utf8.encode('%PDF-test'));
  }

  @override
  Future<Uint8List> image(
    BuildContext context,
    BadgePrintJob job,
    AccessBadge badge,
  ) async {
    calls.add('image ${badge.id}');
    if (failure case final error?) throw error;
    return Uint8List.fromList([137, 80, 78, 71]);
  }
}

BadgeArtData _data({String name = 'Awa Ouédraogo', String? qr}) => BadgeArtData(
  name: name,
  job: 'Régie',
  company: 'Sono Plus',
  category: 'Staff',
  color: badgeColor('#006B5B'),
  validity: 'Du 12 au 14 déc.',
  number: 7,
  eventTitle: 'Festival Kpz',
  eventLine: 'Du 12 au 14 déc. · Ouagadougou',
  qr: qr,
  photoPlaceholder: true,
);

/// Fait avancer un rendu hors écran : cadres de test et temps réel
/// (décodage des images, encodage JPEG dans un isolat) en alternance.
Future<T> _drive<T>(WidgetTester tester, Future<T> future) async {
  T? result;
  Object? error;
  var done = false;
  unawaited(
    future.then(
      (value) {
        result = value;
        done = true;
      },
      onError: (Object e) {
        error = e;
        done = true;
      },
    ),
  );
  for (var i = 0; i < 600 && !done; i++) {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 20)),
    );
    await tester.pump();
  }
  if (error case final e?) fail('rendu en échec : $e');
  expect(done, isTrue, reason: 'rendu non terminé');
  return result as T;
}

int _pages(Uint8List pdf) =>
    RegExp(r'/Type\s*/Page[^s]').allMatches(latin1.decode(pdf)).length;

void main() {
  group('13 designs', () {
    for (final format in BadgeFormat.values) {
      for (var design = 1; design <= 13; design++) {
        testWidgets('design $design en ${format.name} : nom, QR, sans '
            'débordement', (tester) async {
          tester.view.physicalSize = const Size(1200, 1800);
          tester.view.devicePixelRatio = 2;
          addTearDown(tester.view.reset);
          for (final fields in [
            {...badgeDefaultFields, 'personal_notice': true},
            {for (final key in badgeDefaultFields.keys) key: false},
          ]) {
            await tester.pumpApp(
              Center(
                child: BadgeArtwork(
                  design: design,
                  format: format,
                  fields: fields,
                  data: _data(
                    name: 'Abdoul Kader Sawadogo-Ouédraogo de la Régie',
                  ),
                ),
              ),
            );
            expect(tester.takeException(), isNull);
            expect(find.byKey(const Key('badge-art-name')), findsOneWidget);
            expect(find.byType(BarcodeWidget), findsOneWidget);
            final seal = fields['seal']! && badgeSealDesigns.contains(design);
            expect(
              find.byKey(const Key('badge-art-seal')),
              seal ? findsOneWidget : findsNothing,
            );
            if (fields['photo'] == false) {
              expect(find.byKey(const Key('badge-art-photo')), findsNothing);
            }
            expect(tester.getSize(find.byType(BadgeArtwork)), format.size);
          }
        });
      }
    }

    testWidgets('informations masquées : catégorie, validité, numéro', (
      tester,
    ) async {
      await tester.pumpApp(
        Center(
          child: BadgeArtwork(design: 1, format: BadgeFormat.a6, data: _data()),
        ),
      );
      expect(find.text('STAFF'), findsOneWidget);
      expect(find.text('Du 12 au 14 déc.'), findsOneWidget);
      expect(find.text('N° 7'), findsOneWidget);
      expect(find.text('Strictement personnel'), findsNothing);

      await tester.pumpApp(
        Center(
          child: BadgeArtwork(
            design: 1,
            format: BadgeFormat.a6,
            fields: const {
              'photo': true,
              'job_title': true,
              'company': true,
              'category_name': false,
              'category_color': true,
              'validity': false,
              'number': false,
              'event': true,
              'logo': true,
              'personal_notice': true,
              'seal': true,
            },
            data: _data(),
          ),
        ),
      );
      expect(find.text('STAFF'), findsNothing);
      expect(find.text('Du 12 au 14 déc.'), findsNothing);
      expect(find.text('N° 7'), findsNothing);
      expect(find.text('Strictement personnel'), findsOneWidget);
    });

    test('icône de la catégorie d’après son nom', () {
      expect(badgeCategoryIcon('Presse'), Icons.photo_camera_rounded);
      expect(badgeCategoryIcon('Sécurité'), Icons.shield_rounded);
      expect(badgeCategoryIcon('Staff'), Icons.badge_rounded);
    });
  });

  group('PDF A4', () {
    BadgeSheetItem item(int n) {
      final jpeg = Uint8List.fromList(
        img.encodeJpg(img.Image(width: 8, height: 12)),
      );
      return (
        jpeg: jpeg,
        qr: const Rect.fromLTWH(270, 400, 144, 144),
        token: 'TB1.${n.toString().padLeft(43, 'Q')}',
      );
    }

    test('A6 : 4 par feuille à taille réelle ; CR80 : 9 par feuille', () async {
      final a6 = await buildBadgesPdf([
        for (var i = 0; i < 5; i++) item(i),
      ], BadgeFormat.a6);
      expect(latin1.decode(a6.sublist(0, 5)), '%PDF-');
      expect(_pages(a6), 2);
      final cr80 = await buildBadgesPdf([
        for (var i = 0; i < 10; i++) item(i),
      ], BadgeFormat.cr80);
      expect(_pages(cr80), 2);
    });

    test('emplacements : dans la feuille, sans chevauchement', () {
      for (final format in BadgeFormat.values) {
        final slots = badgeSheetSlots(format);
        expect(slots.length, format == BadgeFormat.a6 ? 4 : 9);
        final rects = [
          for (final o in slots)
            Rect.fromLTWH(o.dx, o.dy, format.widthMm, format.heightMm),
        ];
        for (final rect in rects) {
          expect(rect.left >= 0 && rect.top >= 0, isTrue);
          expect(rect.right <= 210.01 && rect.bottom <= 297.01, isTrue);
        }
        for (var i = 0; i < rects.length; i++) {
          for (var j = i + 1; j < rects.length; j++) {
            final overlap = rects[i].intersect(rects[j]);
            expect(overlap.width <= 0.01 || overlap.height <= 0.01, isTrue);
          }
        }
      }
    });
  });

  group('impression et envoi (B8)', () {
    late FakeBadgeRepository badges;
    late _FakePrinter printer;
    late List<String> shared;
    late FakeTicketSender sender;

    setUp(() {
      printer = _FakePrinter();
      shared = [];
      sender = FakeTicketSender();
      badges = FakeBadgeRepository(
        categories: {
          'e1': [badgeCategory()],
        },
        badges: {
          'e1': [
            accessBadge(phone: '+22670112233'),
            accessBadge(id: 'b2', number: 2, holderName: null),
            accessBadge(
              id: 'b3',
              number: 3,
              status: BadgeStatus.revoked,
              revokedReason: 'Perdu',
            ),
          ],
        },
      );
    });

    Future<void> open(WidgetTester tester, String route) async {
      tester.view.physicalSize = const Size(1080, 3200);
      tester.view.devicePixelRatio = 2.75;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            ...await appOverrides(
              auth: FakeAuthRepository(user: _user),
              events: FakeEventRepository([
                testEvent(
                  id: 'e1',
                  title: 'Festival Kpz',
                  status: EventStatus.published,
                ),
              ]),
              badges: badges,
              sender: sender,
              shareFiles: (files, {text}) async =>
                  shared.addAll([for (final f in files) f.name]),
            ),
            badgePrinterProvider.overrideWithValue(printer),
          ],
          child: const TicketSurApp(),
        ),
      );
      await tester.pumpAndSettle();
      GoRouter.of(tester.element(find.byType(NavigationBar))).go(route);
      await tester.pumpAndSettle();
    }

    testWidgets('B1 → PDF CR80 des badges actifs, partagé', (tester) async {
      await open(tester, AppRoutes.badges('e1'));
      await tester.tap(find.byKey(const Key('badges-print')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('badge-print-sheet')), findsOneWidget);
      expect(find.text('2 badges actifs'), findsOneWidget);
      expect(find.byKey(const Key('badge-print-preview')), findsOneWidget);
      await tester.tap(find.byKey(const Key('badge-print-cr80')));
      await tester.pumpAndSettle();
      expect(find.textContaining('9 cartes par feuille A4'), findsOneWidget);
      await tester.tap(find.byKey(const Key('badge-print-generate')));
      await tester.pumpAndSettle();
      expect(printer.calls, ['pdf cr80 [b1, b2]']);
      expect(shared, ['Badges-CR80-2.pdf']);
      expect(find.byKey(const Key('badge-print-done')), findsOneWidget);
    });

    testWidgets('sélection multiple → PDF A6', (tester) async {
      await open(tester, AppRoutes.badges('e1'));
      await tester.longPress(find.byKey(const Key('badge-b1')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('badge-b2')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('badges-bulk-print')));
      await tester.pumpAndSettle();
      expect(find.text('2 badges actifs'), findsOneWidget);
      expect(find.textContaining('4 badges par feuille A4'), findsOneWidget);
      await tester.tap(find.byKey(const Key('badge-print-generate')));
      await tester.pumpAndSettle();
      expect(printer.calls, ['pdf a6 [b1, b2]']);
      expect(shared, ['Badges-A6-2.pdf']);
    });

    test('badges révoqués ignorés, ordre des numéros', () {
      final job = BadgePrintJob(
        event: testEvent(id: 'e1'),
        setup: const BadgeSetup(
          eventFrom: BadgeDay(2030, 6, 20),
          eventUntil: BadgeDay(2030, 6, 21),
        ),
        badges: [
          accessBadge(id: 'b9', number: 9),
          accessBadge(id: 'b3', number: 3, status: BadgeStatus.revoked),
          accessBadge(id: 'b2', number: 2),
        ],
      );
      expect([for (final b in job.active) b.id], ['b2', 'b9']);
    });

    testWidgets('B7 → image : WhatsApp au titulaire, partage sinon', (
      tester,
    ) async {
      await open(tester, AppRoutes.badge('e1', 'b1'));
      final print = find.byKey(const Key('badge-print'));
      await tester.ensureVisible(print);
      await tester.tap(print);
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('badge-print-image')));
      await tester.pumpAndSettle();
      expect(find.textContaining('Une image par badge'), findsOneWidget);
      await tester.tap(find.byKey(const Key('badge-send-b1-whatsapp')));
      await tester.pumpAndSettle();
      expect(printer.calls, ['image b1']);
      final request = sender.requests.single;
      expect(request.channel, DeliveryChannel.whatsapp);
      expect(request.holder.phone, '+22670112233');
      expect(request.text, contains('Festival Kpz'));
      expect(request.text, isNot(contains('TB1.')));
      expect(request.attachment?.mimeType, 'image/png');

      await tester.tap(find.byKey(const Key('badge-send-b1-share')));
      await tester.pumpAndSettle();
      expect(shared, ['Badge-${accessBadge().reference}.png']);
    });

    testWidgets('badge sans téléphone : partage seulement', (tester) async {
      await open(tester, AppRoutes.badge('e1', 'b2'));
      final print = find.byKey(const Key('badge-print'));
      await tester.ensureVisible(print);
      await tester.tap(print);
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('badge-print-image')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('badge-send-b2-whatsapp')), findsNothing);
      expect(find.byKey(const Key('badge-send-b2-share')), findsOneWidget);
    });

    testWidgets('photo introuvable : message, rien de partagé', (tester) async {
      printer.failure = const BadgePhotoUnavailable(2);
      await open(tester, AppRoutes.badges('e1'));
      await tester.tap(find.byKey(const Key('badges-print')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('badge-print-generate')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('badge-print-error')), findsOneWidget);
      expect(find.textContaining('badge n° 2'), findsOneWidget);
      expect(shared, isEmpty);
    });

    testWidgets('rendu réel : PDF et image avec les QR exportés', (
      tester,
    ) async {
      final repository = FakeBadgeRepository(
        categories: {
          'e1': [badgeCategory()],
        },
        badges: {
          'e1': [accessBadge(), accessBadge(id: 'b2', number: 2)],
        },
      );
      final job = BadgePrintJob(
        event: testEvent(id: 'e1', title: 'Festival Kpz'),
        setup: BadgeSetup(
          eventFrom: const BadgeDay(2030, 6, 20),
          eventUntil: const BadgeDay(2030, 6, 21),
          categories: [badgeCategory()],
        ),
        badges: repository.badgeLists['e1']!,
      );
      late BuildContext context;
      await tester.pumpApp(
        Builder(
          builder: (c) {
            context = c;
            return const SizedBox.shrink();
          },
        ),
      );
      final real = RenderedBadgePrinter(repository);
      final progress = <int>[];
      final pdf = await _drive(
        tester,
        real.pdf(
          context,
          job,
          format: BadgeFormat.a6,
          onProgress: (done, _) => progress.add(done),
        ),
      );
      final png = await _drive(
        tester,
        real.image(context, job, job.badges.first),
      );
      expect(repository.calls, ['exportQr 2', 'exportQr 1']);
      expect(progress, [1, 2]);
      expect(latin1.decode(pdf.sublist(0, 5)), '%PDF-');
      expect(_pages(pdf), 1);
      final decoded = img.decodePng(png)!;
      expect((decoded.width, decoded.height), (1080, 1920));
    });
  });
}
