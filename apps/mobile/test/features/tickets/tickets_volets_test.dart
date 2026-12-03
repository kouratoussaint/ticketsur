import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ticketsur/app/app.dart';
import 'package:ticketsur/app/routes.dart';
import 'package:ticketsur/features/auth/domain/auth_repository.dart';
import 'package:ticketsur/features/events/domain/event.dart';
import 'package:ticketsur/features/events/domain/event_setup.dart';
import 'package:ticketsur/features/tickets/domain/ticket.dart';

import '../../helpers/app_harness.dart';
import '../../helpers/fake_auth_repository.dart';
import '../../helpers/fake_badge_repository.dart';
import '../../helpers/fake_event_repository.dart';
import '../../helpers/fake_event_setup_repository.dart';
import '../../helpers/fake_ticket_repository.dart';

/// Onglet Tickets en trois volets : tickets, invitations, badges (ADR 0069).
void main() {
  const user = AuthUser(id: 'u1', email: 'chef@exemple.bf');
  late FakeEventSetupRepository setup;
  late FakeTicketRepository tickets;

  TicketSummary ticket(String id, {bool invitation = false}) => TicketSummary(
    id: id,
    reference: 'TS-AAAA-${id.padLeft(4, '0')}',
    categoryName: invitation ? 'Invités' : 'VIP',
    categoryId: invitation ? 'c-inv' : 'c-vip',
    status: TicketStatus.issued,
    issuedAt: DateTime.utc(2030),
    isInvitation: invitation,
  );

  setUp(() {
    setup = FakeEventSetupRepository(
      categories: const [
        TicketCategory(
          id: 'c-vip',
          eventId: 'e1',
          name: 'VIP',
          issued: 2,
          redeemed: 1,
        ),
        TicketCategory(
          id: 'c-inv',
          eventId: 'e1',
          name: 'Invités',
          issued: 1,
          isInvitation: true,
        ),
      ],
    );
    tickets = FakeTicketRepository([
      ticket('1'),
      ticket('2'),
      ticket('3', invitation: true),
    ]);
  });

  Future<void> open(WidgetTester tester, {String? route}) async {
    tester.view.physicalSize = const Size(1080, 3200);
    tester.view.devicePixelRatio = 2.75;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      ProviderScope(
        overrides: await appOverrides(
          auth: FakeAuthRepository(user: user),
          events: FakeEventRepository([
            testEvent(id: 'e1', title: 'Gala', status: EventStatus.published),
          ]),
          setup: setup,
          tickets: tickets,
          badges: FakeBadgeRepository(
            categories: {
              'e1': [badgeCategory()],
            },
            badges: {
              'e1': [accessBadge(), accessBadge(id: 'b2', number: 2)],
            },
          ),
        ),
        child: const TicketSurApp(),
      ),
    );
    await tester.pumpAndSettle();
    GoRouter.of(tester.element(find.byType(NavigationBar)))
        .go(route ?? AppRoutes.tickets);
    await tester.pumpAndSettle();
  }

  testWidgets('volet Tickets : sans les invitations, compteurs des volets', (
    tester,
  ) async {
    await open(tester);
    expect(find.byKey(const Key('tickets-volets')), findsOneWidget);
    for (final (volet, count) in [
      ('tickets', '2'),
      ('invitations', '1'),
      ('badges', '2'),
    ]) {
      expect(
        find.descendant(
          of: find.byKey(Key('tickets-volet-$volet')),
          matching: find.text(count),
        ),
        findsOneWidget,
        reason: volet,
      );
    }
    expect(tickets.invitationQueries.last, isFalse);
    expect(find.byKey(const Key('ticket-1')), findsOneWidget);
    expect(find.byKey(const Key('ticket-3')), findsNothing);
    expect(find.text('2 émis · 1 entrés'), findsOneWidget);
  });

  testWidgets('volet Invitations : invitations seules, émission filtrée', (
    tester,
  ) async {
    await open(tester);
    await tester.tap(find.byKey(const Key('tickets-volet-invitations')));
    await tester.pumpAndSettle();
    expect(tickets.invitationQueries.last, isTrue);
    expect(find.byKey(const Key('ticket-3')), findsOneWidget);
    expect(find.byKey(const Key('ticket-1')), findsNothing);
    expect(find.text('1 invitation émise · aucune entrée'), findsOneWidget);

    await tester.tap(find.byKey(const Key('tickets-issue')));
    await tester.pumpAndSettle();
    expect(find.text('Émettre des invitations'), findsOneWidget);
    await tester.tap(find.byKey(const Key('issue-category')));
    await tester.pumpAndSettle();
    expect(find.textContaining('VIP ·'), findsNothing);
  });

  testWidgets('volet Invitations sans catégorie : comment en créer une', (
    tester,
  ) async {
    setup = FakeEventSetupRepository(
      categories: const [
        TicketCategory(id: 'c-vip', eventId: 'e1', name: 'VIP', issued: 2),
      ],
    );
    await open(tester);
    await tester.tap(find.byKey(const Key('tickets-volet-invitations')));
    await tester.pumpAndSettle();
    expect(
      find.byKey(const Key('tickets-no-invitation-category')),
      findsOneWidget,
    );
    expect(find.byKey(const Key('tickets-issue')), findsNothing);
  });

  testWidgets('volet Badges : même en-tête, liste des badges, « Émettre »', (
    tester,
  ) async {
    await open(tester);
    await tester.tap(find.byKey(const Key('tickets-volet-badges')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('badges-list')), findsOneWidget);
    expect(find.byKey(const Key('tickets-event')), findsOneWidget);
    expect(find.byKey(const Key('badge-b1')), findsOneWidget);
    expect(find.byKey(const Key('badges-stat-active')), findsOneWidget);
    await tester.tap(find.byKey(const Key('tickets-issue')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('badges-create')), findsOneWidget);
    expect(find.byKey(const Key('badges-generate')), findsOneWidget);
    expect(find.byKey(const Key('badges-import')), findsOneWidget);
  });

  testWidgets('ancienne adresse des badges : volet Badges de l’onglet', (
    tester,
  ) async {
    await open(tester, route: AppRoutes.badges('e1'));
    expect(find.byKey(const Key('badges-list')), findsOneWidget);
    expect(find.byKey(const Key('tickets-volets')), findsOneWidget);
  });
}
