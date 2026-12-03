import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ticketsur/app/app.dart';
import 'package:ticketsur/design_system/ticketsur_theme.dart';
import 'package:ticketsur/features/auth/domain/auth_repository.dart';
import 'package:ticketsur/features/events/domain/event.dart';
import 'package:ticketsur/features/events/domain/event_setup.dart';
import 'package:ticketsur/features/organizations/domain/organization.dart';
import 'package:ticketsur/features/ticket_templates/domain/ticket_template.dart';
import 'package:ticketsur/features/ticket_templates/presentation/ticket_artwork.dart';
import 'package:ticketsur/features/wallet/domain/wallet.dart';
import 'package:ticketsur/l10n/l10n.dart';

import '../../helpers/app_harness.dart';
import '../../helpers/fake_auth_repository.dart';
import '../../helpers/fake_event_repository.dart';
import '../../helpers/fake_event_setup_repository.dart';
import '../../helpers/fake_organization_repository.dart';
import '../../helpers/fake_ticket_repository.dart';
import '../../helpers/fake_ticket_template_repository.dart';
import '../../helpers/navigation.dart';

/// Valeurs effectives d'un réglage (pour comparer deux écritures).
Map<String, Object?> _effective(
  TicketFields fields, {
  bool invitation = false,
}) => {
  for (final field in TicketField.values)
    field.wireName: fields.valueOf(field, invitation: invitation),
  'free': fields.freeText,
  'formula': fields.formula,
};

/// Informations affichées des tickets et des invitations (ADR 0072).
void main() {
  group('domaine', () {
    test('valeurs par défaut : tickets et invitations', () {
      const ticket = TicketDisplay();
      const invitation = TicketDisplay(invitation: true);
      expect(ticket.show(TicketField.price), isFalse);
      expect(ticket.show(TicketField.personalNotice), isFalse);
      expect(ticket.show(TicketField.freeText), isFalse);
      expect(ticket.show(TicketField.formula), isFalse);
      expect(ticket.show(TicketField.entries), isFalse);
      for (final field in [
        TicketField.photo,
        TicketField.tagline,
        TicketField.categoryName,
        TicketField.holder,
        TicketField.number,
        TicketField.reference,
        TicketField.scanHere,
      ]) {
        expect(ticket.show(field), isTrue, reason: field.name);
      }
      expect(invitation.show(TicketField.personalNotice), isTrue);
      expect(invitation.show(TicketField.formula), isTrue);
      expect(invitation.show(TicketField.entries), isTrue);
      expect(invitation.show(TicketField.invitationMention), isTrue);
      expect(invitation.show(TicketField.price), isFalse);
    });

    test('règles : toujours affichés, prix et mention selon les données', () {
      const fields = TicketFields(
        values: {
          TicketField.title: false,
          TicketField.qr: false,
          TicketField.price: true,
          TicketField.freeText: true,
          TicketField.scanHere: false,
        },
      );
      const ticket = TicketDisplay(fields: fields);
      expect(ticket.show(TicketField.title), isTrue);
      expect(ticket.show(TicketField.qr), isTrue);
      expect(ticket.show(TicketField.tikeoLogo), isTrue);
      // Prix demandé mais absent de la catégorie ; mention sans texte.
      expect(ticket.show(TicketField.price), isFalse);
      expect(ticket.show(TicketField.freeText), isFalse);
      expect(ticket.show(TicketField.scanHere), isFalse);
      const priced = TicketDisplay(
        fields: TicketFields(
          values: {TicketField.price: true, TicketField.freeText: true},
          freeText: 'Tenue correcte',
        ),
        price: 5000,
      );
      expect(priced.show(TicketField.price), isTrue);
      expect(priced.show(TicketField.freeText), isTrue);
      // « Scannez ici » reste sur les invitations ; pas de prix.
      const invitation = TicketDisplay(
        fields: fields,
        invitation: true,
        price: 5000,
      );
      expect(invitation.show(TicketField.scanHere), isTrue);
      expect(invitation.show(TicketField.price), isFalse);
    });

    test('JSON : clés du type, textes, relecture', () {
      final fields = const TicketFields()
          .withValue(TicketField.price, shown: true)
          .withValue(TicketField.reference, shown: false)
          .withTexts(freeText: '  Tenue correcte  ', formula: '');
      final json = fields.toJson(invitation: false);
      expect(json['price'], isTrue);
      expect(json['reference'], isFalse);
      expect(json['personal_notice'], isFalse);
      expect(json['free_text_value'], 'Tenue correcte');
      expect(json.containsKey('formula'), isFalse);
      expect(json.containsKey('formula_value'), isFalse);
      expect(json.containsKey('title'), isFalse);
      final invitation = const TicketFields().toJson(invitation: true);
      expect(invitation['formula'], isTrue);
      expect(invitation['personal_notice'], isTrue);
      expect(invitation.containsKey('price'), isFalse);
      expect(_effective(TicketFields.tryParse(json)!), _effective(fields));
      expect(TicketFields.tryParse(null), isNull);
    });

    test('réglage effectif : catégorie, sinon événement, sinon défaut', () {
      final settings = TicketDisplaySettings.fromJson(const {
        'tickets': {'price': true},
        'invitations': {'formula_value': 'Bienvenue au'},
        'categories': [
          {'id': 'c1', 'invitation': false, 'price': 5000},
          {
            'id': 'c2',
            'invitation': false,
            'fields': {'number': false},
          },
          {
            'id': 'c3',
            'invitation': true,
            'entry_policy': 'limited',
            'max_entries': 3,
          },
        ],
      });
      final c1 = settings.displayFor('c1');
      expect((c1.show(TicketField.price), c1.price), (true, 5000));
      final c2 = settings.displayFor('c2');
      expect(c2.show(TicketField.number), isFalse);
      expect(c2.show(TicketField.price), isFalse);
      final c3 = settings.displayFor('c3');
      expect(c3.invitation, isTrue);
      expect(c3.fields.formula, 'Bienvenue au');
      expect((c3.entryPolicy, c3.maxEntries), (EntryPolicy.limited, 3));
      // Catégorie inconnue : type demandé, réglage de l'événement.
      expect(
        settings.displayFor('x', invitation: true).fields.formula,
        'Bienvenue au',
      );
      expect(
        const TicketDisplaySettings().displayFor('x').fields,
        const TicketFields(),
      );
    });

    test('Mes tickets : réglage lu et gardé dans le cache', () {
      final row = {
        'ticket_id': 't1',
        'public_reference': 'TS-AAAA-0001',
        'status': 'issued',
        'category_name': 'VIP',
        'is_invitation': true,
        'event_id': 'e1',
        'event_title': 'Gala',
        'timezone': 'Africa/Ouagadougou',
        'starts_at': '2030-06-20T20:00:00Z',
        'ends_at': '2030-06-21T00:00:00Z',
        'event_status': 'published',
        'kind': 'gala',
        'organization_name': 'Faso Live',
        'display': {
          'fields': {'entries': false, 'formula_value': 'Vous êtes attendu au'},
          'entry_policy': 'per_day',
        },
      };
      final ticket = WalletTicket.fromJson(row);
      expect(ticket.shown.invitation, isTrue);
      expect(ticket.shown.show(TicketField.entries), isFalse);
      expect(ticket.shown.fields.formula, 'Vous êtes attendu au');
      expect(ticket.shown.entryPolicy, EntryPolicy.perDay);
      final again = WalletTicket.fromJson(ticket.toJson());
      expect(
        _effective(again.shown.fields, invitation: true),
        _effective(ticket.shown.fields, invitation: true),
      );
      expect(again.shown.entryPolicy, EntryPolicy.perDay);
      // Ancien cache : valeurs par défaut.
      final old = WalletTicket.fromJson({...row}..remove('display'));
      expect(old.display, isNull);
      expect(old.shown.show(TicketField.formula), isTrue);
    });
  });

  group('dessin', () {
    Future<void> pumpArtwork(WidgetTester tester, Widget child) async {
      tester.view.physicalSize = const Size(1600, 900);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        MaterialApp(
          theme: TicketSurTheme.light(),
          locale: const Locale('fr'),
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: const [
            AppLocalizations.delegate,
            ...GlobalMaterialLocalizations.delegates,
          ],
          home: Scaffold(
            body: Center(child: SizedBox(width: 1080, child: child)),
          ),
        ),
      );
      await tester.pump();
    }

    final art = TicketArt(
      event: testEvent(title: 'Gala des Étoiles', kind: EventKind.gala),
      organizationName: 'Faso Live',
    );
    TicketArtwork artwork(
      TicketDisplay display, {
      TicketTemplate template = const BuiltinTemplate(1),
      bool invitation = false,
    }) => TicketArtwork(
      art: art,
      template: template,
      categoryName: 'VIP',
      number: 42,
      reference: 'TS-AAAA-0001',
      token: fakeToken(1),
      holderName: 'Awa',
      invitation: invitation,
      display: display,
    );

    testWidgets('ticket : prix, « Strictement personnel », mention libre', (
      tester,
    ) async {
      await pumpArtwork(
        tester,
        artwork(
          const TicketDisplay(
            price: 5000,
            fields: TicketFields(
              values: {
                TicketField.price: true,
                TicketField.personalNotice: true,
                TicketField.freeText: true,
                TicketField.number: false,
                TicketField.orgName: false,
                TicketField.categoryName: false,
                TicketField.scanHere: false,
              },
              freeText: 'Tenue correcte exigée',
            ),
          ),
        ),
      );
      expect(find.text('5 000 FCFA'), findsOneWidget);
      expect(find.text('STRICTEMENT PERSONNEL'), findsOneWidget);
      expect(find.text('Tenue correcte exigée'), findsOneWidget);
      expect(find.text('N° 000042'), findsNothing);
      expect(find.text('TS-AAAA-0001'), findsOneWidget);
      expect(find.byKey(const Key('artwork-org-name')), findsNothing);
      expect(find.byKey(const Key('artwork-category')), findsNothing);
      expect(find.text('Scannez ici'), findsNothing);
      expect(find.byKey(const Key('artwork-qr')), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('invitation par défaut : formule, entrées, mention', (
      tester,
    ) async {
      await pumpArtwork(
        tester,
        artwork(const TicketDisplay(invitation: true), invitation: true),
      );
      expect(
        find.text('Faso Live a le plaisir de vous inviter au'),
        findsOneWidget,
      );
      expect(find.text('Valable pour 1 entrée'), findsOneWidget);
      expect(find.byKey(const Key('artwork-invitation')), findsOneWidget);
      expect(find.text('STRICTEMENT PERSONNEL'), findsOneWidget);
      expect(find.text('Scannez ici'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('invitation réglée : formule propre, rien sans trou', (
      tester,
    ) async {
      await pumpArtwork(
        tester,
        artwork(
          const TicketDisplay(
            invitation: true,
            entryPolicy: EntryPolicy.limited,
            maxEntries: 3,
            fields: TicketFields(
              values: {
                TicketField.datetime: false,
                TicketField.venue: false,
                TicketField.invitationMention: false,
                TicketField.holder: false,
                TicketField.personalNotice: false,
              },
              formula: 'Le comité {structure} vous convie au',
            ),
          ),
          invitation: true,
        ),
      );
      expect(find.text('Le comité Faso Live vous convie au'), findsOneWidget);
      expect(find.text('3 entrées'), findsOneWidget);
      expect(find.byKey(const Key('artwork-invitation')), findsNothing);
      expect(find.text('GALA'), findsOneWidget);
      expect(find.byKey(const Key('artwork-date')), findsNothing);
      expect(find.byKey(const Key('artwork-place')), findsNothing);
      expect(find.byKey(const Key('artwork-holder')), findsNothing);
      expect(find.text('STRICTEMENT PERSONNEL'), findsNothing);
      expect(tester.takeException(), isNull);
    });

    testWidgets('design importé : numéro, référence, titulaire seulement', (
      tester,
    ) async {
      const custom = CustomTemplate(
        width: 1500,
        height: 600,
        placement: QrPlacement(
          qrX: 0.75,
          qrY: 0.2,
          qrSize: 0.5,
          refX: 0.4,
          refY: 0.7,
        ),
      );
      await pumpArtwork(
        tester,
        artwork(
          const TicketDisplay(
            fields: TicketFields(
              values: {TicketField.number: false, TicketField.holder: false},
            ),
          ),
          template: custom,
        ),
      );
      expect(find.text('N° 000042'), findsNothing);
      expect(find.text('TS-AAAA-0001'), findsOneWidget);
      expect(find.byKey(const Key('artwork-holder')), findsNothing);
      await pumpArtwork(
        tester,
        artwork(
          const TicketDisplay(
            fields: TicketFields(
              values: {
                TicketField.number: false,
                TicketField.holder: false,
                TicketField.reference: false,
              },
            ),
          ),
          template: custom,
        ),
      );
      // Plus rien à montrer : pas de bloc blanc vide.
      expect(find.byType(CustomReferenceBlock), findsNothing);
      expect(find.byKey(const Key('artwork-qr')), findsOneWidget);
    });
  });

  group('écran', () {
    const user = AuthUser(id: 'u1', email: 'chef@exemple.bf');
    late FakeEventRepository events;
    late FakeEventSetupRepository setup;
    late FakeTicketTemplateRepository templates;

    setUp(() {
      events = FakeEventRepository([
        testEvent(
          id: 'e1',
          status: EventStatus.published,
          kind: EventKind.gala,
        ),
      ]);
      setup = FakeEventSetupRepository(
        categories: const [
          TicketCategory(
            id: 'c1',
            eventId: 'e1',
            name: 'VIP',
            indicativePrice: 5000,
          ),
          TicketCategory(
            id: 'c2',
            eventId: 'e1',
            name: 'Invités',
            isInvitation: true,
          ),
        ],
      );
      templates = FakeTicketTemplateRepository();
    });

    Future<void> openTemplates(WidgetTester tester) async {
      tester.view.physicalSize = const Size(1080, 4000);
      tester.view.devicePixelRatio = 2.75;
      addTearDown(tester.view.reset);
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
    }

    Future<void> tapKey(WidgetTester tester, String key) async {
      final finder = find.byKey(Key(key));
      await tester.ensureVisible(finder);
      await tester.pumpAndSettle();
      await tester.tap(finder);
      await tester.pumpAndSettle();
    }

    bool switchValue(WidgetTester tester, String wire) => tester
        .widget<SwitchListTile>(find.byKey(Key('ticket-field-$wire')))
        .value;

    testWidgets('tickets de l’événement : prix, mention libre, aperçu', (
      tester,
    ) async {
      await openTemplates(tester);
      expect(find.byKey(const Key('templates-fields')), findsOneWidget);
      await tapKey(tester, 'templates-fields-tickets');
      expect(
        tester.widget<Text>(find.byKey(const Key('ticket-fields-scope'))).data,
        "Sur les tickets de l'événement",
      );
      expect(find.byKey(const Key('ticket-fields-inherit')), findsNothing);
      // Réglables pour les tickets, pas les champs des invitations.
      expect(find.byKey(const Key('ticket-field-formula')), findsNothing);
      expect(switchValue(tester, 'price'), isFalse);
      expect(find.text('5 000 FCFA'), findsNothing);

      await tapKey(tester, 'ticket-field-price');
      // Aperçu en direct, avec le prix de la catégorie.
      expect(find.text('5 000 FCFA'), findsOneWidget);
      await tapKey(tester, 'ticket-field-personal_notice');
      await tapKey(tester, 'ticket-field-free_text');
      await tester.enterText(
        find.byKey(const Key('ticket-field-free-text-value')),
        'Tenue correcte exigée',
      );
      await tester.pumpAndSettle();
      expect(
        find.descendant(
          of: find.byKey(const Key('ticket-fields-preview')),
          matching: find.text('Tenue correcte exigée'),
        ),
        findsOneWidget,
      );
      await tapKey(tester, 'ticket-field-reference');
      expect(
        find.byKey(const Key('ticket-fields-warn-reference')),
        findsOneWidget,
      );
      await tapKey(tester, 'ticket-fields-save');

      final (category, invitation, fields) = templates.savedFields.single;
      expect((category, invitation), (null, false));
      expect(fields!.valueOf(TicketField.price, invitation: false), isTrue);
      expect(
        fields.valueOf(TicketField.personalNotice, invitation: false),
        isTrue,
      );
      expect(fields.valueOf(TicketField.reference, invitation: false), isFalse);
      expect(fields.freeText, 'Tenue correcte exigée');
      expect(find.byKey(const Key('ticket-fields')), findsNothing);
      expect(find.byKey(const Key('templates-list')), findsOneWidget);
    });

    testWidgets('invitations : formule propre', (tester) async {
      await openTemplates(tester);
      await tapKey(tester, 'templates-fields-invitations');
      expect(switchValue(tester, 'formula'), isTrue);
      expect(switchValue(tester, 'personal_notice'), isTrue);
      expect(find.byKey(const Key('ticket-field-price')), findsNothing);
      expect(find.byKey(const Key('ticket-field-scan_here')), findsNothing);
      await tester.enterText(
        find.byKey(const Key('ticket-field-formula-value')),
        '{structure} vous attend au',
      );
      await tester.pumpAndSettle();
      await tapKey(tester, 'ticket-field-entries');
      await tapKey(tester, 'ticket-fields-save');
      final (category, invitation, fields) = templates.savedFields.single;
      expect((category, invitation), (null, true));
      expect(fields!.formula, '{structure} vous attend au');
      expect(fields.valueOf(TicketField.entries, invitation: true), isFalse);
    });

    testWidgets('catégorie : comme l’événement, puis personnalisée', (
      tester,
    ) async {
      templates.settings = const TicketDisplaySettings(
        tickets: TicketFields(values: {TicketField.price: true}),
      );
      await openTemplates(tester);
      await tapKey(tester, 'templates-category-c1');
      await tapKey(tester, 'template-fields');
      expect(
        tester.widget<Text>(find.byKey(const Key('ticket-fields-scope'))).data,
        'Catégorie « VIP »',
      );
      final inherit = tester.widget<SwitchListTile>(
        find.byKey(const Key('ticket-fields-inherit')),
      );
      expect(inherit.value, isTrue);
      // Réglage de l'événement montré, non modifiable.
      expect(switchValue(tester, 'price'), isTrue);
      expect(
        tester
            .widget<SwitchListTile>(find.byKey(const Key('ticket-field-price')))
            .onChanged,
        isNull,
      );
      await tapKey(tester, 'ticket-fields-inherit');
      await tapKey(tester, 'ticket-field-number');
      await tapKey(tester, 'ticket-field-category_name');
      expect(
        find.byKey(const Key('ticket-fields-warn-category')),
        findsOneWidget,
      );
      await tapKey(tester, 'ticket-fields-save');
      final (category, _, fields) = templates.savedFields.single;
      expect(category, 'c1');
      // Point de départ : le réglage de l'événement.
      expect(fields!.valueOf(TicketField.price, invitation: false), isTrue);
      expect(fields.valueOf(TicketField.number, invitation: false), isFalse);
      // Retour à l'éditeur puis à la liste : réglage propre signalé.
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('templates-fields-own-c1')), findsOneWidget);
      expect(find.byKey(const Key('templates-fields-own-c2')), findsNothing);

      // Revenir « comme l'événement ».
      await tapKey(tester, 'templates-category-c1');
      await tapKey(tester, 'template-fields');
      await tapKey(tester, 'ticket-fields-inherit');
      await tapKey(tester, 'ticket-fields-save');
      expect(templates.savedFields.last, ('c1', false, null));
    });

    testWidgets('design importé : seules trois informations réglables', (
      tester,
    ) async {
      templates.templates['c1'] = const CustomTemplate(
        imagePath: 'org-test/e1/Modele_a.jpg',
        width: 1500,
        height: 600,
        placement: QrPlacement(
          qrX: 0.75,
          qrY: 0.2,
          qrSize: 0.5,
          refX: 0.4,
          refY: 0.7,
        ),
      );
      await openTemplates(tester);
      await tapKey(tester, 'templates-category-c1');
      await tapKey(tester, 'template-fields');
      await tapKey(tester, 'ticket-fields-inherit');
      expect(find.byKey(const Key('ticket-fields-custom')), findsOneWidget);
      SwitchListTile tile(String wire) =>
          tester.widget<SwitchListTile>(find.byKey(Key('ticket-field-$wire')));
      expect(tile('number').onChanged, isNotNull);
      expect(tile('reference').onChanged, isNotNull);
      expect(tile('holder').onChanged, isNotNull);
      expect(tile('photo').onChanged, isNull);
      expect(tile('price').onChanged, isNull);
      expect(find.text('Déjà dans votre image'), findsWidgets);
    });

    testWidgets('texte trop long refusé par le serveur', (tester) async {
      await openTemplates(tester);
      await tapKey(tester, 'templates-fields-tickets');
      templates.nextFailure = TemplateFailure.textTooLong;
      await tapKey(tester, 'ticket-fields-save');
      expect(find.byKey(const Key('ticket-fields-error')), findsOneWidget);
      expect(find.byKey(const Key('ticket-fields')), findsOneWidget);
    });
  });
}
