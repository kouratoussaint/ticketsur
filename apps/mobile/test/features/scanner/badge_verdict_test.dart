import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ticketsur/design_system/ticketsur_colors.dart';
import 'package:ticketsur/design_system/ticketsur_theme.dart';
import 'package:ticketsur/features/badges/application/badge_providers.dart';
import 'package:ticketsur/features/badges/domain/badge.dart';
import 'package:ticketsur/features/scanner/domain/scan_post.dart';
import 'package:ticketsur/features/scanner/domain/scan_verdict.dart';
import 'package:ticketsur/features/scanner/presentation/scan_verdict_view.dart';

import '../../helpers/contrast_audit.dart';
import '../../helpers/fake_badge_repository.dart';
import '../../helpers/fake_scan_repository.dart';
import '../../helpers/pump_app.dart';

/// Badges d'accès au contrôle (B9, B10 ; ADR 0066).
void main() {
  ScanVerdict parse(Map<String, Object?> json) =>
      ScanVerdict.fromServer(json, expectedRequestId: 'r1');

  group('lecture de la réponse', () {
    test('badge accepté : identité, passage du jour, période', () {
      final verdict = parse(badgeScanResponse('r1', 'accepted', passage: 3));
      expect(verdict.result, ScanResult.accepted);
      expect(verdict.isBadge, isTrue);
      expect(verdict.validationId, 'passage-1');
      final badge = verdict.badge!;
      expect(badge.holderName, 'Awa Ouédraogo');
      expect(badge.number, 7);
      expect(badge.passage, 3);
      expect(badge.category, 'Staff');
      expect(badge.photoPath, 'org/e1/photo.jpg');
      expect(badge.validFrom, const BadgeDay(2030, 6, 1));
      expect(badge.validUntil, const BadgeDay(2030, 6, 3));
    });

    test('badge révoqué : date et motif', () {
      final verdict = parse(
        badgeScanResponse(
          'r1',
          'revoked',
          revokedAt: '2030-06-02T14:05:00Z',
          revokedReason: 'Badge perdu',
        ),
      );
      expect(verdict.result, ScanResult.revoked);
      expect(verdict.badge!.revokedAt, DateTime.utc(2030, 6, 2, 14, 5));
      expect(verdict.badge!.revokedReason, 'Badge perdu');
    });

    test('autre événement : badge reconnu, rien de son titulaire', () {
      final verdict = parse(
        badgeScanResponse('r1', 'wrong_event', withBadge: false),
      );
      expect((verdict.isBadge, verdict.badge), (true, null));
    });

    test('ticket : pas un badge', () {
      final verdict = parse(scanResponse('r1', 'accepted', validationId: 'v'));
      expect((verdict.isBadge, verdict.badge), (false, null));
    });

    test('accepté sans passage enregistré : jamais vert', () {
      final json = badgeScanResponse('r1', 'accepted', passage: 1)
        ..remove('validation_id');
      expect(parse(json).result, ScanResult.unavailable);
    });

    test('historique : passage de badge reconnu (colonne kind)', () {
      final scan = RecentScan.fromJson(const {
        'id': 's1',
        'server_time': '2030-06-01T20:00:00Z',
        'outcome': 'accepted',
        'public_reference': 'TB-AB12-CD34',
        'category_name': 'Staff',
        'kind': 'badge',
      });
      expect(scan.isBadge, isTrue);
      expect(
        RecentScan.fromJson(const {
          'id': 's2',
          'server_time': '2030-06-01T20:00:00Z',
          'outcome': 'accepted',
        }).isBadge,
        isFalse,
      );
    });
  });

  group('écran du verdict', () {
    late FakeBadgeRepository badges;

    setUp(() => badges = FakeBadgeRepository());

    Future<void> pump(
      WidgetTester tester,
      Map<String, Object?> json, {
      ThemeData? theme,
    }) async {
      await tester.pumpApp(
        ProviderScope(
          overrides: [badgeRepositoryProvider.overrideWithValue(badges)],
          child: ScanVerdictView(verdict: parse(json), onNext: () {}),
        ),
        theme: theme,
      );
      await tester.pumpAndSettle();
    }

    Color background(WidgetTester tester) => tester
        .widget<Material>(
          find
              .descendant(
                of: find.byType(ScanVerdictView),
                matching: find.byType(Material),
              )
              .first,
        )
        .color!;

    testWidgets('B9 accepté : vert, grande photo, nom, catégorie, passage', (
      tester,
    ) async {
      await pump(tester, badgeScanResponse('r1', 'accepted', passage: 3));
      expect(find.text('ACCÈS AUTORISÉ'), findsOneWidget);
      expect(find.text('Badge valide — accès autorisé'), findsOneWidget);
      expect(find.byKey(const Key('verdict-badge')), findsOneWidget);
      expect(find.text('STAFF'), findsOneWidget);
      expect(find.text('Awa Ouédraogo'), findsOneWidget);
      expect(find.text('Régie · Sono Plus'), findsOneWidget);
      expect(find.byKey(const Key('verdict-badge-photo')), findsOneWidget);
      expect(
        find.text('Comparez la photo au visage du porteur.'),
        findsOneWidget,
      );
      // Adresse signée demandée pour la photo ; le faux dépôt n'en donne pas.
      expect(badges.photoRequests, ['org/e1/photo.jpg']);
      expect(find.text('Photo indisponible'), findsOneWidget);
      expect(
        find.text("Passage n° 3 aujourd'hui · Entrée Nord"),
        findsOneWidget,
      );
      expect(find.text('Réf. TB-AB12-CD34 · n° 7'), findsOneWidget);
      expect(background(tester), TicketSurColors.success);
    });

    testWidgets('B9 sans photo : mention, aucune adresse demandée', (
      tester,
    ) async {
      await pump(
        tester,
        badgeScanResponse('r1', 'accepted', passage: 1, photoPath: null),
      );
      expect(find.text('Pas de photo sur ce badge'), findsOneWidget);
      expect(badges.photoRequests, isEmpty);
    });

    testWidgets('badge sans nom : « Badge n° 7 »', (tester) async {
      await pump(
        tester,
        badgeScanResponse('r1', 'accepted', passage: 1, holderName: null),
      );
      expect(
        tester.widget<Text>(find.byKey(const Key('verdict-badge-name'))).data,
        'Badge n° 7',
      );
    });

    testWidgets('B10 révoqué : rouge, date, motif, consigne, sans photo', (
      tester,
    ) async {
      await pump(
        tester,
        badgeScanResponse(
          'r1',
          'revoked',
          revokedAt: '2030-06-02T14:05:00Z',
          revokedReason: 'Badge perdu',
        ),
      );
      expect(find.text('ACCÈS REFUSÉ'), findsOneWidget);
      expect(find.text('Badge révoqué'), findsOneWidget);
      expect(find.text('Awa Ouédraogo'), findsOneWidget);
      expect(find.text('STAFF'), findsOneWidget);
      expect(find.text('Révoqué le 2 juin à 14:05'), findsOneWidget);
      expect(find.text('Motif : Badge perdu'), findsOneWidget);
      expect(
        find.text("Retenez le badge et prévenez l'organisateur."),
        findsOneWidget,
      );
      expect(find.byKey(const Key('verdict-badge-photo')), findsNothing);
      expect(background(tester), TicketSurColors.error);
    });

    testWidgets('hors période : rouge, période de validité', (tester) async {
      await pump(tester, badgeScanResponse('r1', 'expired'));
      expect(find.text('Badge hors de sa période de validité'), findsOneWidget);
      expect(find.text('Du 1 juin au 3 juin'), findsOneWidget);
      expect(
        find.text("Le titulaire doit voir l'organisateur."),
        findsOneWidget,
      );
      expect(background(tester), TicketSurColors.error);
    });

    testWidgets('autre événement et inconnu : aucune carte', (tester) async {
      await pump(
        tester,
        badgeScanResponse('r1', 'wrong_event', withBadge: false),
      );
      expect(find.text("Badge d'un autre événement"), findsOneWidget);
      expect(find.byKey(const Key('verdict-badge')), findsNothing);

      await pump(
        tester,
        badgeScanResponse('r1', 'not_found', withBadge: false),
      );
      expect(find.text('Badge inconnu'), findsOneWidget);
    });

    testWidgets('annoncé à TalkBack avec le titulaire', (tester) async {
      final handle = tester.ensureSemantics();
      await pump(tester, badgeScanResponse('r1', 'accepted', passage: 2));
      final node = tester.getSemantics(
        find
            .ancestor(
              of: find.byKey(const Key('verdict-title')),
              matching: find.byType(Semantics),
            )
            .first,
      );
      expect(
        node.label,
        startsWith(
          'ACCÈS AUTORISÉ. Badge valide — accès autorisé. Awa Ouédraogo. '
          'Régie · Sono Plus. Staff',
        ),
      );
      handle.dispose();
    });

    for (final (label, theme) in [
      ('clair', TicketSurTheme.light()),
      ('sombre', TicketSurTheme.dark()),
    ]) {
      for (final result in ['accepted', 'revoked', 'expired']) {
        testWidgets('contrastes ($label, $result)', (tester) async {
          await pump(
            tester,
            badgeScanResponse(
              'r1',
              result,
              passage: 1,
              revokedAt: '2030-06-02T14:05:00Z',
              revokedReason: 'Perdu',
            ),
            theme: theme,
          );
          expect(auditContrast(tester), isEmpty);
        });
      }
    }

    testWidgets('reste lisible à 200 % de taille de texte', (tester) async {
      tester.view.physicalSize = const Size(720, 1280);
      tester.view.devicePixelRatio = 2;
      tester.platformDispatcher.textScaleFactorTestValue = 2;
      addTearDown(tester.view.reset);
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      await pump(tester, badgeScanResponse('r1', 'accepted', passage: 1));
      expect(tester.takeException(), isNull);
      expect(find.text('ACCÈS AUTORISÉ'), findsOneWidget);
    });
  });
}
