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

/// Design d'invitation importé (ADR 0074) : format détecté, QR de 2,5 cm,
/// nom de l'invité et numéro écrits sur l'image.
void main() {
  setUpAll(() => initializeDateFormatting('fr'));

  group('domaine', () {
    test("format détecté d'après les proportions, à 6 % près", () {
      expect(detectImportFormat(1748, 1240), TicketFormat.cardLandscape);
      expect(detectImportFormat(1240, 1748), TicketFormat.cardPortrait);
      // 1,41 × 1,06 = 1,494 : encore une carte ; 1,52 : une bande.
      expect(detectImportFormat(1494, 1000), TicketFormat.cardLandscape);
      expect(detectImportFormat(1200, 1748), TicketFormat.cardPortrait);
      expect(detectImportFormat(2400, 1000), TicketFormat.band);
      expect(detectImportFormat(1520, 1000), TicketFormat.band);
      // Ni carte ni bande.
      expect(detectImportFormat(1000, 1000), isNull);
      expect(detectImportFormat(1000, 1240), isNull);
      expect(detectImportFormat(5000, 1000), isNull);
      // Carte de moins de 600 px sur le grand côté.
      expect(detectImportFormat(590, 419), isNull);
      expect(detectImportFormat(600, 426), TicketFormat.cardLandscape);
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
      final category = find.byKey(const Key('templates-category-inv'));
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
      // Format détecté, écran de placement ouvert.
      expect(find.byKey(const Key('placement')), findsOneWidget);
      expect(
        tester.widget<Text>(find.byKey(const Key('placement-format'))).data,
        'Format détecté : Carte paysage',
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
        'Mon design · Carte paysage',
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
        "Design d'invitation importé · Carte paysage",
      );
      expect(tester.takeException(), isNull);
    });

    testWidgets('format non reconnu : message, rien de choisi', (tester) async {
      await openEditor(tester, image: (width: 1000, height: 1000));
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
        'Mon design · Carte portrait',
      );
      await tapVisible(
        tester,
        find.byKey(const Key('invitation-custom-adjust')),
      );
      expect(
        tester.widget<Text>(find.byKey(const Key('placement-format'))).data,
        'Format détecté : Carte portrait',
      );
      expect(tester.takeException(), isNull);
    });
  });
}
