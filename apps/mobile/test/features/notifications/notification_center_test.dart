import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ticketsur/app/app.dart';
import 'package:ticketsur/app/routes.dart';
import 'package:ticketsur/design_system/components/hero_header.dart';
import 'package:ticketsur/features/auth/domain/auth_repository.dart';
import 'package:ticketsur/features/notifications/application/notification_center_providers.dart';
import 'package:ticketsur/features/notifications/domain/notification_center.dart';
import 'package:ticketsur/features/settings/presentation/settings_page.dart';

import '../../helpers/app_harness.dart';
import '../../helpers/fake_auth_repository.dart';
import '../../helpers/fake_notification_center_repository.dart';
import '../../helpers/fake_organization_repository.dart';

void main() {
  const user = AuthUser(id: 'u1', email: 'awa@exemple.bf');

  group('domaine', () {
    test('ligne de my_notifications lue', () {
      final n = AppNotification.fromJson(const {
        'id': 12,
        'title': 'Capacité atteinte',
        'body': '« Nuit » : 100 personnes entrées.',
        'route':
            '/evenements/aaaaaaaa-0000-0000-0000-000000000001/tableau-de-bord',
        'created_at': '2030-05-31T20:00:00Z',
        'personal': true,
      });
      expect((n.id, n.personal), (12, true));
      expect(n.createdAt, DateTime.utc(2030, 5, 31, 20));
    });

    test('effacées : seules les plus récentes restent', () {
      final list = [
        appNotification(id: 2, at: DateTime.utc(2030, 5, 31, 22)),
        appNotification(at: DateTime.utc(2030, 5, 30, 8)),
      ];
      expect(
        visibleNotifications(list, (
          seen: null,
          cleared: DateTime.utc(2030, 5, 31),
        )).map((n) => n.id),
        [2],
      );
    });
  });

  group('écrans', () {
    late FakeNotificationCenterRepository center;

    setUp(() {
      center = FakeNotificationCenterRepository([
        appNotification(
          id: 3,
          title: 'Nouvel événement à Ouagadougou',
          body: 'Nuit des Étoiles, samedi 20:00',
          route: null,
          at: DateTime.utc(2030, 6, 1, 8),
          personal: false,
        ),
        appNotification(
          id: 2,
          title: 'Paramètres mis à jour',
          body: 'Ouvrez vos réglages.',
          route: AppRoutes.settings,
          at: DateTime.utc(2030, 5, 31, 22),
        ),
        appNotification(
          title: 'Rappel',
          body: 'Demain : Concert au Palais',
          route: '/portefeuille',
          at: DateTime.utc(2030, 5, 30, 18),
        ),
      ]);
    });

    Future<void> openApp(
      WidgetTester tester, {
      AuthUser? signedIn = user,
      Map<String, Object> preferences = const {},
    }) async {
      tester.view.physicalSize = const Size(1080, 2400);
      tester.view.devicePixelRatio = 3;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        ProviderScope(
          overrides: await appOverrides(
            auth: FakeAuthRepository(user: signedIn),
            organizations: FakeOrganizationRepository([]),
            notificationCenter: center,
            notificationClock: DateTime.utc(2030, 6, 1, 9),
            preferences: preferences,
          ),
          child: const TicketSurApp(),
        ),
      );
      await tester.pumpAndSettle();
    }

    final bell = find.byKey(const Key('notifications-bell')).hitTestable();

    bool dotOf(WidgetTester tester) => tester.widget<TikeoHeaderBell>(bell).dot;

    testWidgets('cloche : point, centre par jour, nouvelles marquées, lu au '
        'retour', (tester) async {
      await openApp(tester);
      expect(dotOf(tester), isTrue);
      await tester.tap(bell);
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('notifications-page')), findsOneWidget);
      expect(find.text("Aujourd'hui"), findsOneWidget);
      expect(find.text('Hier'), findsOneWidget);
      expect(find.text('jeudi 30 mai'), findsOneWidget);
      expect(find.text('Nouvel événement à Ouagadougou'), findsOneWidget);
      expect(find.byKey(const Key('notification-1')), findsOneWidget);

      // Une notification liée ouvre sa page.
      await tester.tap(find.byKey(const Key('notification-2')));
      await tester.pumpAndSettle();
      expect(find.byType(SettingsPage), findsOneWidget);
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(dotOf(tester), isFalse);
    });

    testWidgets('tout effacer : liste vide, puis une nouvelle apparaît', (
      tester,
    ) async {
      await openApp(tester);
      await tester.tap(bell);
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('notifications-clear')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('notifications-clear-confirm')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('notifications-empty')), findsOneWidget);
      expect(find.byKey(const Key('notifications-clear')), findsNothing);

      center.items = [
        appNotification(id: 4, at: DateTime.utc(2030, 6, 1, 8, 30)),
        ...center.items,
      ];
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      await tester.tap(bell);
      await tester.pumpAndSettle();
      expect(find.text('Réponse du support'), findsOneWidget);
      expect(find.byKey(const Key('notification-3')), findsNothing);
    });

    testWidgets('sans réseau : message et nouvel essai', (tester) async {
      center.failure = Exception('hors ligne');
      await openApp(tester);
      unawaited(
        GoRouter.of(tester.element(find.byType(Navigator).first))
            .push(AppRoutes.notifications),
      );
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('notifications-error')), findsOneWidget);
      center.failure = null;
      await tester.tap(find.byKey(const Key('notifications-retry')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('notification-3')), findsOneWidget);
    });

    testWidgets('visiteur sans compte : cloche et centre aussi', (
      tester,
    ) async {
      await openApp(tester, signedIn: null);
      expect(dotOf(tester), isTrue);
      await tester.tap(bell);
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('notification-1')), findsOneWidget);
    });
  });
}
