import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ticketsur/app/app.dart';
import 'package:ticketsur/features/auth/domain/auth_repository.dart';
import 'package:ticketsur/features/events/domain/event.dart';
import 'package:ticketsur/features/events/domain/event_setup.dart';
import 'package:ticketsur/features/organizations/domain/organization.dart';
import 'package:ticketsur/features/ticket_templates/domain/ticket_template.dart';
import 'package:ticketsur/features/ticket_templates/presentation/ticket_artwork.dart';
import 'package:ticketsur/features/tickets/domain/ticket.dart';
import 'package:ticketsur/features/tickets/presentation/print_sheet.dart';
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

/// Modèles d'invitation (ADR 0073) : 8 modèles, 3 formats, impression des
/// cartes A6 à 4 par feuille.
void main() {
  setUpAll(() => initializeDateFormatting('fr'));

  group('domaine', () {
    test('formats : bande 1080 × 450, cartes A6 aux proportions exactes', () {
      expect(TicketFormat.band.size, const Size(1080, 450));
      expect(
        TicketFormat.cardLandscape.size.aspectRatio,
        closeTo(148 / 105, 1e-9),
      );
      expect(
        TicketFormat.cardPortrait.size.aspectRatio,
        closeTo(105 / 148, 1e-9),
      );
      expect(TicketFormat.fromWire('a6_portrait'), TicketFormat.cardPortrait);
      expect(TicketFormat.fromWire('inconnu'), TicketFormat.band);
      expect(const BuiltinTemplate(3).format, TicketFormat.band);
      expect(const InvitationTemplate(2).format, TicketFormat.cardLandscape);
    });

    test('JSON : aller-retour, modèle inconnu refusé', () {
      String url(String path) => path;
      for (final format in TicketFormat.values) {
        final template = InvitationTemplate(4, format: format);
        final json = templateToJson(template);
        expect(json, {
          'kind': 'invitation',
          'invitation_design': 4,
          'format': format.wireName,
        });
        expect(templateFromJson(json, imageUrlOf: url), template);
      }
      expect(
        templateFromJson({
          'kind': 'invitation',
          'invitation_design': 9,
        }, imageUrlOf: url),
        isNull,
      );
      expect(
        templateFromJson({
          'kind': 'invitation',
          'invitation_design': 7,
        }, imageUrlOf: url),
        const InvitationTemplate(7, format: TicketFormat.band),
      );
    });

    test('QR des cartes : au moins 2,5 cm, dans la zone de sécurité', () {
      for (var design = 1; design <= InvitationTemplate.count; design++) {
        for (final format in TicketFormat.values) {
          final template = InvitationTemplate(design, format: format);
          final layout = InvitationLayout.of(template);
          final geometry = TicketGeometry.of(template);
          expect(geometry.size, format.size);
          expect(geometry.qr, layout.qr);
          expect(layout.qr.width, layout.qr.height);
          // Bords compris.
          final bounds = (Offset.zero & format.size).inflate(0.01);
          for (final rect in [
            layout.qr,
            layout.qrCard,
            layout.number.rect,
            layout.reference.rect,
            layout.guestLabel.rect,
            layout.guestName.rect,
          ]) {
            expect(bounds.contains(rect.topLeft), isTrue);
            expect(bounds.contains(rect.bottomRight), isTrue);
          }
          // Le QR est posé sur sa carte blanche.
          expect(layout.qrCard.contains(layout.qr.center), isTrue);
          if (format.cardWidthMm case final widthMm?) {
            final mmPerUnit = widthMm / format.width;
            expect(layout.qr.width * mmPerUnit, greaterThanOrEqualTo(25));
            // 5 mm de marge autour de la carte du QR.
            final safety = 5 / mmPerUnit;
            expect(
              bounds.deflate(safety).contains(layout.qrCard.topLeft),
              isTrue,
            );
            expect(
              bounds.deflate(safety).contains(layout.qrCard.bottomRight),
              isTrue,
            );
          } else {
            expect(layout.qr, TicketGeometry.of(const BuiltinTemplate(1)).qr);
          }
          // Le nom de l'invité ne passe jamais sous la carte du QR.
          expect(layout.guestName.rect.overlaps(layout.qrCard), isFalse);
        }
      }
    });

    test('les cartes ne changent pas la planche des bandes', () {
      final shape = ticketSheetShape(const [
        InvitationTemplate(1),
        InvitationTemplate(2, format: TicketFormat.cardPortrait),
      ]);
      expect(shape, builtinSheetShape);
      expect(
        ticketSheetShape(const [
          InvitationTemplate(3, format: TicketFormat.band),
        ]).aspectRatio,
        closeTo(builtinTicketAspect, 1e-9),
      );
    });
  });

  group('dessin', () {
    final art = TicketArt(
      event: testEvent(title: 'Mariage de Salif et Aïcha', city: 'Bobo'),
      organizationName: 'Studio Lumière',
    );

    Future<void> pumpArtwork(
      WidgetTester tester,
      InvitationTemplate template, {
      String? holder = 'Awa Ouédraogo',
      TicketDisplay? display,
      bool background = false,
    }) async {
      tester.view.physicalSize = const Size(1200, 2400);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpApp(
        SingleChildScrollView(
          child: TicketArtwork(
            art: art,
            template: template,
            categoryName: 'Invités',
            invitation: true,
            number: 42,
            reference: 'TS-AAAA-0042',
            token: fakeToken(42),
            holderName: holder,
            display: display,
            background: background,
          ),
        ),
      );
    }

    testWidgets('8 modèles × 3 formats : invité, numéro, référence, QR', (
      tester,
    ) async {
      for (var design = 1; design <= InvitationTemplate.count; design++) {
        for (final format in TicketFormat.values) {
          await pumpArtwork(tester, InvitationTemplate(design, format: format));
          expect(tester.takeException(), isNull, reason: '$design $format');
          expect(find.text('Awa Ouédraogo'), findsOneWidget);
          expect(find.text("À l'attention de"), findsOneWidget);
          expect(find.text('N° 000042'), findsOneWidget);
          expect(find.text('TS-AAAA-0042'), findsOneWidget);
          expect(find.byKey(const Key('artwork-qr')), findsOneWidget);
          expect(find.byKey(const Key('artwork-invitation')), findsOneWidget);
          expect(find.byKey(const Key('artwork-title')), findsOneWidget);
          // Officiel : formule propre au modèle.
          expect(
            find.textContaining(
              design == 7
                  ? "Studio Lumière a l'honneur de vous convier à"
                  : 'Studio Lumière a le plaisir de vous inviter au',
            ),
            findsOneWidget,
          );
          final size = tester.getSize(find.byType(TicketArtwork));
          expect(size.aspectRatio, closeTo(format.size.aspectRatio, 0.01));
        }
      }
    });

    testWidgets("sans nom d'invité : ni nom ni « À l'attention de »", (
      tester,
    ) async {
      await pumpArtwork(
        tester,
        const InvitationTemplate(2, format: TicketFormat.cardPortrait),
        holder: null,
      );
      expect(find.text("À l'attention de"), findsNothing);
      expect(find.byKey(const Key('artwork-holder')), findsNothing);
      expect(tester.takeException(), isNull);
    });

    testWidgets('informations masquées : mention, numéro, invité', (
      tester,
    ) async {
      final fields = const TicketFields()
          .withValue(TicketField.invitationMention, shown: false)
          .withValue(TicketField.number, shown: false)
          .withValue(TicketField.holder, shown: false)
          .withValue(TicketField.categoryName, shown: false);
      for (final design in [4, 7]) {
        await pumpArtwork(
          tester,
          InvitationTemplate(design),
          display: TicketDisplay(fields: fields, invitation: true),
        );
        expect(find.byKey(const Key('artwork-invitation')), findsNothing);
        expect(find.byKey(const Key('artwork-number')), findsNothing);
        expect(find.byKey(const Key('artwork-holder')), findsNothing);
        expect(find.byKey(const Key('artwork-category')), findsNothing);
        expect(find.byKey(const Key('artwork-reference')), findsOneWidget);
        expect(tester.takeException(), isNull);
      }
    });

    testWidgets('fond seul (PDF) : ni QR, ni numéro, ni invité', (
      tester,
    ) async {
      await pumpArtwork(tester, const InvitationTemplate(5), background: true);
      expect(find.byKey(const Key('artwork-qr')), findsNothing);
      expect(find.byKey(const Key('artwork-number')), findsNothing);
      expect(find.byKey(const Key('artwork-holder')), findsNothing);
      expect(find.byKey(const Key('artwork-title')), findsOneWidget);
    });
  });

  group('PDF', () {
    final art = TicketArt(
      event: testEvent(title: 'Gala'),
      organizationName: 'F',
      templates: const {
        'paysage': InvitationTemplate(1),
        'portrait': InvitationTemplate(6, format: TicketFormat.cardPortrait),
        'bande': InvitationTemplate(2, format: TicketFormat.band),
      },
      info: {
        for (var i = 1; i <= 12; i++)
          't$i': (
            categoryId: switch (i % 3) {
              0 => 'paysage',
              1 => 'portrait',
              _ => 'bande',
            },
            number: i,
          ),
      },
    );

    TicketSecret secret(int i) => TicketSecret(
      ticketId: 't$i',
      reference: 'TS-AAAA-00${i.toString().padLeft(2, '0')}',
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

    test('une page par invitation : carte A6 à taille réelle', () async {
      final bytes = await buildTicketsPdf(
        event: art.event,
        organizationName: 'F',
        art: art,
        tickets: [secret(3), secret(1), secret(2)],
      );
      final pages = boxes(bytes);
      expect(pages, hasLength(3));
      // 148 × 105 mm, 105 × 148 mm, puis une bande de 18 cm.
      expect(pages[0].$1, closeTo(148 * 72 / 25.4, 0.1));
      expect(pages[0].$2, closeTo(105 * 72 / 25.4, 0.1));
      expect(pages[1].$1, closeTo(105 * 72 / 25.4, 0.1));
      expect(pages[1].$2, closeTo(148 * 72 / 25.4, 0.1));
      expect(pages[2].$1 / pages[2].$2, closeTo(1080 / 450, 0.01));
    });

    test('planche : 4 cartes par feuille, chaque format à part', () async {
      final fonts = await loadInvitationPdfFonts();
      expect(fonts, isNotNull);
      final bytes = await buildTicketsSheetPdf(
        event: art.event,
        organizationName: 'F',
        art: art,
        fonts: fonts,
        perPage: 3,
        tickets: [for (var i = 1; i <= 12; i++) secret(i)],
      );
      final pages = boxes(bytes);
      // Ordre de la sélection : portrait (t1), bandes (t2), paysage (t3).
      // 4 portraits sur 1 feuille A4 en hauteur, 4 bandes sur 2 feuilles
      // (3 par feuille), 4 paysages sur 1 feuille A4 à l'horizontale.
      expect(pages, hasLength(4));
      expect(pages[0].$1, closeTo(595.28, 0.1));
      expect(pages[0].$2, closeTo(841.89, 0.1));
      expect(pages[1].$1, closeTo(595.28, 0.1));
      expect(pages[2].$1, closeTo(595.28, 0.1));
      expect(pages[3].$1, closeTo(841.89, 0.1));
      expect(pages[3].$2, closeTo(595.28, 0.1));
      // Polices des invitations intégrées au document.
      final text = latin1.decode(bytes, allowInvalid: true);
      expect(text, contains('PlayfairDisplay'));
    });

    test('9 cartes : 3 feuilles', () async {
      final only = TicketArt(
        event: art.event,
        organizationName: 'F',
        templates: const {'c': InvitationTemplate(8)},
        info: {
          for (var i = 1; i <= 9; i++) 't$i': (categoryId: 'c', number: i),
        },
      );
      final bytes = await buildTicketsSheetPdf(
        event: art.event,
        organizationName: 'F',
        art: only,
        tickets: [for (var i = 1; i <= 9; i++) secret(i)],
      );
      expect(boxes(bytes), hasLength(3));
    });
  });

  group('impression', () {
    testWidgets('seulement des cartes : 4 par feuille, sans choix', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(1080, 2400);
      tester.view.devicePixelRatio = 2.75;
      addTearDown(tester.view.reset);
      await tester.pumpApp(
        const Scaffold(body: PrintSheet(count: 9, cards: 9)),
      );
      expect(find.byKey(const Key('print-cards-only')), findsOneWidget);
      expect(
        find.text(
          "9 cartes d'invitation : 4 par feuille A4, à taille réelle (A6), "
          'sur 3 feuilles.',
        ),
        findsOneWidget,
      );
      expect(find.byKey(const Key('print-per-page')), findsNothing);
      await tester.tap(find.byKey(const Key('print-generate')));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    });

    testWidgets('tickets et cartes : les cartes à part', (tester) async {
      tester.view.physicalSize = const Size(1080, 2400);
      tester.view.devicePixelRatio = 2.75;
      addTearDown(tester.view.reset);
      await tester.pumpApp(
        const Scaffold(body: PrintSheet(count: 8, cards: 2)),
      );
      expect(find.byKey(const Key('print-per-page')), findsOneWidget);
      expect(find.byKey(const Key('print-cards-apart')), findsOneWidget);
      // 6 bandes à 3 par feuille + 2 cartes sur 1 feuille.
      expect(find.text('3 feuilles'), findsOneWidget);
    });
  });

  group('écran', () {
    const user = AuthUser(id: 'u1', email: 'chef@exemple.bf');
    late FakeEventRepository events;
    late FakeEventSetupRepository setup;
    late FakeTicketTemplateRepository templates;

    setUp(() {
      events = FakeEventRepository();
      setup = FakeEventSetupRepository(
        categories: const [
          TicketCategory(
            id: 'inv',
            eventId: 'e1',
            name: 'Invités',
            isInvitation: true,
          ),
          TicketCategory(
            id: 'inv2',
            eventId: 'e1',
            name: 'Presse',
            isInvitation: true,
          ),
          TicketCategory(id: 'std', eventId: 'e1', name: 'Standard'),
        ],
      );
      templates = FakeTicketTemplateRepository();
    });

    Future<void> openEditor(WidgetTester tester, String categoryId) async {
      tester.view.physicalSize = const Size(1080, 4000);
      tester.view.devicePixelRatio = 2.75;
      addTearDown(tester.view.reset);
      events.events.add(
        testEvent(
          id: 'e1',
          status: EventStatus.published,
          kind: EventKind.wedding,
        ),
      );
      await tester.pumpWidget(
        ProviderScope(
          overrides: await appOverrides(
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
      // L'éditeur est une liste paresseuse : défiler jusqu'à l'élément.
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

    testWidgets('choisir un modèle et un format, enregistrer', (tester) async {
      await openEditor(tester, 'inv');
      expect(find.text('Modèle des invitations · Invités'), findsOneWidget);
      for (var id = 1; id <= 8; id++) {
        expect(find.byKey(Key('template-invitation-$id')), findsOneWidget);
      }
      // Paysage par défaut, carte A6.
      expect(
        tester
            .widget<ChoiceChip>(
              find.byKey(const Key('invitation-format-a6_landscape')),
            )
            .selected,
        isTrue,
      );
      await tapVisible(tester, find.byKey(const Key('template-invitation-3')));
      await tapVisible(
        tester,
        find.byKey(const Key('invitation-format-a6_portrait')),
      );
      expect(
        tester
            .widget<Text>(find.byKey(const Key('invitation-format-hint')))
            .data,
        'Carte A6 (148 × 105 mm), 4 par feuille A4',
      );
      // L'aperçu (en haut de la liste) suit le format choisi.
      await tester.drag(
        find.byKey(const Key('template-editor')),
        const Offset(0, 4000),
      );
      await tester.pumpAndSettle();
      final preview = find.byKey(const Key('template-preview'));
      final size = tester.getSize(
        find.descendant(of: preview, matching: find.byType(TicketArtwork)),
      );
      expect(size.aspectRatio, closeTo(105 / 148, 0.01));
      await tapVisible(tester, find.byKey(const Key('template-save')));
      expect(templates.calls, ['save inv invitation 3 a6_portrait']);
      expect(
        tester.widget<Text>(find.byKey(const Key('templates-label-inv'))).data,
        "Modèle d'invitation : Gala noir et or · Carte portrait",
      );
      expect(tester.takeException(), isNull);
    });

    testWidgets("copie réservée aux catégories d'invitations", (tester) async {
      await openEditor(tester, 'inv');
      await tapVisible(tester, find.byKey(const Key('template-invitation-7')));
      await tapVisible(tester, find.byKey(const Key('template-copy')));
      expect(find.byKey(const Key('copy-category-inv2')), findsOneWidget);
      expect(find.byKey(const Key('copy-category-std')), findsNothing);
      expect(find.byKey(const Key('copy-note')), findsOneWidget);
      await tester.tap(find.byKey(const Key('copy-category-inv2')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('copy-confirm')));
      await tester.pumpAndSettle();
      expect(templates.calls, [
        'save inv invitation 7 a6_landscape',
        'save inv2 invitation 7 a6_landscape',
      ]);
    });

    testWidgets('utiliser un thème de ticket, puis revenir', (tester) async {
      await openEditor(tester, 'inv');
      await tapVisible(
        tester,
        find.byKey(const Key('invitation-use-ticket-theme')),
      );
      expect(find.byKey(const Key('template-theme-12')), findsOneWidget);
      expect(find.byKey(const Key('template-invitation-1')), findsNothing);
      await tapVisible(tester, find.byKey(const Key('template-theme-12')));
      await tapVisible(tester, find.byKey(const Key('template-save')));
      expect(templates.calls, ['save inv builtin 12']);
      // Thème de ticket enregistré : l'éditeur s'ouvre sur les thèmes.
      final category = find.byKey(const Key('templates-category-inv'));
      await tapVisible(tester, category);
      expect(find.byKey(const Key('template-theme-12')), findsOneWidget);
      await tapVisible(
        tester,
        find.byKey(const Key('invitation-back-to-designs')),
      );
      expect(find.byKey(const Key('template-invitation-1')), findsOneWidget);
    });

    testWidgets("catégorie de tickets : pas de modèles d'invitation", (
      tester,
    ) async {
      await openEditor(tester, 'std');
      expect(find.byKey(const Key('template-invitation-1')), findsNothing);
      expect(
        find.byKey(const Key('invitation-use-ticket-theme')),
        findsNothing,
      );
      expect(find.byKey(const Key('template-theme-1')), findsOneWidget);
    });
  });
}
