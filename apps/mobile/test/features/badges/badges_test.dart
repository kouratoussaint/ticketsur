import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:image/image.dart' as img;
import 'package:material_ui/material_ui.dart';
import 'package:ticketsur/app/app.dart';
import 'package:ticketsur/app/routes.dart';
import 'package:ticketsur/features/auth/domain/auth_repository.dart';
import 'package:ticketsur/features/badges/application/badge_photo.dart';
import 'package:ticketsur/features/badges/application/badge_providers.dart';
import 'package:ticketsur/features/badges/domain/badge.dart';
import 'package:ticketsur/features/events/domain/event.dart';

import '../../helpers/app_harness.dart';
import '../../helpers/fake_auth_repository.dart';
import '../../helpers/fake_badge_repository.dart';
import '../../helpers/fake_event_repository.dart';

const _user = AuthUser(id: 'u1', email: 'chef@exemple.bf');

/// Photo de test : JPEG paysage 400 × 300.
Uint8List _photoBytes() => img.encodeJpg(
  img.Image(width: 400, height: 300)..clear(img.ColorRgb8(200, 120, 40)),
);

BadgePassage _passage(String id, int number, String door) => (
  id: id,
  at: DateTime.utc(2030, 6, 20, 18, number),
  day: const BadgeDay(2030, 6, 20),
  number: number,
  checkpoint: door,
);

FakeBadgeRepository _repository() => FakeBadgeRepository(
  categories: {
    'e1': [
      badgeCategory(),
      badgeCategory(
        id: 'cat-press',
        name: 'Presse',
        color: '#1F4FB8',
        photoRequired: true,
      ),
    ],
  },
  badges: {
    'e1': [
      accessBadge(passages: 3, passagesToday: 2),
      accessBadge(
        id: 'b2',
        number: 2,
        holderName: 'Ibrahim Kaboré',
        jobTitle: 'Son',
        company: 'Sono Plus',
      ),
      accessBadge(
        id: 'b3',
        number: 3,
        categoryId: 'cat-press',
        holderName: 'Kader Sawadogo',
        jobTitle: null,
        company: 'Radio Kpz',
        status: BadgeStatus.revoked,
        revokedReason: 'Badge perdu',
      ),
    ],
  },
  passages: {
    'b1': [
      _passage('p2', 2, 'Entrée presse'),
      _passage('p1', 1, 'Entrée artistes'),
    ],
  },
);

void main() {
  group('domaine', () {
    test('cadrage portrait : même calcul que l’aperçu', () {
      // Image paysage 400 × 300 : cadre 225 × 300, centré.
      expect(badgeCropRect(400, 300, const BadgeCrop()), (
        x: 88,
        y: 0,
        width: 225,
        height: 300,
      ));
      // Tout à gauche, zoom × 2 : 113 × 150, en haut à gauche.
      expect(badgeCropRect(400, 300, const BadgeCrop(x: -1, y: -1, zoom: 2)), (
        x: 0,
        y: 0,
        width: 113,
        height: 150,
      ));
    });

    test('photo préparée : portrait 3:4, vignette 150 × 200', () {
      final photo = prepareBadgePhotoSync(_photoBytes(), const BadgeCrop())!;
      final main = img.decodeJpg(photo.bytes)!;
      expect(main.width / main.height, closeTo(3 / 4, 0.01));
      final thumb = img.decodeJpg(photo.thumbnail!)!;
      expect((thumb.width, thumb.height), (150, 200));
      expect(prepareBadgePhotoSync(Uint8List(10), const BadgeCrop()), isNull);
    });

    test('codes du serveur traduits', () {
      expect(
        BadgeFailure.fromCode('badge_category_exists'),
        BadgeFailure.categoryExists,
      );
      expect(
        BadgeFailure.fromCode('billing_limit_access_badges'),
        BadgeFailure.billing,
      );
      expect(BadgeFailure.fromCode('event_not_found'), BadgeFailure.notFound);
      expect(BadgeFailure.fromCode('inconnu'), BadgeFailure.unknown);
      expect(BadgeDay.tryParse('2030-06-20')!.wire, '2030-06-20');
      expect(
        const BadgeDay(2030, 6, 20).compareTo(const BadgeDay(2030, 6, 21)),
        lessThan(0),
      );
      expect(accessBadge(company: 'Sono').role, 'Régie · Sono');
      expect(accessBadge(holderName: 'awa  ouédraogo').initials, 'AO');
      expect(accessBadge(holderName: null).initials, '');
      expect(
        const BadgeDraft(categoryId: 'c').toJson().containsKey('holder_name'),
        isFalse,
      );
    });
  });

  group('écrans', () {
    late FakeEventRepository events;
    late FakeBadgeRepository badges;

    setUp(() {
      events = FakeEventRepository([
        testEvent(
          id: 'e1',
          title: 'Festival Kpz',
          status: EventStatus.published,
        ),
        testEvent(
          id: 'e2',
          title: 'Forum Kpz',
          status: EventStatus.published,
          startsAt: DateTime.utc(2030, 7, 10, 20),
        ),
      ]);
      badges = _repository();
    });

    Future<void> pumpApp(
      WidgetTester tester, {
      String? route,
      List<Override> extra = const [],
    }) async {
      tester.view.physicalSize = const Size(1080, 3200);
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
            ...extra,
          ],
          child: const TicketSurApp(),
        ),
      );
      await tester.pumpAndSettle();
      if (route != null) {
        GoRouter.of(tester.element(find.byType(NavigationBar))).go(route);
        await tester.pumpAndSettle();
      }
    }

    Future<void> openBadges(
      WidgetTester tester, {
      List<Override> extra = const [],
    }) => pumpApp(tester, route: AppRoutes.badges('e1'), extra: extra);

    testWidgets('fiche : « Billetterie et accès » avec les badges (ADR 0069)', (
      tester,
    ) async {
      await pumpApp(tester, route: AppRoutes.eventDetail('e1'));
      final section = find.byKey(const Key('categories-section'));
      await tester.scrollUntilVisible(section, 200);
      await tester.pumpAndSettle();
      expect(find.text('Billetterie et accès'), findsOneWidget);
      final staff = find.byKey(const Key('event-badge-category-cat-staff'));
      await tester.scrollUntilVisible(staff, 200);
      await tester.pumpAndSettle();
      expect(find.text('2 badges'), findsOneWidget);
      expect(find.textContaining('photo obligatoire'), findsOneWidget);
      final entry = find.byKey(const Key('event-badges'));
      await tester.ensureVisible(entry);
      await tester.pumpAndSettle();
      await tester.tap(entry);
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('badges-list')), findsOneWidget);
      expect(find.byKey(const Key('tickets-volets')), findsOneWidget);
    });

    testWidgets('accueil : « Émettre » → volet Badges de l’onglet Tickets', (
      tester,
    ) async {
      await pumpApp(tester);
      expect(find.byKey(const Key('home-badges')), findsNothing);
      final issue = find.byKey(const Key('quick-issue'));
      await tester.ensureVisible(issue);
      await tester.pumpAndSettle();
      await tester.tap(issue);
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('issue-kind-sheet')), findsOneWidget);
      await tester.tap(find.byKey(const Key('issue-kind-badges')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('badges-list')), findsOneWidget);
      expect(find.byKey(const Key('tickets-volets')), findsOneWidget);
      // Le volet est mémorisé : retour aux tickets par la barre des volets.
      await tester.tap(find.byKey(const Key('tickets-volet-tickets')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('badges-list')), findsNothing);
      expect(find.byKey(const Key('tickets-search')), findsOneWidget);
    });

    testWidgets('B1 : chiffres, catégories, recherche, révoqués', (
      tester,
    ) async {
      await openBadges(tester);
      expect(find.text('Festival Kpz'), findsWidgets);
      final stat = find.byKey(const Key('badges-stat-active'));
      expect(tester.widget<Text>(stat).data, '2');
      expect(
        tester.widget<Text>(find.byKey(const Key('badges-stat-today'))).data,
        '1',
      );
      expect(find.byKey(const Key('badge-b1')), findsOneWidget);
      expect(find.byKey(const Key('badge-b2')), findsOneWidget);
      // Révoqués à part.
      expect(find.byKey(const Key('badge-b3')), findsNothing);
      expect(find.text('Régie'), findsOneWidget);
      expect(find.textContaining('2 passages aujourd'), findsOneWidget);

      await tester.ensureVisible(
        find.byKey(const Key('badges-filter-revoked')),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('badges-filter-revoked')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('badge-b3')), findsOneWidget);
      expect(find.byKey(const Key('badge-b1')), findsNothing);

      await tester.ensureVisible(find.byKey(const Key('badges-filter-all')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('badges-filter-all')));
      await tester.pumpAndSettle();
      await tester.enterText(find.byKey(const Key('badges-search')), 'sono');
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('badge-b2')), findsOneWidget);
      expect(find.byKey(const Key('badge-b1')), findsNothing);
      await tester.enterText(find.byKey(const Key('badges-search')), 'zzz');
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('badges-no-match')), findsOneWidget);
    });

    testWidgets('B1 : sélection multiple, révoquer avec un motif', (
      tester,
    ) async {
      await openBadges(tester);
      await tester.longPress(find.byKey(const Key('badge-b1')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('badge-check-b2')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('badges-selection-bar')), findsOneWidget);
      await tester.tap(find.byKey(const Key('badges-bulk-revoke')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('badge-reason-0')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('badge-reason-submit')));
      await tester.pumpAndSettle();
      expect(badges.calls, contains('revoke b1,b2 Badge perdu'));
      expect(find.byKey(const Key('badges-revoked')), findsOneWidget);
      expect(find.byKey(const Key('badges-selection-bar')), findsNothing);
      expect(
        tester.widget<Text>(find.byKey(const Key('badges-stat-revoked'))).data,
        '3',
      );
    });

    testWidgets('B1 : copier vers un autre événement', (tester) async {
      await openBadges(tester);
      await tester.longPress(find.byKey(const Key('badge-b1')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('badges-bulk-copy')));
      await tester.pumpAndSettle();
      // L'événement des badges n'est pas proposé.
      expect(find.byKey(const Key('badges-copy-e1')), findsNothing);
      await tester.tap(find.byKey(const Key('badges-copy-e2')));
      await tester.pumpAndSettle();
      expect(badges.calls, contains('copy b1 e2'));
      expect(find.text('1 badge copié vers Forum Kpz'), findsOneWidget);
    });

    testWidgets('B1 : générer 25 badges sans nom, en lot', (tester) async {
      await openBadges(tester);
      await tester.tap(find.byKey(const Key('tickets-issue')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('badges-issue-sheet')), findsOneWidget);
      await tester.tap(find.byKey(const Key('badges-generate')));
      await tester.pumpAndSettle();
      // Photo obligatoire : catégorie non proposée.
      final press = tester.widget<ChoiceChip>(
        find.byKey(const Key('badge-generate-category-cat-press')),
      );
      expect(press.onSelected, isNull);
      expect(
        find.byKey(const Key('badge-generate-photo-note')),
        findsOneWidget,
      );
      await tester.enterText(
        find.byKey(const Key('badge-generate-count')),
        '0',
      );
      await tester.ensureVisible(
        find.byKey(const Key('badge-generate-submit')),
      );
      await tester.tap(find.byKey(const Key('badge-generate-submit')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('badge-generate-error')), findsOneWidget);

      await tester.ensureVisible(
        find.byKey(const Key('badge-generate-quick-25')),
      );
      await tester.tap(find.byKey(const Key('badge-generate-quick-25')));
      await tester.pumpAndSettle();
      expect(find.text('Générer 25 badges'), findsOneWidget);
      await tester.ensureVisible(
        find.byKey(const Key('badge-generate-submit')),
      );
      await tester.tap(find.byKey(const Key('badge-generate-submit')));
      await tester.pumpAndSettle();
      expect(badges.calls, contains('create e1 25'));
      expect(badges.created, hasLength(25));
      expect(
        badges.created.every(
          (d) => d.holderName == null && d.categoryId == 'cat-staff',
        ),
        isTrue,
      );
      expect(find.text('25 badges Staff générés'), findsOneWidget);
      expect(find.text('Badge n° 4'), findsOneWidget);
      expect(
        tester.widget<Text>(find.byKey(const Key('badges-stat-active'))).data,
        '27',
      );
    });

    testWidgets('B7 → B3 : nom ajouté plus tard à un badge sans nom', (
      tester,
    ) async {
      badges.badgeLists['e1']!.add(
        accessBadge(id: 'b9', number: 9, holderName: null, jobTitle: null),
      );
      await pumpApp(tester, route: AppRoutes.badge('e1', 'b9'));
      expect(find.text('Badge n° 9'), findsWidgets);
      await tester.ensureVisible(find.byKey(const Key('badge-edit')));
      await tester.tap(find.byKey(const Key('badge-edit')));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.byKey(const Key('badge-form-name')),
        'Moussa Traoré',
      );
      await tester.ensureVisible(find.byKey(const Key('badge-form-submit')));
      await tester.tap(find.byKey(const Key('badge-form-submit')));
      await tester.pumpAndSettle();
      expect(badges.updates.single.$2, {'holder_name': 'Moussa Traoré'});
      expect(find.text('Moussa Traoré'), findsOneWidget);
    });

    testWidgets('B2 : sans catégorie, en créer une', (tester) async {
      badges = FakeBadgeRepository();
      await openBadges(tester);
      expect(find.byKey(const Key('badges-no-category')), findsOneWidget);
      // Pas de « Émettre » sans catégorie de badges.
      expect(find.byKey(const Key('tickets-issue')), findsNothing);
      await tester.tap(find.byKey(const Key('badges-first-category')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('badge-categories-add')));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.byKey(const Key('badge-category-name')),
        'Sécurité',
      );
      await tester.tap(find.byKey(const Key('badge-category-color-4')));
      await tester.tap(find.byKey(const Key('badge-category-photo')));
      await tester.pumpAndSettle();
      await tester.ensureVisible(
        find.byKey(const Key('badge-category-submit')),
      );
      await tester.tap(find.byKey(const Key('badge-category-submit')));
      await tester.pumpAndSettle();
      expect(badges.calls, contains('createCategory e1 Sécurité #B02A37 true'));
      expect(find.text('Sécurité'), findsOneWidget);
      expect(find.textContaining('photo obligatoire'), findsOneWidget);

      // Même nom : message dans la feuille.
      await tester.tap(find.byKey(const Key('badge-categories-add')));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.byKey(const Key('badge-category-name')),
        'sécurité',
      );
      await tester.ensureVisible(
        find.byKey(const Key('badge-category-submit')),
      );
      await tester.tap(find.byKey(const Key('badge-category-submit')));
      await tester.pumpAndSettle();
      expect(find.text('Une catégorie porte déjà ce nom.'), findsOneWidget);
    });

    testWidgets('B3 : créer un badge avec une photo cadrée', (tester) async {
      final bytes = _photoBytes();
      await openBadges(
        tester,
        extra: [
          badgePhotoPickerProvider.overrideWithValue(
            (source) async => CoverImage(bytes: bytes, mimeType: 'image/jpeg'),
          ),
        ],
      );
      await tester.tap(find.byKey(const Key('tickets-issue')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('badges-create')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('badge-form-category-cat-press')));
      await tester.pumpAndSettle();
      expect(
        find.text('Photo obligatoire pour cette catégorie.'),
        findsOneWidget,
      );
      await tester.enterText(
        find.byKey(const Key('badge-form-name')),
        '  Fatou   Diallo ',
      );
      await tester.enterText(find.byKey(const Key('badge-form-job')), 'Photo');
      await tester.enterText(
        find.byKey(const Key('badge-form-phone')),
        '70 11 22 33',
      );
      // Sans photo : refusé dans l'écran.
      await tester.ensureVisible(find.byKey(const Key('badge-form-submit')));
      await tester.tap(find.byKey(const Key('badge-form-submit')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('badge-form-error')), findsOneWidget);
      expect(badges.calls.where((c) => c.startsWith('create ')), isEmpty);

      await tester.ensureVisible(find.byKey(const Key('badge-form-photo')));
      await tester.tap(find.byKey(const Key('badge-form-photo')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('cover-source-gallery')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('badge-crop-area')), findsOneWidget);
      await tester.drag(
        find.byKey(const Key('badge-crop-area')),
        const Offset(-40, 0),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('badge-crop-done')));
      await tester.pumpAndSettle();
      expect(find.text('Changer la photo'), findsOneWidget);

      await tester.ensureVisible(find.byKey(const Key('badge-form-submit')));
      await tester.tap(find.byKey(const Key('badge-form-submit')));
      await tester.pumpAndSettle();
      expect(badges.calls, containsAll(['uploadPhoto e1', 'create e1 1']));
      final draft = badges.created.single;
      expect(draft.holderName, 'Fatou Diallo');
      expect(draft.jobTitle, 'Photo');
      expect(draft.phone, '+22670112233');
      expect(draft.categoryId, 'cat-press');
      expect(draft.photoPath, 'org-test/e1/photo-1.jpg');
      expect(find.byKey(const Key('badge-created')), findsOneWidget);
      expect(find.byKey(const Key('badges-list')), findsOneWidget);
    });

    testWidgets('B7 : fiche, passages, révoquer puis réémettre', (
      tester,
    ) async {
      await pumpApp(tester, route: AppRoutes.badge('e1', 'b1'));
      expect(find.byKey(const Key('badge-detail')), findsOneWidget);
      expect(find.text('Awa Ouédraogo'), findsOneWidget);
      expect(find.textContaining('3 passages, dont 2'), findsOneWidget);
      expect(find.byKey(const Key('badge-passage-p2')), findsOneWidget);
      expect(find.text('Entrée presse'), findsOneWidget);

      await tester.ensureVisible(find.byKey(const Key('badge-revoke')));
      await tester.tap(find.byKey(const Key('badge-revoke')));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.byKey(const Key('badge-reason-field')),
        'Oublié au bar',
      );
      await tester.tap(find.byKey(const Key('badge-reason-submit')));
      await tester.pumpAndSettle();
      expect(badges.calls, contains('revoke b1 Oublié au bar'));
      expect(find.byKey(const Key('badge-revoked-banner')), findsOneWidget);
      expect(find.text('Oublié au bar'), findsOneWidget);
      expect(find.byKey(const Key('badge-edit')), findsNothing);

      await tester.ensureVisible(find.byKey(const Key('badge-reissue')));
      await tester.tap(find.byKey(const Key('badge-reissue')));
      await tester.pumpAndSettle();
      expect(badges.calls, contains('reissue b1 -'));
      expect(find.byKey(const Key('badge-reissued')), findsOneWidget);
      // Nouvelle fiche : badge n° 4, actif.
      expect(find.textContaining('Badge n° 4'), findsOneWidget);
      expect(find.byKey(const Key('badge-revoke')), findsOneWidget);
    });

    testWidgets('B7 → B3 : modifier la fonction', (tester) async {
      await pumpApp(tester, route: AppRoutes.badge('e1', 'b2'));
      await tester.ensureVisible(find.byKey(const Key('badge-edit')));
      await tester.tap(find.byKey(const Key('badge-edit')));
      await tester.pumpAndSettle();
      expect(find.text('Ibrahim Kaboré'), findsOneWidget);
      await tester.enterText(
        find.byKey(const Key('badge-form-job')),
        'Lumière',
      );
      await tester.ensureVisible(find.byKey(const Key('badge-form-submit')));
      await tester.tap(find.byKey(const Key('badge-form-submit')));
      await tester.pumpAndSettle();
      expect(badges.updates.single.$2, {'job_title': 'Lumière'});
      expect(find.byKey(const Key('badge-saved')), findsOneWidget);
      expect(find.text('Lumière · Sono Plus'), findsOneWidget);
    });
  });
}
