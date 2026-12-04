import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ticketsur/app/app.dart';
import 'package:ticketsur/features/auth/domain/auth_repository.dart';
import 'package:ticketsur/features/events/domain/event.dart';
import 'package:ticketsur/features/events/domain/event_setup.dart';
import 'package:ticketsur/features/organizations/domain/organization.dart';
import 'package:ticketsur/features/ticket_templates/application/template_providers.dart';
import 'package:ticketsur/features/ticket_templates/domain/ticket_template.dart';
import 'package:ticketsur/features/ticket_templates/presentation/ticket_artwork.dart';
import 'package:ticketsur/features/tickets/domain/ticket.dart';
import 'package:ticketsur/features/tickets/presentation/ticket_pdf.dart';

import '../../helpers/app_harness.dart';
import '../../helpers/fake_auth_repository.dart';
import '../../helpers/fake_event_repository.dart';
import '../../helpers/fake_event_setup_repository.dart';
import '../../helpers/fake_organization_repository.dart';
import '../../helpers/fake_ticket_repository.dart';
import '../../helpers/fake_ticket_template_repository.dart';
import '../../helpers/navigation.dart';
import '../../helpers/pump_app.dart';

/// Image réduite d'une seule luminance (0 noir, 255 blanc).
ImageLuma _flat(int value, {int width = 40, int height = 28}) => (
  values: Uint8List(width * height)..fillRange(0, width * height, value),
  width: width,
  height: height,
);

CustomTemplate _card({
  TicketFormat format = TicketFormat.cardLandscape,
  int width = 1748,
  int height = 1240,
  CustomInvitationStyle style = const CustomInvitationStyle(),
  QrPlacement? placement,
}) => CustomTemplate(
  width: width,
  height: height,
  imagePath: 'org/e1/Modele_carte.jpg',
  imageUrl: 'https://exemple.test/org/e1/Modele_carte.jpg',
  format: format,
  style: style,
  placement:
      placement ??
      const QrPlacement(
        qrX: 0.78,
        qrY: 0.68,
        qrSize: 0.26,
        refX: 0.86,
        refY: 0.55,
        holderX: 0.4,
        holderY: 0.6,
      ),
);

/// Design d'invitation importé (ADR 0074 et 0075) : proportions libres,
/// taille à l'impression (A6, A5, A4 ou bande), QR de 2,5 cm, nom de
/// l'invité et numéro écrits sur l'image.
void main() {
  setUpAll(() => initializeDateFormatting('fr'));

  group('domaine', () {
    test('proportions libres : orientation proposée, bande si allongée', () {
      expect(detectImportFormat(1748, 1240), TicketFormat.cardLandscape);
      expect(detectImportFormat(1240, 1748), TicketFormat.cardPortrait);
      // Carré, A5, photo 3:2, affiche allongée : toutes acceptées (ADR 0075).
      expect(detectImportFormat(1000, 1000), TicketFormat.cardLandscape);
      expect(detectImportFormat(1748, 2480), TicketFormat.cardPortrait);
      expect(detectImportFormat(1800, 1200), TicketFormat.cardLandscape);
      expect(detectImportFormat(800, 2400), TicketFormat.cardPortrait);
      // 2:1 et plus : bande, comme un ticket.
      expect(detectImportFormat(2400, 1000), TicketFormat.band);
      // Refusées : trop allongées, ou moins de 400 px sur le grand côté.
      expect(detectImportFormat(5000, 1000), isNull);
      expect(detectImportFormat(400, 2000), isNull);
      expect(detectImportFormat(390, 300), isNull);
      expect(detectImportFormat(400, 300), TicketFormat.cardLandscape);
      // Tailles proposées : A6, A5, A4, et bande si l'image est allongée.
      expect(importPrintOptions(1000, 1000), [
        (TicketFormat.cardLandscape, CardSize.a6),
        (TicketFormat.cardLandscape, CardSize.a5),
        (TicketFormat.cardLandscape, CardSize.a4),
      ]);
      expect(importPrintOptions(1800, 1200).last, (
        TicketFormat.band,
        CardSize.a6,
      ));
      expect(importPrintOptions(1240, 1748).first, (
        TicketFormat.cardPortrait,
        CardSize.a6,
      ));
      expect(importPrintOptions(390, 300), isEmpty);
    });

    test("taille à l'impression : image posée sans déformation", () {
      // Carré en A5 paysage (210 × 148) : 14,8 cm de côté.
      final square = cardPrintSizeMm(
        TicketFormat.cardLandscape,
        1,
        size: CardSize.a5,
      );
      expect(square.width, closeTo(148, 1e-9));
      expect(square.height, closeTo(148, 1e-9));
      // A5 portrait (1748 × 2480) en A5 : la page entière ou presque.
      final a5 = cardPrintSizeMm(
        TicketFormat.cardPortrait,
        1748 / 2480,
        size: CardSize.a5,
      );
      expect(a5.height, closeTo(148 * 2480 / 1748, 1e-6));
      expect(a5.width, closeTo(148, 1e-6));
      // A4 en hauteur : 29,7 cm.
      expect(
        cardPrintSizeMm(
          TicketFormat.cardPortrait,
          0.6,
          size: CardSize.a4,
        ).height,
        closeTo(297, 1e-9),
      );
      // Le QR minimal suit la taille : 2,5 cm.
      final a4 = _card(
        format: TicketFormat.cardPortrait,
        width: 1240,
        height: 2000,
      ).withPrint(TicketFormat.cardPortrait, CardSize.a4);
      expect(a4.minQrSize * 297, closeTo(25, 1e-6));
      // Une bande n'a pas de taille de carte.
      expect(
        _card().withPrint(TicketFormat.band, CardSize.a4).cardSize,
        CardSize.a6,
      );
    });

    test('design de ticket : QR de 35 % du petit côté (ADR 0076)', () {
      // Bande horizontale : 35 % de la hauteur, comme avant.
      expect(QrPlacement.minSizeFor(TicketFormat.band, 2.4), 0.35);
      // Carré : 35 % du côté ; en hauteur (1:2) : 35 % de la largeur.
      expect(QrPlacement.minSizeFor(TicketFormat.band, 1), 0.35);
      expect(
        QrPlacement.minSizeFor(TicketFormat.band, 0.5),
        closeTo(0.175, 1e-9),
      );
      // Le placement proposé reste dans l'image, au minimum ou plus.
      for (final (width, height) in [(800, 1600), (1200, 1200), (400, 1600)]) {
        final placement = defaultPlacement(width: width, height: height);
        final aspect = width / height;
        expect(
          placement.qrSize,
          greaterThanOrEqualTo(
            QrPlacement.minSizeFor(TicketFormat.band, aspect) - 1e-9,
          ),
        );
        expect(placement.qrX + placement.qrSize / aspect, lessThanOrEqualTo(1));
        expect(placement.qrY + placement.qrSize, lessThanOrEqualTo(1));
      }
    });

    test('feuilles : 4 cartes A6, 2 A5, 1 A4 par feuille', () {
      expect(
        cardSheetCount([
          for (var i = 0; i < 9; i++) _card(),
          for (var i = 0; i < 3; i++)
            _card().withPrint(TicketFormat.cardLandscape, CardSize.a5),
          _card().withPrint(TicketFormat.cardPortrait, CardSize.a4),
          const BuiltinTemplate(1),
        ]),
        // 9 A6 → 3, 3 A5 → 2, 1 A4 → 1 ; le ticket ne compte pas.
        6,
      );
    });

    test("QR minimal : 35 % d'une bande, 2,5 cm imprimé sur une carte", () {
      expect(_card(format: TicketFormat.band).minQrSize, QrPlacement.minSize);
      // Carte paysage (1748 × 1240, à 0,01 % de l'A6) : 25 / 105 mm.
      expect(_card().minQrSize, closeTo(25 / 105, 1e-4));
      // Carte portrait plus étroite que l'A6 : posée sur toute la hauteur.
      final portrait = _card(
        format: TicketFormat.cardPortrait,
        width: 1200,
        height: 1748,
      );
      expect(portrait.minQrSize, closeTo(25 / 148, 1e-9));
      final printed = cardPrintSizeMm(
        TicketFormat.cardPortrait,
        portrait.aspectRatio,
      );
      expect(printed.height, closeTo(148, 1e-9));
      expect(printed.width, lessThan(105));
      // Carte paysage plus large que l'A6 : posée sur toute la largeur.
      final wide = cardPrintSizeMm(TicketFormat.cardLandscape, 1.49);
      expect(wide.width, closeTo(148, 1e-9));
      expect(wide.height, lessThan(105));
      expect(
        QrPlacement.minSizeFor(TicketFormat.cardLandscape, 1.49) * wide.height,
        closeTo(25, 1e-9),
      );
      // Le placement est ramené au minimum du format.
      const tiny = QrPlacement(
        qrX: 0.5,
        qrY: 0.5,
        qrSize: 0.1,
        refX: 0.5,
        refY: 0.2,
      );
      expect(
        tiny.clamped(_card().aspectRatio, min: _card().minQrSize).qrSize,
        _card().minQrSize,
      );
    });

    test('JSON : format, couleurs et police ; design de ticket inchangé', () {
      String url(String path) => 'https://exemple.test/$path';
      final card = _card(
        style: const CustomInvitationStyle(
          holderInk: CustomInk.gold,
          holderFont: CustomFont.script,
          numberInk: CustomInk.autoWhite,
        ),
      );
      final json = templateToJson(card);
      expect(json['format'], 'a6_landscape');
      expect(json['holder_color'], 'gold');
      expect(json['holder_font'], 'script');
      expect(json['number_color'], 'auto_white');
      final back = templateFromJson(json, imageUrlOf: url)! as CustomTemplate;
      expect(back.format, TicketFormat.cardLandscape);
      expect(back.style, card.style);
      expect(back.invitation, isTrue);
      expect(back.format, TicketFormat.cardLandscape);
      // Design de ticket : ni format ni style dans le JSON.
      const ticket = CustomTemplate(
        width: 2400,
        height: 1000,
        imagePath: 'p.jpg',
        placement: QrPlacement(
          qrX: 0.78,
          qrY: 0.2,
          qrSize: 0.5,
          refX: 0.9,
          refY: 0.75,
        ),
      );
      final ticketJson = templateToJson(ticket);
      expect(ticketJson.containsKey('format'), isFalse);
      expect(ticketJson.containsKey('holder_color'), isFalse);
      final ticketBack =
          templateFromJson(ticketJson, imageUrlOf: url)! as CustomTemplate;
      expect(ticketBack.style, isNull);
      expect(ticketBack.format, TicketFormat.band);
    });

    test('« Auto » : Nuit sur un fond clair, blanc sur un fond sombre', () {
      final auto = _card();
      expect(
        withAutoInks(auto, _flat(240)).style,
        const CustomInvitationStyle(),
      );
      expect(
        withAutoInks(auto, _flat(20)).style,
        const CustomInvitationStyle(
          holderInk: CustomInk.autoWhite,
          numberInk: CustomInk.autoWhite,
        ),
      );
      // Une couleur choisie ne change pas.
      final gold = _card(
        style: const CustomInvitationStyle(holderInk: CustomInk.gold),
      );
      expect(withAutoInks(gold, _flat(20)).style!.holderInk, CustomInk.gold);
      // Sans luminance : couleurs enregistrées.
      expect(withAutoInks(auto, null), same(auto));
      // Zone d'une image moitié sombre (gauche), moitié claire (droite).
      final halves = Uint8List(40 * 28);
      for (var y = 0; y < 28; y++) {
        for (var x = 20; x < 40; x++) {
          halves[y * 40 + x] = 255;
        }
      }
      final luma = (values: halves, width: 40, height: 28);
      expect(lumaIn(luma, const Rect.fromLTWH(0, 0, 0.4, 1)), 0);
      expect(lumaIn(luma, const Rect.fromLTWH(0.6, 0, 0.4, 1)), 1);
    });

    test('textes : nom centré sous holderY, numéro sous refY', () {
      final card = _card(
        placement: const QrPlacement(
          qrX: 0.78,
          qrY: 0.68,
          qrSize: 0.26,
          refX: 0.6,
          refY: 0.55,
          holderX: 0.4,
          holderY: 0.6,
        ),
      );
      final texts = customInvitationTexts(card);
      final height = 1080 / card.aspectRatio;
      expect(texts.guest.rect.center.dx, closeTo(0.4 * 1080, 1e-6));
      expect(texts.guest.rect.top, closeTo(0.6 * height, 1e-6));
      expect(texts.guest.font, InvitationFont.serif);
      expect(texts.number.rect.center.dx, closeTo(0.6 * 1080, 1e-6));
      expect(texts.number.rect.top, closeTo(0.55 * height, 1e-6));
      expect(texts.reference.rect.top, texts.number.rect.bottom);
      // Sans numéro, la référence prend sa place.
      expect(
        customInvitationTexts(card, showNumber: false).reference.rect.top,
        texts.number.rect.top,
      );
      // Numéro et nom restent dans la carte, même collés au bord.
      expect(customInvitationTexts(_card()).number.rect.right, 1080);
      final edge = customInvitationTexts(
        _card(
          placement: const QrPlacement(
            qrX: 0.78,
            qrY: 0.68,
            qrSize: 0.26,
            refX: 0.86,
            refY: 0.55,
            holderX: 0.98,
            holderY: 0.6,
          ),
        ),
      ).guest.rect;
      expect(edge.right, lessThanOrEqualTo(1080));
    });

    test('placement proposé : QR au minimum du format, nom au milieu', () {
      for (final (width, height, format) in [
        (1748, 1240, TicketFormat.cardLandscape),
        (1240, 1748, TicketFormat.cardPortrait),
      ]) {
        final placement = defaultInvitationPlacement(
          width: width,
          height: height,
          format: format,
        );
        final min = QrPlacement.minSizeFor(format, width / height);
        expect(placement.qrSize, greaterThanOrEqualTo(min));
        expect(placement.holderPlaced, isTrue);
        expect(placement.qrY + placement.qrSize, lessThanOrEqualTo(1));
        expect(
          placement.qrX + placement.qrSize * height / width,
          lessThanOrEqualTo(1),
        );
      }
      final band = defaultInvitationPlacement(
        width: 2400,
        height: 1000,
        format: TicketFormat.band,
      );
      expect(band.qrSize, greaterThanOrEqualTo(QrPlacement.minSize));
      expect(band.holderPlaced, isTrue);
    });

    test('les cartes importées ne changent pas la planche des bandes', () {
      expect(ticketSheetShape([_card()]), builtinSheetShape);
      expect(_card().format.card, isTrue);
    });
  });

  group('dessin', () {
    testWidgets("textes sur l'image, sans bloc blanc", (tester) async {
      tester.view.physicalSize = const Size(1200, 2400);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      for (final card in [
        _card(),
        _card(format: TicketFormat.cardPortrait, width: 1240, height: 1748),
      ]) {
        await tester.pumpApp(
          SingleChildScrollView(
            child: TicketArtwork(
              art: TicketArt(event: testEvent(), organizationName: 'F'),
              template: card,
              categoryName: 'Invités',
              invitation: true,
              number: 42,
              reference: 'TS-AAAA-0042',
              token: fakeToken(42),
              holderName: 'Awa Ouédraogo',
            ),
          ),
        );
        expect(tester.takeException(), isNull);
        expect(find.text('Awa Ouédraogo'), findsOneWidget);
        expect(find.text('N° 000042'), findsOneWidget);
        expect(find.text('TS-AAAA-0042'), findsOneWidget);
        expect(find.byKey(const Key('artwork-qr')), findsOneWidget);
        expect(find.byType(CustomReferenceBlock), findsNothing);
        expect(find.byType(CustomHolderBlock), findsNothing);
        final size = tester.getSize(find.byType(TicketArtwork));
        expect(size.aspectRatio, closeTo(card.aspectRatio, 0.01));
      }
    });
  });

  group('PDF', () {
    final card = _card();
    final portrait = _card(
      format: TicketFormat.cardPortrait,
      width: 1200,
      height: 1748,
      placement: const QrPlacement(
        qrX: 0.1,
        qrY: 0.75,
        qrSize: 0.18,
        refX: 0.6,
        refY: 0.8,
        holderX: 0.5,
        holderY: 0.55,
      ),
    );
    final art = TicketArt(
      event: testEvent(title: 'Gala'),
      organizationName: 'F',
      templates: {'paysage': card, 'portrait': portrait},
      info: {
        for (var i = 1; i <= 6; i++)
          't$i': (categoryId: i.isOdd ? 'paysage' : 'portrait', number: i),
      },
    );

    TicketSecret secret(int i) => TicketSecret(
      ticketId: 't$i',
      reference: 'TS-AAAA-000$i',
      token: fakeToken(i),
      categoryName: 'Invités',
      holderName: 'Invité $i',
      isInvitation: true,
    );

    List<(double, double)> boxes(List<int> bytes) => [
      for (final box in RegExp(
        r'/MediaBox\s*\[\s*0\s+0\s+([\d.]+)\s+([\d.]+)\s*\]',
      ).allMatches(latin1.decode(bytes, allowInvalid: true)))
        (double.parse(box.group(1)!), double.parse(box.group(2)!)),
    ];

    test('une invitation seule : taille réelle, proportions gardées', () async {
      final bytes = await buildTicketsPdf(
        event: art.event,
        organizationName: 'F',
        art: art,
        tickets: [secret(1), secret(2)],
      );
      final pages = boxes(bytes);
      expect(pages, hasLength(2));
      const mm = 72 / 25.4;
      expect(pages[0].$1, closeTo(148 * mm, 0.5));
      expect(pages[0].$1 / pages[0].$2, closeTo(card.aspectRatio, 0.001));
      // Portrait plus étroit que l'A6 : 148 mm de haut.
      expect(pages[1].$2, closeTo(148 * mm, 0.5));
      expect(pages[1].$1 / pages[1].$2, closeTo(1200 / 1748, 0.001));
    });

    test('A5 : 2 par feuille ; A4 : 1 par feuille ; carré centré', () async {
      final sized = TicketArt(
        event: art.event,
        organizationName: 'F',
        templates: {
          'a5': portrait.withPrint(TicketFormat.cardPortrait, CardSize.a5),
          'a4': card.withPrint(TicketFormat.cardLandscape, CardSize.a4),
          'carre': const CustomTemplate(
            width: 1000,
            height: 1000,
            imagePath: 'org/e1/Modele_carre.jpg',
            format: TicketFormat.cardLandscape,
            style: CustomInvitationStyle(),
            placement: QrPlacement(
              qrX: 0.7,
              qrY: 0.7,
              qrSize: 0.25,
              refX: 0.5,
              refY: 0.9,
              holderX: 0.5,
              holderY: 0.5,
            ),
          ),
        },
        info: {
          for (var i = 1; i <= 3; i++) 't$i': (categoryId: 'a5', number: i),
          't4': (categoryId: 'a4', number: 4),
          't5': (categoryId: 'a4', number: 5),
          't6': (categoryId: 'carre', number: 6),
        },
      );
      final bytes = await buildTicketsSheetPdf(
        event: art.event,
        organizationName: 'F',
        art: sized,
        tickets: [for (var i = 1; i <= 6; i++) secret(i)],
      );
      final pages = boxes(bytes);
      // 3 A5 portrait → 2 feuilles A4 à l'horizontale ; 2 A4 → 2 feuilles ;
      // 1 carré en A6 → 1 feuille.
      expect(pages, hasLength(5));
      expect(pages[0].$1, greaterThan(pages[0].$2));
      expect(pages[1].$1, greaterThan(pages[1].$2));
      expect(pages[2].$1, greaterThan(pages[2].$2));
      // Une invitation A4 seule : 21 cm de haut (image un peu moins large
      // que l'A4), sans déformation.
      final single = boxes(
        await buildTicketsPdf(
          event: art.event,
          organizationName: 'F',
          art: sized,
          tickets: [secret(4), secret(6)],
        ),
      );
      const mm = 72 / 25.4;
      expect(single[0].$2, closeTo(210 * mm, 0.5));
      expect(single[0].$1 / single[0].$2, closeTo(1748 / 1240, 0.001));
      // Carré en A6 : 10,5 cm de côté.
      expect(single[1].$1, closeTo(105 * mm, 0.5));
      expect(single[1].$2, closeTo(105 * mm, 0.5));
    });

    test('planche : 4 cartes par feuille, chaque format à part', () async {
      final bytes = await buildTicketsSheetPdf(
        event: art.event,
        organizationName: 'F',
        art: art,
        fonts: await loadInvitationPdfFonts(),
        perPage: 3,
        tickets: [for (var i = 1; i <= 6; i++) secret(i)],
      );
      final pages = boxes(bytes);
      expect(pages, hasLength(2));
      // Paysage : A4 à l'horizontale ; portrait : A4 en hauteur.
      expect(pages[0].$1, greaterThan(pages[0].$2));
      expect(pages[1].$1, lessThan(pages[1].$2));
    });
  });

  group('écran', () {
    const user = AuthUser(id: 'u1', email: 'chef@exemple.bf');
    late FakeTicketTemplateRepository templates;

    Future<void> openEditor(
      WidgetTester tester, {
      required ({int width, int height}) image,
      Map<String, TicketTemplate> saved = const {},
      int luma = 230,
      String categoryId = 'inv',
    }) async {
      tester.view.physicalSize = const Size(1080, 4000);
      tester.view.devicePixelRatio = 2.75;
      addTearDown(tester.view.reset);
      final events = FakeEventRepository()
        ..events.add(
          testEvent(
            id: 'e1',
            status: EventStatus.published,
            kind: EventKind.wedding,
          ),
        );
      final setup = FakeEventSetupRepository(
        categories: const [
          TicketCategory(
            id: 'inv',
            eventId: 'e1',
            name: 'Invités',
            isInvitation: true,
          ),
          TicketCategory(id: 'std', eventId: 'e1', name: 'Standard'),
        ],
      );
      templates = FakeTicketTemplateRepository(templates: Map.of(saved));
      final bytes = Uint8List.fromList(const [1, 2, 3]);
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            ...await appOverrides(
              auth: FakeAuthRepository(user: user),
              organizations: FakeOrganizationRepository([
                Organization(
                  id: testOrganization.id,
                  name: testOrganization.name,
                  slug: testOrganization.slug,
                  role: MemberRole.owner,
                ),
              ]),
              events: events,
              setup: setup,
              templates: templates,
            ),
            templateImagePickerProvider.overrideWithValue(
              () async => (bytes: bytes, mimeType: 'image/jpeg'),
            ),
            templateImageAnalyzerProvider.overrideWithValue(
              (_) async => (
                width: image.width,
                height: image.height,
                lightSquare: null,
                sampleWidth: 40,
                sampleHeight: 28,
                luma: _flat(luma),
              ),
            ),
          ],
          child: const TicketSurApp(),
        ),
      );
      await tester.pumpAndSettle();
      await openEventsList(tester);
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('event-card-e1')));
      await tester.pumpAndSettle();
      final entry = find.byKey(const Key('categories-templates'));
      await tester.scrollUntilVisible(entry, 200);
      await tester.pumpAndSettle();
      await tester.tap(entry);
      await tester.pumpAndSettle();
      final category = find.byKey(Key('templates-category-$categoryId'));
      await tester.ensureVisible(category);
      await tester.pumpAndSettle();
      await tester.tap(category);
      await tester.pumpAndSettle();
    }

    Future<void> tapVisible(WidgetTester tester, Finder finder) async {
      final editor = find.byKey(const Key('template-editor'));
      if (finder.evaluate().isEmpty && editor.evaluate().isNotEmpty) {
        await tester.scrollUntilVisible(
          finder,
          300,
          scrollable: find
              .descendant(of: editor, matching: find.byType(Scrollable))
              .first,
        );
      }
      await tester.ensureVisible(finder);
      await tester.pumpAndSettle();
      await tester.tap(finder);
      await tester.pumpAndSettle();
    }

    testWidgets('importer une carte paysage : placer, styler, enregistrer', (
      tester,
    ) async {
      await openEditor(tester, image: (width: 1748, height: 1240), luma: 30);
      await tapVisible(tester, find.byKey(const Key('invitation-import')));
      // Taille proposée (A6), écran de placement ouvert.
      expect(find.byKey(const Key('placement')), findsOneWidget);
      expect(
        tester.widget<Text>(find.byKey(const Key('placement-format'))).data,
        'Carte imprimée à 14,8 × 10,5 cm, sans déformer votre image.',
      );
      expect(
        tester
            .widget<ChoiceChip>(find.byKey(const Key('placement-print-a6')))
            .selected,
        isTrue,
      );
      expect(find.byKey(const Key('placement-holder-free')), findsNothing);
      expect(find.byKey(const Key('placement-holder')), findsOneWidget);
      // Image sombre : « Auto » écrit le nom en blanc.
      expect(
        tester
            .widget<ChoiceChip>(
              find.byKey(const Key('placement-holder-color-auto')),
            )
            .selected,
        isTrue,
      );
      // Curseur au minimum : 2,5 cm à l'impression.
      final slider = find.byKey(const Key('placement-qr-size'));
      await tester.ensureVisible(slider);
      await tester.pumpAndSettle();
      await tester.drag(slider, const Offset(-2000, 0));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('placement-min-message')), findsOneWidget);
      expect(
        tester.widget<Text>(find.byKey(const Key('placement-qr-cm'))).data,
        'QR imprimé : 2,5 cm',
      );
      for (final key in [
        'placement-holder-font-script',
        'placement-holder-color-gold',
        'placement-number-color-white',
      ]) {
        final chip = find.byKey(Key(key));
        await tester.ensureVisible(chip);
        await tester.pumpAndSettle();
        await tester.tap(chip);
        await tester.pumpAndSettle();
      }
      await tester.tap(find.byKey(const Key('placement-done')));
      await tester.pumpAndSettle();
      expect(
        tester
            .widget<Text>(find.byKey(const Key('invitation-custom-chosen')))
            .data,
        'Mon design · A6 paysage',
      );
      await tapVisible(tester, find.byKey(const Key('template-save')));
      expect(templates.calls, ['upload', 'save inv custom a6_landscape']);
      final saved = templates.templates['inv']! as CustomTemplate;
      expect(
        saved.style,
        const CustomInvitationStyle(
          holderInk: CustomInk.gold,
          holderFont: CustomFont.script,
          numberInk: CustomInk.white,
        ),
      );
      expect(saved.placement.qrSize, closeTo(25 / 105, 1e-4));
      expect(saved.placement.holderPlaced, isTrue);
      expect(
        tester.widget<Text>(find.byKey(const Key('templates-label-inv'))).data,
        "Design d'invitation importé · A6 paysage",
      );
      expect(tester.takeException(), isNull);
    });

    testWidgets('image refusée : message, rien de choisi', (tester) async {
      await openEditor(tester, image: (width: 390, height: 300));
      await tapVisible(tester, find.byKey(const Key('invitation-import')));
      expect(find.byKey(const Key('invitation-import-error')), findsOneWidget);
      expect(find.byKey(const Key('placement')), findsNothing);
      expect(find.byKey(const Key('invitation-custom-chosen')), findsNothing);
    });

    testWidgets('design importé enregistré : ouvert sur les modèles', (
      tester,
    ) async {
      await openEditor(
        tester,
        image: (width: 1240, height: 1748),
        saved: {
          'inv': _card(
            format: TicketFormat.cardPortrait,
            width: 1240,
            height: 1748,
          ),
        },
      );
      expect(find.byKey(const Key('template-invitation-1')), findsOneWidget);
      expect(
        tester
            .widget<Text>(find.byKey(const Key('invitation-custom-chosen')))
            .data,
        'Mon design · A6 portrait',
      );
      await tapVisible(
        tester,
        find.byKey(const Key('invitation-custom-adjust')),
      );
      expect(
        tester.widget<Text>(find.byKey(const Key('placement-format'))).data,
        'Carte imprimée à 10,5 × 14,8 cm, sans déformer votre image.',
      );
      expect(tester.takeException(), isNull);
    });

    testWidgets('image carrée en A5 : QR adapté, avertissement de netteté', (
      tester,
    ) async {
      await openEditor(tester, image: (width: 600, height: 600));
      await tapVisible(tester, find.byKey(const Key('invitation-import')));
      // A6 : 10,5 cm de côté ; 600 px → 145 points par pouce : avertissement.
      expect(
        tester.widget<Text>(find.byKey(const Key('placement-format'))).data,
        'Carte imprimée à 10,5 × 10,5 cm, sans déformer votre image.',
      );
      expect(
        find.byKey(const Key('placement-resolution-warning')),
        findsOneWidget,
      );
      // Pas de bande pour une image carrée.
      expect(find.byKey(const Key('placement-print-band')), findsNothing);
      final a5 = find.byKey(const Key('placement-print-a5'));
      await tester.ensureVisible(a5);
      await tester.pumpAndSettle();
      await tester.tap(a5);
      await tester.pumpAndSettle();
      expect(
        tester.widget<Text>(find.byKey(const Key('placement-format'))).data,
        'Carte imprimée à 14,8 × 14,8 cm, sans déformer votre image.',
      );
      // Curseur au minimum : 2,5 cm à cette taille.
      final slider = find.byKey(const Key('placement-qr-size'));
      await tester.ensureVisible(slider);
      await tester.pumpAndSettle();
      await tester.drag(slider, const Offset(-2000, 0));
      await tester.pumpAndSettle();
      expect(
        tester.widget<Text>(find.byKey(const Key('placement-qr-cm'))).data,
        'QR imprimé : 2,5 cm',
      );
      // Retour en A6 : le QR regrandit jusqu'au minimum de 2,5 cm.
      final a6 = find.byKey(const Key('placement-print-a6'));
      await tester.ensureVisible(a6);
      await tester.pumpAndSettle();
      await tester.tap(a6);
      await tester.pumpAndSettle();
      final a4 = find.byKey(const Key('placement-print-a4'));
      await tester.ensureVisible(a4);
      await tester.pumpAndSettle();
      await tester.tap(a4);
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('placement-done')));
      await tester.pumpAndSettle();
      expect(
        tester
            .widget<Text>(find.byKey(const Key('invitation-custom-chosen')))
            .data,
        'Mon design · A4 paysage',
      );
      await tapVisible(tester, find.byKey(const Key('template-save')));
      final saved = templates.templates['inv']! as CustomTemplate;
      expect(saved.cardSize, CardSize.a4);
      expect(saved.format, TicketFormat.cardLandscape);
      // QR au moins 2,5 cm sur 21 cm de haut.
      expect(saved.placement.qrSize * 210, greaterThanOrEqualTo(25 - 1e-6));
      expect(tester.takeException(), isNull);
    });

    testWidgets('invitation sur un thème de ticket : import libre aussi', (
      tester,
    ) async {
      // Catégorie d'invitations ouverte sur les thèmes (thème enregistré) :
      // « Importer un design » ne demande plus une bande de 2,4 × 1.
      await openEditor(
        tester,
        image: (width: 1000, height: 1000),
        saved: {'inv': const BuiltinTemplate(4)},
      );
      expect(find.byKey(const Key('template-theme-4')), findsOneWidget);
      await tapVisible(tester, find.byKey(const Key('template-import')));
      expect(find.byKey(const Key('template-import-error')), findsNothing);
      expect(find.byKey(const Key('placement-print-a5')), findsOneWidget);
      await tester.tap(find.byKey(const Key('placement-done')));
      await tester.pumpAndSettle();
      expect(
        tester
            .widget<Text>(find.byKey(const Key('invitation-custom-chosen')))
            .data,
        'Mon design · A6 paysage',
      );
      // Le message « Taille proposée » couvre le bas de l'écran un moment.
      await tester.pump(const Duration(seconds: 6));
      await tapVisible(tester, find.byKey(const Key('template-save')));
      expect(templates.calls, ['upload', 'save inv custom a6_landscape']);
    });

    testWidgets('design de ticket carré ou en hauteur accepté', (tester) async {
      await openEditor(
        tester,
        image: (width: 800, height: 1600),
        categoryId: 'std',
      );
      await tapVisible(tester, find.byKey(const Key('template-import')));
      expect(find.byKey(const Key('template-import-error')), findsNothing);
      expect(find.byKey(const Key('placement')), findsOneWidget);
      // Pas de taille à l'impression pour un ticket (2 à 8 par feuille).
      expect(find.byKey(const Key('placement-print-a6')), findsNothing);
      final slider = find.byKey(const Key('placement-qr-size'));
      await tester.ensureVisible(slider);
      await tester.pumpAndSettle();
      await tester.drag(slider, const Offset(-2000, 0));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('placement-min-message')), findsOneWidget);
      await tester.tap(find.byKey(const Key('placement-done')));
      await tester.pumpAndSettle();
      await tapVisible(tester, find.byKey(const Key('template-save')));
      expect(templates.calls, ['upload', 'save std custom']);
      final saved = templates.templates['std']! as CustomTemplate;
      // 35 % de la largeur : 0,175 de la hauteur.
      expect(saved.placement.qrSize, closeTo(0.175, 1e-9));
      expect(saved.format, TicketFormat.band);
      expect(tester.takeException(), isNull);
    });
  });
}
