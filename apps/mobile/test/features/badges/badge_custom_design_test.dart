import 'dart:async';
import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:image/image.dart' as img;
import 'package:material_ui/material_ui.dart';
import 'package:ticketsur/app/app.dart';
import 'package:ticketsur/app/routes.dart';
import 'package:ticketsur/features/auth/domain/auth_repository.dart';
import 'package:ticketsur/features/badges/application/badge_design_image.dart';
import 'package:ticketsur/features/badges/domain/badge.dart';
import 'package:ticketsur/features/badges/domain/badge_custom_design.dart';
import 'package:ticketsur/features/badges/presentation/artwork/badge_artwork.dart';
import 'package:ticketsur/features/badges/presentation/badge_print.dart';
import 'package:ticketsur/features/events/domain/event.dart';

import '../../helpers/app_harness.dart';
import '../../helpers/fake_auth_repository.dart';
import '../../helpers/fake_badge_repository.dart';
import '../../helpers/fake_event_repository.dart';
import '../../helpers/pump_app.dart';

/// « Mon design de badge » (B12, ADR 0070) : image importée, éléments
/// placés en proportions, rendu, enregistrement.
const _user = AuthUser(id: 'u1', email: 'chef@exemple.bf');

/// Image blanche (PNG) de [width] × [height] pixels.
Uint8List _png(int width, int height, {int shade = 255}) {
  final image = img.Image(width: width, height: height)
    ..clear(img.ColorRgb8(shade, shade, shade));
  return Uint8List.fromList(img.encodePng(image));
}

BadgeLuminance _uniform(double value) =>
    BadgeLuminance(2, 2, Float32List.fromList([value, value, value, value]));

BadgeArtData _data() => BadgeArtData(
  name: 'Awa Ouédraogo',
  job: 'Régie',
  company: 'Sono Plus',
  category: 'Staff',
  color: badgeColor('#006B5B'),
  validity: 'Du 12 au 14 déc.',
  number: 7,
  eventTitle: 'Festival Kpz',
  photoPlaceholder: true,
);

/// Contrôles du serveur (`private.badge_layout`), pour vérifier que l'app
/// n'envoie jamais une mise en page refusée.
void _expectServerAccepts(BadgeFormat format, BadgeLayout layout) {
  expect(
    layout.elements.keys,
    containsAll(BadgeElementKind.values.where((k) => k.required)),
  );
  for (final MapEntry(:key, :value) in layout.elements.entries) {
    final h = key == BadgeElementKind.qr
        ? value.w * layout.imageWidth / layout.imageHeight
        : value.h;
    expect(value.x, greaterThanOrEqualTo(0), reason: key.name);
    expect(value.y, greaterThanOrEqualTo(0), reason: key.name);
    expect(value.x + value.w, lessThanOrEqualTo(1.0001), reason: key.name);
    expect(value.y + h, lessThanOrEqualTo(1.0001), reason: key.name);
    if (key == BadgeElementKind.qr) {
      expect(value.w * format.widthMm, greaterThanOrEqualTo(29.99));
    }
    if (value.size case final size?) {
      expect(size, inInclusiveRange(badgeTextSizeMin, badgeTextSizeMax));
    }
  }
}

BadgeLayout _layout(
  BadgeFormat format, {
  int width = 1240,
  int height = 1748,
  String? path = 'org-test/abcdef0123.png',
}) => BadgeLayout(
  imagePath: path,
  imageWidth: width,
  imageHeight: height,
  elements: badgeDefaultLayout(format, width / height),
);

void main() {
  group('domaine', () {
    test('JSON : aller-retour, QR sans hauteur, réglages des textes', () {
      final a6 = _layout(BadgeFormat.a6);
      final elements = {
        ...a6.elements,
        BadgeElementKind.name: a6.elements[BadgeElementKind.name]!.copyWith(
          color: BadgeTextColor.white,
          align: BadgeTextAlign.start,
          size: () => 0.05,
        ),
        BadgeElementKind.photo: a6.elements[BadgeElementKind.photo]!.copyWith(
          shape: BadgePhotoShape.round,
        ),
      };
      final design = CustomBadgeDesign(
        a6: a6.withElements(elements),
        autoBand: false,
      );
      final json = design.toJson();
      expect(json['kind'], 'custom');
      expect(json['auto_band'], isFalse);
      expect(json.containsKey('cr80'), isFalse);
      final layout = json['a6']! as Map<String, Object?>;
      expect(layout['image_path'], 'org-test/abcdef0123.png');
      final saved = layout['elements']! as Map<String, Object?>;
      expect((saved['qr']! as Map).containsKey('h'), isFalse);
      expect(saved['name'], containsPair('color', 'white'));
      expect(saved['name'], containsPair('align', 'start'));
      expect(saved['name'], containsPair('size', 0.05));
      expect(saved['photo'], containsPair('shape', 'round'));
      expect((saved['validity']! as Map).containsKey('size'), isFalse);

      final back = CustomBadgeDesign.tryParse(json)!;
      expect(back.autoBand, isFalse);
      final name = back.a6.elements[BadgeElementKind.name]!;
      expect(
        (name.color, name.align, name.size),
        (BadgeTextColor.white, BadgeTextAlign.start, 0.05),
      );
      // Hauteur du QR recalculée : carré sur l'image.
      final qr = back.a6.elements[BadgeElementKind.qr]!;
      expect(qr.h, closeTo(qr.w * 1240 / 1748, 1e-6));
      expect(
        CustomBadgeDesign.tryParse({'kind': 'builtin', 'design': 3}),
        isNull,
      );
      expect(badgeDesignNumber(json), isNull);
    });

    test('format et résolution contrôlés comme le serveur', () {
      expect(badgeImageProblem(BadgeFormat.a6, 1240, 1748), isNull);
      expect(badgeImageProblem(BadgeFormat.a6, 1240, 1650), isNull);
      expect(
        badgeImageProblem(BadgeFormat.a6, 1000, 1000),
        BadgeImageProblem.format,
      );
      expect(
        badgeImageProblem(BadgeFormat.a6, 500, 705),
        BadgeImageProblem.resolution,
      );
      expect(badgeImageProblem(BadgeFormat.cr80, 638, 1011), isNull);
      expect(
        badgeImageProblem(BadgeFormat.cr80, 1240, 1748),
        BadgeImageProblem.format,
      );
      expect(
        badgeImageProblem(BadgeFormat.cr80, 300, 475),
        BadgeImageProblem.resolution,
      );
    });

    test('mises en page proposées acceptées par le serveur', () {
      for (final format in BadgeFormat.values) {
        final (w, h) = format == BadgeFormat.a6 ? (1240, 1748) : (638, 1011);
        // Places types, puis chaque élément ajouté.
        final all = BadgeLayout(
          imagePath: 'x/abcdefgh.png',
          imageWidth: w,
          imageHeight: h,
          elements: badgeDefaultLayout(
            format,
            w / h,
            kinds: BadgeElementKind.values.toSet(),
          ),
        );
        expect(all.elements, hasLength(BadgeElementKind.values.length));
        _expectServerAccepts(format, all);
        // Carte automatique depuis l'A6.
        _expectServerAccepts(
          BadgeFormat.cr80,
          automaticCardLayout(_layout(BadgeFormat.a6)),
        );
      }
      final standard = _layout(BadgeFormat.a6);
      expect(standard.elements.keys.toSet(), badgeDefaultElements);
    });

    test('QR dans la plus grande zone claire, sinon à sa place type', () {
      const aspect = 1240 / 1748;
      final placed = badgeDefaultLayout(
        BadgeFormat.a6,
        aspect,
        lightSquare: (x: 0.6, y: 0.55, side: 0.38),
      )[BadgeElementKind.qr]!;
      expect(placed.w, closeTo(0.3496, 1e-3));
      expect(placed.x, closeTo(0.6152, 1e-3));
      expect(placed.y, greaterThan(0.55));
      // Zone claire sur le nom et la fonction : place type.
      expect(
        badgeDefaultLayout(
          BadgeFormat.a6,
          aspect,
          lightSquare: (x: 0.3, y: 0.35, side: 0.5),
        )[BadgeElementKind.qr],
        badgeDefaultSlot(BadgeFormat.a6, BadgeElementKind.qr, aspect),
      );
      // Zone trop petite pour 3 cm : place type.
      final standard = badgeDefaultLayout(
        BadgeFormat.a6,
        aspect,
        lightSquare: (x: 0.05, y: 0.6, side: 0.2),
      )[BadgeElementKind.qr]!;
      expect(
        standard,
        badgeDefaultSlot(BadgeFormat.a6, BadgeElementKind.qr, aspect),
      );
    });

    test('éléments gardés dans l’image ; QR de 3 cm au moins', () {
      const aspect = 1240 / 1748;
      final qr = clampBadgeElement(
        BadgeFormat.a6,
        BadgeElementKind.qr,
        const BadgeElement(x: 0.9, y: 0.95, w: 0.1, h: 0),
        aspect,
      );
      expect(qr.w, closeTo(30 / 105, 1e-9));
      expect(qr.x + qr.w, lessThanOrEqualTo(1));
      expect(qr.y + qr.w * 1240 / 1748, lessThanOrEqualTo(1.0001));
      final text = clampBadgeElement(
        BadgeFormat.a6,
        BadgeElementKind.name,
        const BadgeElement(x: -0.2, y: 0.99, w: 0.5, h: 0.1, size: 0.5),
        aspect,
      );
      expect(text.x, 0);
      expect(text.y, closeTo(0.9, 1e-9));
      expect(text.size, 0.2);
    });

    test('adresses des images ajoutées aux designs importés', () {
      final custom = CustomBadgeDesign(
        a6: _layout(BadgeFormat.a6),
        cr80: _layout(
          BadgeFormat.cr80,
          width: 638,
          height: 1011,
          path: 'org-test/carte1234.jpg',
        ),
      ).toJson();
      final json = withBadgeDesignUrls({
        'design': custom,
        'categories': [
          {'id': 'c1', 'design': custom},
          {
            'id': 'c2',
            'design': {'kind': 'builtin', 'design': 2},
          },
          {'id': 'c3'},
        ],
      }, (path) => 'https://cdn.test/$path');
      final design = CustomBadgeDesign.tryParse(
        (json['design']! as Map).cast<String, Object?>(),
      )!;
      expect(design.a6.imageUrl, 'https://cdn.test/org-test/abcdef0123.png');
      expect(design.cr80!.imageUrl, 'https://cdn.test/org-test/carte1234.jpg');
      final categories = json['categories']! as List;
      expect(
        ((categories[0] as Map)['design'] as Map)['a6'],
        containsPair('image_url', 'https://cdn.test/org-test/abcdef0123.png'),
      );
      expect((categories[1] as Map)['design'], {
        'kind': 'builtin',
        'design': 2,
      });
      expect((categories[2] as Map)['design'], isNull);
    });

    test('couleur « Auto » : blanc sur fond sombre, Nuit sur fond clair', () {
      expect(badgeWhiteReadsBetter(0.02), isTrue);
      expect(badgeWhiteReadsBetter(0.8), isFalse);
      final rgba = Uint8List(4 * 4 * 4);
      for (var i = 0; i < 16; i++) {
        // Moitié gauche noire, moitié droite blanche.
        final v = i % 4 < 2 ? 0 : 255;
        rgba
          ..[i * 4] = v
          ..[i * 4 + 1] = v
          ..[i * 4 + 2] = v
          ..[i * 4 + 3] = 255;
      }
      final luminance = BadgeLuminance.fromRgba(rgba, 4, 4);
      expect(luminance.average(0, 0, 0.5, 1), closeTo(0, 1e-6));
      expect(luminance.average(0.5, 0, 0.5, 1), closeTo(1, 1e-6));
      expect(luminance.average(0.25, 0, 0.5, 1), closeTo(0.5, 1e-6));
    });
  });

  group('rendu', () {
    Color nameColor(WidgetTester tester) => tester
        .widget<Text>(find.byKey(const Key('badge-art-name')))
        .style!
        .color!;

    testWidgets('A6 : image, éléments à leur place, informations masquées', (
      tester,
    ) async {
      final bytes = _png(124, 175);
      final image = MemoryImage(bytes);
      rememberBadgeLuminance(image, _uniform(0.9));
      final layout = BadgeLayout(
        localBytes: bytes,
        imageWidth: 1240,
        imageHeight: 1748,
        elements: badgeDefaultLayout(
          BadgeFormat.a6,
          1240 / 1748,
          kinds: const {...badgeDefaultElements, BadgeElementKind.company},
        ),
      );
      await tester.pumpApp(
        BadgeArtwork(
          design: 1,
          custom: BadgeCustomArt(layout: layout, autoBand: true, image: image),
          format: BadgeFormat.a6,
          fields: badgeFieldsOf(const {'company': false}),
          data: _data(),
        ),
      );
      await tester.pump();
      expect(find.byKey(const Key('badge-art-custom')), findsOneWidget);
      expect(find.byKey(const Key('badge-art-band')), findsOneWidget);
      // Pas de sceau sur un design importé.
      expect(find.byKey(const Key('badge-art-seal')), findsNothing);
      // Société sur l'image mais masquée par « Informations affichées ».
      expect(find.byKey(const Key('badge-art-slot-company')), findsNothing);
      expect(find.byKey(const Key('badge-art-slot-job_title')), findsOneWidget);
      expect(find.text('Régie'), findsOneWidget);
      expect(find.text('STAFF'), findsOneWidget);
      expect(find.text('N° 7'), findsOneWidget);
      // Fond clair : texte en Nuit.
      expect(nameColor(tester), const Color(0xFF022445));
      // QR à sa place, carré, de 3 cm au moins.
      final origin = tester.getTopLeft(
        find.byKey(const Key('badge-art-custom')),
      );
      final qr = layout.elements[BadgeElementKind.qr]!;
      final rect = tester.getRect(find.byKey(const Key('badge-art-slot-qr')));
      expect(rect.left - origin.dx, closeTo(qr.x * 420, 0.01));
      expect(rect.top - origin.dy, closeTo(qr.y * 592, 0.01));
      expect(rect.width, rect.height);
      expect(rect.width, greaterThanOrEqualTo(120));
      expect(tester.takeException(), isNull);
    });

    testWidgets(
      'couleur « Auto » : blanc sur fond sombre, liseré sans mesure',
      (tester) async {
        final bytes = _png(124, 175, shade: 10);
        final image = MemoryImage(bytes);
        rememberBadgeLuminance(image, _uniform(0.01));
        final layout = _layout(BadgeFormat.a6);
        Widget badge(ImageProvider? image) => BadgeArtwork(
          design: 1,
          custom: BadgeCustomArt(layout: layout, autoBand: false, image: image),
          format: BadgeFormat.a6,
          data: _data(),
        );
        await tester.pumpApp(badge(image));
        await tester.pump();
        expect(nameColor(tester), const Color(0xFFFFFFFF));
        expect(find.byKey(const Key('badge-art-band')), findsNothing);
        // Image inconnue : Nuit avec un liseré blanc.
        await tester.pumpApp(badge(null));
        await tester.pump();
        final style = tester
            .widget<Text>(find.byKey(const Key('badge-art-name')))
            .style!;
        expect(style.color, const Color(0xFF022445));
        expect(style.shadows, isNotEmpty);
      },
    );

    testWidgets('carte sans image propre : image A6 recadrée', (tester) async {
      final design = CustomBadgeDesign(a6: _layout(BadgeFormat.a6));
      final art = badgeCustomArtOf(design, BadgeFormat.cr80);
      expect(art.cropped, isTrue);
      expect(art.layout.elements.keys.toSet(), badgeDefaultElements);
      await tester.pumpApp(
        BadgeArtwork(
          design: 1,
          custom: art,
          format: BadgeFormat.cr80,
          data: _data(),
        ),
      );
      await tester.pump();
      expect(find.byKey(const Key('badge-art-name')), findsOneWidget);
      final qr = tester.getRect(find.byKey(const Key('badge-art-slot-qr')));
      expect(qr.width, greaterThanOrEqualTo(30 * badgeUnitsPerMm - 0.01));
      expect(tester.takeException(), isNull);
      final own = badgeCustomArtOf(
        CustomBadgeDesign(
          a6: design.a6,
          cr80: _layout(BadgeFormat.cr80, width: 638, height: 1011),
        ),
        BadgeFormat.cr80,
      );
      expect(own.cropped, isFalse);
    });

    testWidgets('impression : image du design introuvable → refus', (
      tester,
    ) async {
      final repository = FakeBadgeRepository(
        categories: {
          'e1': [badgeCategory()],
        },
        badges: {
          'e1': [accessBadge()],
        },
      );
      final custom = CustomBadgeDesign(
        a6: BadgeLayout.tryParse({
          ..._layout(BadgeFormat.a6).toJson(),
          'image_url': 'https://designs.test/org-test/absent.png',
        })!,
      ).toJson();
      final job = BadgePrintJob(
        event: testEvent(id: 'e1', title: 'Festival Kpz'),
        setup: BadgeSetup(
          eventFrom: const BadgeDay(2030, 6, 20),
          eventUntil: const BadgeDay(2030, 6, 21),
          categories: [badgeCategory()],
          design: {
            ...custom,
            'a6': {
              ...custom['a6']! as Map<String, Object?>,
              'image_url': 'https://designs.test/org-test/absent.png',
            },
          },
        ),
        badges: repository.badgeLists['e1']!,
      );
      expect(badgeLookOf(job.setup, null).custom, isNotNull);
      late BuildContext context;
      await tester.pumpApp(
        Builder(
          builder: (c) {
            context = c;
            return const SizedBox.shrink();
          },
        ),
      );
      Object? error;
      var done = false;
      unawaited(
        RenderedBadgePrinter(repository)
            .pdf(context, job, format: BadgeFormat.a6)
            .then<void>(
              (_) => done = true,
              onError: (Object e) {
                error = e;
                done = true;
              },
            ),
      );
      for (var i = 0; i < 300 && !done; i++) {
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 20)),
        );
        await tester.pump();
      }
      expect(error, isA<BadgeDesignUnavailable>());
    });
  });

  group('écran B12', () {
    late FakeEventRepository events;
    late FakeBadgeRepository badges;
    late BadgeDesignImage Function() analysis;
    var pickerCalls = 0;
    final a6Bytes = _png(124, 175);

    BadgeDesignImage analyzed(
      int width,
      int height, {
      ({double x, double y, double side})? lightSquare,
      double luminance = 0.9,
    }) => (
      bytes: a6Bytes,
      mimeType: 'image/png',
      width: width,
      height: height,
      luminance: _uniform(luminance),
      lightSquare: lightSquare,
    );

    setUp(() {
      pickerCalls = 0;
      events = FakeEventRepository([
        testEvent(
          id: 'e1',
          title: 'Festival Kpz',
          status: EventStatus.published,
        ),
      ]);
      badges = FakeBadgeRepository(
        categories: {
          'e1': [badgeCategory()],
        },
      );
      analysis = () => analyzed(1240, 1748);
    });

    Future<void> pumpDesigns(WidgetTester tester) async {
      tester.view.physicalSize = const Size(1080, 3600);
      tester.view.devicePixelRatio = 2.75;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            ...await appOverrides(
              auth: FakeAuthRepository(user: _user),
              events: events,
              badges: badges,
            ),
            badgeDesignPickerProvider.overrideWithValue(() async {
              pickerCalls++;
              return CoverImage(bytes: a6Bytes, mimeType: 'image/png');
            }),
            badgeDesignAnalyzerProvider.overrideWithValue(
              (bytes, mimeType) async => analysis(),
            ),
          ],
          child: const TicketSurApp(),
        ),
      );
      await tester.pumpAndSettle();
      GoRouter.of(tester.element(find.byType(NavigationBar)))
          .go(AppRoutes.badgeDesign('e1'));
      await tester.pumpAndSettle();
    }

    Future<void> tapKey(WidgetTester tester, String key) async {
      final finder = find.byKey(Key(key));
      await tester.ensureVisible(finder);
      await tester.pumpAndSettle();
      await tester.tap(finder);
      await tester.pumpAndSettle();
    }

    Future<void> openEditor(WidgetTester tester) async {
      await tapKey(tester, 'badge-design-custom');
      expect(find.byKey(const Key('badge-custom')), findsOneWidget);
    }

    /// Le message de l'import couvre le bas de l'écran : attendre.
    Future<void> waitToast(WidgetTester tester) async {
      await tester.pump(const Duration(seconds: 6));
      await tester.pumpAndSettle();
    }

    Finder frame(String kind) => find.byKey(Key('badge-custom-element-$kind'));

    testWidgets('import, placement, réglages, enregistrement', (tester) async {
      analysis = () =>
          analyzed(1240, 1748, lightSquare: (x: 0.6, y: 0.55, side: 0.38));
      await pumpDesigns(tester);
      await openEditor(tester);
      expect(find.byKey(const Key('badge-custom-empty')), findsOneWidget);
      expect(find.byKey(const Key('badge-custom-save')), findsNothing);
      await tapKey(tester, 'badge-custom-pick');
      expect(pickerCalls, 1);
      expect(find.byKey(const Key('badge-custom-placed')), findsOneWidget);
      expect(
        find.text(
          'Image importée : le QR est placé dans la plus grande zone '
          'claire. Ajustez les éléments si besoin.',
        ),
        findsOneWidget,
      );
      await waitToast(tester);
      for (final kind in badgeDefaultElements) {
        expect(frame(kind.wireName), findsOneWidget, reason: kind.name);
      }
      expect(frame('company'), findsNothing);
      // QR dans la zone claire, à droite.
      final canvas = tester.getRect(
        find.byKey(const Key('badge-custom-canvas')),
      );
      expect(tester.getCenter(frame('qr')).dx, greaterThan(canvas.center.dx));

      // Nom et QR : toujours (puces bloquées) ; société ajoutée.
      final nameChip = tester.widget<FilterChip>(
        find.byKey(const Key('badge-custom-chip-name')),
      );
      expect((nameChip.selected, nameChip.onSelected), (true, null));
      await tapKey(tester, 'badge-custom-chip-company');
      expect(frame('company'), findsOneWidget);
      expect(find.text('Réglages : Société'), findsOneWidget);

      // Nom : blanc, à gauche, taille réglée.
      await tester.tap(frame('name'));
      await tester.pumpAndSettle();
      expect(find.text('Réglages : Nom'), findsOneWidget);
      await tapKey(tester, 'badge-custom-color-white');
      await tapKey(tester, 'badge-custom-align-start');
      await tapKey(tester, 'badge-custom-size-auto');
      expect(find.byKey(const Key('badge-custom-size')), findsOneWidget);

      // QR glissé vers le haut, puis agrandi par sa poignée.
      final before = tester.getRect(frame('qr'));
      final drag = await tester.startGesture(tester.getCenter(frame('qr')));
      for (var i = 0; i < 10; i++) {
        await drag.moveBy(const Offset(0, -10));
        await tester.pump();
      }
      await drag.up();
      await tester.pumpAndSettle();
      final moved = tester.getRect(frame('qr'));
      expect(moved.top, lessThan(before.top - 40));
      expect(find.text('Réglages : QR'), findsOneWidget);
      final handle = await tester.startGesture(
        tester.getCenter(find.byKey(const Key('badge-custom-handle'))),
      );
      for (var i = 0; i < 6; i++) {
        await handle.moveBy(const Offset(-8, -8));
        await tester.pump();
      }
      await handle.up();
      await tester.pumpAndSettle();
      // Plus petit que 3 cm : refusé, le QR garde sa taille minimale.
      final resized = tester.getRect(frame('qr'));
      expect(
        resized.width,
        greaterThanOrEqualTo(canvas.width * 30 / 105 - 0.5),
      );

      await tapKey(tester, 'badge-custom-band');
      await tapKey(tester, 'badge-custom-save');

      expect(badges.designUploads, [('org-test', 'image/png', a6Bytes.length)]);
      final saved = badges.designs.single;
      expect(saved.$2, isNull);
      final design = saved.$3!;
      expect(design['kind'], 'custom');
      expect(design['auto_band'], isFalse);
      expect(design.containsKey('cr80'), isFalse);
      final a6 = design['a6']! as Map<String, Object?>;
      expect(a6['image_path'], 'org-test/design1abcdef.png');
      expect((a6['image_width'], a6['image_height']), (1240, 1748));
      final elements = a6['elements']! as Map<String, Object?>;
      expect(elements.keys, containsAll(['name', 'qr', 'company']));
      expect(elements['name'], containsPair('color', 'white'));
      expect(elements['name'], containsPair('align', 'start'));
      expect((elements['name']! as Map)['size'], isA<double>());
      expect((elements['qr']! as Map)['y']! as num, lessThan(0.55));
      // Informations affichées de B11 enregistrées avec le design.
      expect(saved.$4, badgeFieldsOf(const {}));
      _expectServerAccepts(BadgeFormat.a6, BadgeLayout.tryParse(a6)!);

      // Retour sur B11 : « Mon design » choisi.
      expect(find.byKey(const Key('badge-custom')), findsNothing);
      expect(find.byKey(const Key('badge-design-saved')), findsOneWidget);
      expect(find.byKey(const Key('badge-design-custom-edit')), findsOneWidget);
      expect(find.byKey(const Key('badge-art-custom')), findsOneWidget);
    });

    testWidgets('images refusées : format, résolution, fichier illisible', (
      tester,
    ) async {
      await pumpDesigns(tester);
      await openEditor(tester);
      analysis = () => analyzed(1000, 1000);
      await tapKey(tester, 'badge-custom-pick');
      expect(find.byKey(const Key('badge-custom-error')), findsOneWidget);
      expect(find.textContaining('pas au format A6 vertical'), findsOneWidget);
      expect(find.byKey(const Key('badge-custom-empty')), findsOneWidget);
      await waitToast(tester);

      analysis = () => analyzed(500, 705);
      await tapKey(tester, 'badge-custom-pick');
      expect(find.textContaining('600 pixels de large'), findsOneWidget);
      await waitToast(tester);

      analysis = () => throw const FormatException('illisible');
      await tapKey(tester, 'badge-custom-pick');
      expect(find.textContaining('ne peut pas être lue'), findsOneWidget);
      expect(badges.designUploads, isEmpty);
      expect(badges.designs, isEmpty);
    });

    testWidgets('pack sans design importé : rien ne s’ouvre', (tester) async {
      badges.customDesign = false;
      await pumpDesigns(tester);
      await tapKey(tester, 'badge-design-custom');
      expect(
        find.byKey(const Key('badge-design-custom-locked')),
        findsOneWidget,
      );
      expect(find.byKey(const Key('badge-custom')), findsNothing);
      expect(pickerCalls, 0);
    });

    testWidgets('carte CR80 : automatique, puis image propre', (tester) async {
      await pumpDesigns(tester);
      await openEditor(tester);
      await tapKey(tester, 'badge-custom-pick');
      await waitToast(tester);
      // Un élément retiré de l'A6 l'est aussi de la carte.
      await tapKey(tester, 'badge-custom-chip-number');
      expect(frame('number'), findsNothing);

      await tapKey(tester, 'badge-custom-format-cr80');
      expect(find.byKey(const Key('badge-custom-cr80-auto')), findsOneWidget);
      expect(frame('name'), findsNothing);
      // Mauvais format pour une carte.
      await tapKey(tester, 'badge-custom-pick-cr80');
      expect(find.textContaining('carte verticale'), findsOneWidget);
      await waitToast(tester);

      analysis = () => analyzed(638, 1011);
      await tapKey(tester, 'badge-custom-pick-cr80');
      await waitToast(tester);
      expect(find.byKey(const Key('badge-custom-cr80-auto')), findsNothing);
      expect(frame('name'), findsOneWidget);
      expect(frame('number'), findsNothing);
      expect(find.byKey(const Key('badge-custom-cr80-reset')), findsOneWidget);

      await tapKey(tester, 'badge-custom-save');
      expect(badges.designUploads, hasLength(2));
      final design = badges.designs.single.$3!;
      final card = design['cr80']! as Map<String, Object?>;
      expect((card['image_width'], card['image_height']), (638, 1011));
      expect((card['elements']! as Map).containsKey('number'), isFalse);
      _expectServerAccepts(BadgeFormat.cr80, BadgeLayout.tryParse(card)!);
      final a6 = design['a6']! as Map<String, Object?>;
      expect((a6['elements']! as Map).containsKey('number'), isFalse);
    });

    testWidgets('design existant : quitter sans enregistrer, puis garder', (
      tester,
    ) async {
      badges.eventDesign = CustomBadgeDesign(a6: _layout(BadgeFormat.a6))
          .toJson();
      await pumpDesigns(tester);
      expect(
        tester
            .widget<Text>(find.byKey(const Key('badge-design-preview-hint')))
            .data,
        'Design importé : touchez « Modifier mon design » pour le changer.',
      );
      await tapKey(tester, 'badge-design-custom-edit');
      expect(find.byKey(const Key('badge-custom-empty')), findsNothing);
      expect(frame('qr'), findsOneWidget);
      await tapKey(tester, 'badge-custom-chip-logo');
      expect(frame('logo'), findsOneWidget);

      // Retour : confirmation, rien d'enregistré.
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('badge-custom-leave')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('badge-custom')), findsNothing);
      expect(badges.designs, isEmpty);

      // Sans changement d'image : aucun nouvel envoi.
      await tapKey(tester, 'badge-design-custom-edit');
      expect(frame('logo'), findsNothing);
      await tapKey(tester, 'badge-custom-save');
      expect(badges.designUploads, isEmpty);
      final a6 = badges.designs.single.$3!['a6']! as Map<String, Object?>;
      expect(a6['image_path'], 'org-test/abcdef0123.png');
    });
  });
}
