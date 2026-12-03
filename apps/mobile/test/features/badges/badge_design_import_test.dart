import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ticketsur/app/app.dart';
import 'package:ticketsur/app/routes.dart';
import 'package:ticketsur/features/auth/domain/auth_repository.dart';
import 'package:ticketsur/features/badges/domain/badge.dart';
import 'package:ticketsur/features/badges/domain/badge_import.dart';
import 'package:ticketsur/features/events/domain/event.dart';
import 'package:ticketsur/features/ticket_import/application/import_providers.dart';

import '../../helpers/app_harness.dart';
import '../../helpers/fake_auth_repository.dart';
import '../../helpers/fake_badge_repository.dart';
import '../../helpers/fake_event_repository.dart';

const _user = AuthUser(id: 'u1', email: 'chef@exemple.bf');

final List<BadgeCategory> _categories = [
  badgeCategory(),
  badgeCategory(id: 'cat-press', name: 'Presse', color: '#1F4FB8'),
];

void main() {
  group('plan d’import', () {
    test('en-têtes reconnus : prénom et nom, fonction, société, catégorie', () {
      final plan = buildBadgeImportPlan(
        [
          ['Liste des accréditations'],
          ['Prénom', 'Nom', 'Poste', 'Média', 'Tél.', 'Catégorie'],
          ['Awa', 'Ouédraogo', 'Régie', '', '70 11 22 33', 'staff'],
          ['Ibrahim', 'Kaboré', 'Journaliste', 'Radio Kpz', '', 'PRESSE'],
          ['', '', 'Son', '', '', ''],
          ['Kader', 'Sawadogo', '', '', '12', 'Staff'],
          ['Fatou', 'Diallo', '', '', '', 'Artiste'],
          ['Moussa', 'Traoré', '', '', '', ''],
        ],
        categories: _categories,
        defaultCategoryId: 'cat-press',
      );
      expect(plan.columns, {
        BadgeColumn.firstName,
        BadgeColumn.name,
        BadgeColumn.job,
        BadgeColumn.company,
        BadgeColumn.phone,
        BadgeColumn.category,
      });
      final drafts = plan.drafts;
      expect(drafts.map((d) => d.holderName), [
        'Awa Ouédraogo',
        'Ibrahim Kaboré',
        'Moussa Traoré',
      ]);
      expect(drafts.first.phone, '+22670112233');
      expect(drafts.first.categoryId, 'cat-staff');
      expect(drafts[1].company, 'Radio Kpz');
      expect(drafts[1].categoryId, 'cat-press');
      // Sans catégorie : celle par défaut.
      expect(drafts[2].categoryId, 'cat-press');
      expect(
        [for (final p in plan.problems) (p.line, p.problem)],
        [
          (5, BadgeRowProblem.nameMissing),
          (6, BadgeRowProblem.phoneInvalid),
          (7, BadgeRowProblem.categoryUnknown),
        ],
      );
    });

    test('sans en-tête : la première colonne remplie est le nom', () {
      final plan = buildBadgeImportPlan(
        [
          ['', 'Awa Ouédraogo'],
          ['', 'Ibrahim Kaboré'],
        ],
        categories: _categories,
        defaultCategoryId: 'cat-staff',
      );
      expect(plan.drafts.map((d) => d.holderName), [
        'Awa Ouédraogo',
        'Ibrahim Kaboré',
      ]);
    });

    test('informations affichées : valeurs par défaut complétées', () {
      expect(badgeFieldsOf(null)['personal_notice'], isFalse);
      expect(badgeFieldsOf({'seal': false})['seal'], isFalse);
      expect(badgeFieldsOf({'seal': false})['photo'], isTrue);
      expect(badgeDesignNumber({'kind': 'builtin', 'design': 11}), 11);
      expect(badgeDesignNumber({'kind': 'custom'}), isNull);
      expect(badgeDesignNumber(null), 1);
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
      ]);
      badges = FakeBadgeRepository(
        categories: {
          'e1': [..._categories],
        },
      );
    });

    Future<void> pumpApp(
      WidgetTester tester,
      String route, {
      PickedFile? file,
    }) async {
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
              importPicker: () async => file,
            ),
          ],
          child: const TicketSurApp(),
        ),
      );
      await tester.pumpAndSettle();
      GoRouter.of(tester.element(find.byType(NavigationBar))).go(route);
      await tester.pumpAndSettle();
    }

    testWidgets('B11 : design 11 et sceau masqué pour l’événement', (
      tester,
    ) async {
      await pumpApp(tester, AppRoutes.badgeDesign('e1'));
      expect(find.byKey(const Key('badge-design-preview')), findsOneWidget);
      // Nom et QR : toujours, interrupteurs bloqués.
      final name = tester.widget<SwitchListTile>(
        find.byKey(const Key('badge-field-name')),
      );
      expect((name.value, name.onChanged), (true, null));
      await tester.ensureVisible(find.byKey(const Key('badge-design-11')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('badge-design-11')));
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.byKey(const Key('badge-field-seal')));
      await tester.tap(find.byKey(const Key('badge-field-seal')));
      await tester.ensureVisible(
        find.byKey(const Key('badge-field-category_name')),
      );
      await tester.tap(find.byKey(const Key('badge-field-category_name')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('badge-field-warning')), findsOneWidget);
      await tester.ensureVisible(find.byKey(const Key('badge-design-save')));
      await tester.tap(find.byKey(const Key('badge-design-save')));
      await tester.pumpAndSettle();
      final saved = badges.designs.single;
      expect(saved.$2, isNull);
      expect(saved.$3, {'kind': 'builtin', 'design': 11});
      expect(saved.$4!['seal'], isFalse);
      expect(saved.$4!['category_name'], isFalse);
      expect(saved.$4!['photo'], isTrue);
      expect(find.byKey(const Key('badge-design-saved')), findsOneWidget);
    });

    testWidgets(
      'B11 : design propre à une catégorie, puis retour à l’événement',
      (tester) async {
        await pumpApp(tester, AppRoutes.badgeDesign('e1'));
        await tester.tap(find.byKey(const Key('badge-design-scope-cat-press')));
        await tester.pumpAndSettle();
        final inherit = find.byKey(const Key('badge-design-inherit'));
        expect(tester.widget<SwitchListTile>(inherit).value, isTrue);
        // Comme l'événement : choix bloqués.
        await tester.ensureVisible(find.byKey(const Key('badge-design-12')));
        await tester.pumpAndSettle();
        await tester.tap(find.byKey(const Key('badge-design-12')));
        await tester.pumpAndSettle();
        await tester.ensureVisible(inherit);
        await tester.pumpAndSettle();
        await tester.tap(inherit);
        await tester.pumpAndSettle();
        await tester.ensureVisible(find.byKey(const Key('badge-design-12')));
        await tester.pumpAndSettle();
        await tester.tap(find.byKey(const Key('badge-design-12')));
        await tester.pumpAndSettle();
        await tester.ensureVisible(find.byKey(const Key('badge-design-save')));
        await tester.tap(find.byKey(const Key('badge-design-save')));
        await tester.pumpAndSettle();
        expect(badges.designs.last.$2, 'cat-press');
        expect(badges.designs.last.$3, {'kind': 'builtin', 'design': 12});

        // Le message de confirmation couvre le bas de l'écran : attendre.
        await tester.pump(const Duration(seconds: 6));
        await tester.pumpAndSettle();
        await tester.ensureVisible(inherit);
        await tester.pumpAndSettle();
        expect(tester.widget<SwitchListTile>(inherit).value, isFalse);
        await tester.tap(inherit);
        await tester.pumpAndSettle();
        await tester.ensureVisible(find.byKey(const Key('badge-design-save')));
        await tester.tap(find.byKey(const Key('badge-design-save')));
        await tester.pumpAndSettle();
        expect(badges.designs, hasLength(2));
        expect((badges.designs.last.$3, badges.designs.last.$4), (null, null));
      },
    );

    testWidgets('import : aperçu, erreurs, création des badges', (
      tester,
    ) async {
      final csv = [
        'Nom et prénom;Fonction;Société;Catégorie',
        'Awa Ouédraogo;Régie;Sono Plus;Staff',
        'Ibrahim Kaboré;Photographe;Radio Kpz;Presse',
        ';Son;;',
      ].join('\r\n');
      await pumpApp(
        tester,
        AppRoutes.badges('e1'),
        file: (name: 'equipe.csv', bytes: utf8.encode(csv)),
      );
      await tester.tap(find.byKey(const Key('tickets-issue')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('badges-import')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('badge-import-pick')));
      await tester.pumpAndSettle();
      expect(find.text('2 badges prêts'), findsOneWidget);
      expect(find.byKey(const Key('badge-import-problem-4')), findsOneWidget);
      expect(find.text('Ibrahim Kaboré'), findsOneWidget);
      await tester.ensureVisible(find.byKey(const Key('badge-import-submit')));
      await tester.tap(find.byKey(const Key('badge-import-submit')));
      await tester.pumpAndSettle();
      expect(badges.calls, contains('create e1 2'));
      expect(
        badges.created.map((d) => (d.holderName, d.categoryId, d.company)),
        [
          ('Awa Ouédraogo', 'cat-staff', 'Sono Plus'),
          ('Ibrahim Kaboré', 'cat-press', 'Radio Kpz'),
        ],
      );
      expect(find.byKey(const Key('badge-import-done')), findsOneWidget);
      expect(find.byKey(const Key('badge-b-100')), findsOneWidget);
    });

    testWidgets('import : quota du pack dépassé, création bloquée', (
      tester,
    ) async {
      badges.quotaLimit = 1;
      await pumpApp(
        tester,
        AppRoutes.badgeImport('e1'),
        file: (
          name: 'equipe.csv',
          bytes: utf8.encode('Nom\r\nAwa Ouédraogo\r\nIbrahim Kaboré'),
        ),
      );
      await tester.tap(find.byKey(const Key('badge-import-pick')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('badge-import-quota')), findsOneWidget);
      final submit = find.byKey(const Key('badge-import-submit'));
      await tester.ensureVisible(submit);
      await tester.tap(submit);
      await tester.pumpAndSettle();
      expect(badges.calls.where((c) => c.startsWith('create ')), isEmpty);
    });
  });
}
