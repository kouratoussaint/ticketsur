import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:ticketsur/features/admin/domain/admin.dart';
import 'package:ticketsur/features/auth/domain/auth_repository.dart';
import 'package:ticketsur/features/badges/domain/badge.dart';
import 'package:ticketsur/features/catalog/domain/catalog.dart';
import 'package:ticketsur/features/events/domain/event.dart';
import 'package:ticketsur/features/events/domain/event_setup.dart';
import 'package:ticketsur/features/favorites/application/favorites_providers.dart';
import 'package:ticketsur/features/moderation/domain/moderation.dart';
import 'package:ticketsur/features/organizations/domain/organization.dart';
import 'package:ticketsur/features/support/domain/support.dart';
import 'package:ticketsur/features/team/domain/team.dart';
import 'package:ticketsur/features/tickets/domain/ticket.dart';

import 'app_harness.dart';
import 'fake_admin_repository.dart';
import 'fake_audience_repository.dart';
import 'fake_auth_repository.dart';
import 'fake_badge_repository.dart';
import 'fake_billing_admin_repository.dart';
import 'fake_billing_repository.dart';
import 'fake_catalog_repository.dart';
import 'fake_closed_org_repository.dart';
import 'fake_dashboard_repository.dart';
import 'fake_event_repository.dart';
import 'fake_event_setup_repository.dart';
import 'fake_moderation_repository.dart';
import 'fake_organization_repository.dart';
import 'fake_support_repository.dart';
import 'fake_team_repository.dart';
import 'fake_ticket_repository.dart';
import 'fake_wallet_repository.dart';

/// Données de démonstration communes à l'audit des contrastes et aux
/// captures de référence (lot 4-9) : une structure, un événement par état,
/// un ticket par état, la console remplie. [mode] : `light` ou `dark`.
Future<List<Override>> showcaseOverrides({
  required bool signedIn,
  required String mode,
  String language = 'fr',
  String textSize = 'normal',
  bool closedOrgs = false,
}) async {
  final tickets = [
    for (final (i, status) in TicketStatus.values.indexed)
      TicketSummary(
        id: 'tk-$i',
        reference: 'TS-AAAA-000$i',
        categoryName: i.isEven ? 'VIP' : 'Invités',
        isInvitation: i.isOdd,
        status: status,
        issuedAt: DateTime.utc(2030, 1, 1, 12),
        revokedAt: status == TicketStatus.revoked
            ? DateTime.utc(2030, 1, 2)
            : null,
        holder: i == 0 ? const TicketHolder(name: 'Awa') : TicketHolder.none,
      ),
  ];
  final events = [
    for (final (i, status) in EventStatus.values.indexed)
      testEvent(
        id: 'e$i',
        title: 'Événement ${status.name}',
        status: status,
        city: 'Ouagadougou',
      ),
  ];
  return await appOverrides(
    // Passages des badges au tableau de bord : audit seulement.
    badges: _showcaseBadges(stats: closedOrgs),
    // Équipe avec activité (audit seulement : les captures n'en ont pas).
    team: closedOrgs ? _showcaseTeam() : null,
    // Structure fermée (audit seulement : les captures n'en ont pas).
    closedOrgs: closedOrgs
        ? FakeClosedOrgRepository(
            organizations: [closedOrganization()],
            events: {
              'org-closed': [closedEvent()],
            },
          )
        : null,
    auth: FakeAuthRepository(
      user: signedIn
          ? const AuthUser(id: 'u1', email: 'chef@exemple.bf')
          : null,
    ),
    catalog: _showcaseCatalog(
      [
        publicEvent(id: 'p1', minPrice: 2000),
        publicEvent(
          id: 'p2',
          title: 'Finale inter-quartiers',
          kind: EventKind.sport,
          minPrice: 0,
        ),
        for (final (i, kind) in EventKind.values.indexed)
          publicEvent(id: 'k$i', title: 'Événement $i', kind: kind),
      ],
      {
        'p1': PublicEventDetail(
          summary: publicEvent(id: 'p1', minPrice: 2000),
          description: 'Trois formations en plein air.',
          publicPhone: '+22670112233',
          organizationId: 'org-public',
          categories: const [
            (name: 'Standard', price: 2000),
            (name: 'VIP', price: null),
          ],
        ),
      },
    ),
    organizations: FakeOrganizationRepository([testOrganization]),
    events: FakeEventRepository(events),
    setup: FakeEventSetupRepository(
      categories: const [
        TicketCategory(
          id: 'c1',
          eventId: 'e2',
          name: 'VIP',
          capacity: 50,
          issued: 10,
          redeemed: 4,
        ),
        TicketCategory(
          id: 'c2',
          eventId: 'e2',
          name: 'Invités',
          isInvitation: true,
        ),
      ],
    ),
    tickets: FakeTicketRepository(tickets),
    dashboard: FakeDashboardRepository(),
    audience: FakeAudienceRepository(
      views: audienceSeries(total: 380, recent: 124),
      followers: audienceSeries(),
    ),
    moderation: FakeModerationRepository(
      open: [
        reportGroup(
          count: 3,
          reasons: {ReportReason.scam: 2, ReportReason.misleading: 1},
          comments: [
            (comment: 'Numéro injoignable', at: DateTime.utc(2030, 5, 31, 18)),
          ],
        ),
      ],
    ),
    billingAdmin: FakeBillingAdminRepository(billing: sampleAdminBilling()),
    billing: FakeBillingRepository(billing: sampleMyBilling()),
    admin: FakeAdminRepository(
      admin: true,
      accounts: [
        adminAccount(admin: true),
        adminAccount(id: 'u3', active: false, reason: 'Abus'),
        adminAccount(id: 'u4', due: true),
        adminAccount(id: 'u5', deleted: true),
      ],
      organizations: [
        adminOrganization(),
        adminOrganization(
          id: 'o2',
          name: 'Faso Gala',
          active: false,
          reason: 'Fraude signalée',
        ),
      ],
      events: [
        adminEvent(),
        adminEvent(
          id: 'p2',
          title: 'Soirée retirée',
          blocked: true,
          reason: 'Contenu trompeur',
        ),
      ],
      audit: [
        AuditEntry(
          id: 'a1',
          createdAt: DateTime.utc(2030, 6, 1, 10),
          action: 'admin.event_moderated',
          resourceType: 'event',
          organizationName: 'Kwabo Événements',
          actorName: 'Toussaint',
          details: const {'blocked': true},
        ),
      ],
    ),
    support: FakeSupportRepository(
      requests: [
        supportRequest(unread: true, requesterName: 'Awa Ouédraogo'),
        supportRequest(
          id: 'r2',
          subject: 'Question sur un paiement',
          status: SupportStatus.answered,
        ),
        supportRequest(
          id: 'r3',
          subject: 'Ancienne demande',
          status: SupportStatus.closed,
        ),
      ],
    )..adminMode = true,
    announcements: FakeAnnouncementRepository(
      mine: [
        announcement(),
        announcement(id: 'a2', title: 'Coupure prévue', important: true),
      ],
      all: [
        announcement(important: true),
        announcement(id: 'a2', active: false),
      ],
    ),
    wallet: FakeWalletRepository(
      mine: [
        walletRow(),
        walletRow(id: 'w2', status: TicketStatus.redeemed),
      ],
    ),
    preferences: {
      'appearance.theme_mode': mode,
      'appearance.language': language,
      'appearance.text_size': textSize,
      favoritesPreferenceKey:
          '[{"id":"p1","title":"Soirée Afro-Jazz","kind":"concert", '
          '"starts_at":"2030-06-20T20:00:00Z",'
          '"ends_at":"2030-06-21T00:00:00Z",'
          '"timezone":"Africa/Ouagadougou","venue":"Jardin",'
          '"city":"Ouagadougou","cover_url":null,'
          '"organization_name":"Kwabo","min_price":2000},'
          '{"id":"p0","title":"Gala passé","kind":"gala", '
          '"starts_at":"2020-06-20T20:00:00Z",'
          '"ends_at":"2020-06-21T00:00:00Z",'
          '"timezone":"Africa/Ouagadougou","venue":null,'
          '"city":"Bobo-Dioulasso","cover_url":null,'
          '"organization_name":"Kwabo","min_price":null}]',
    },
  );
}

/// Catalogue de démonstration, avec la page publique d'une structure.
FakeCatalogRepository _showcaseCatalog(
  List<PublicEventSummary> events,
  Map<String, PublicEventDetail> details,
) => FakeCatalogRepository(events, details)
  ..organizations['org-public'] = PublicOrganization(
    id: 'org-public',
    name: 'Faso Live',
    city: 'Ouagadougou',
    publicPhone: '+22670112233',
    createdAt: DateTime.utc(2026, 3, 2),
    pastEvents: 4,
    followers: 128,
    description: 'Concerts, festivals et soirées à Ouagadougou depuis 2015.',
    facebookUrl: 'https://www.facebook.com/fasolive',
    instagramUrl: 'https://www.instagram.com/fasolive',
    events: events.take(2).toList(),
  );

/// Équipe de démonstration : la propriétaire et un contrôleur actif.
FakeTeamRepository _showcaseTeam() =>
    FakeTeamRepository(
        members: const [
          TeamMember(
            userId: 'u1',
            displayName: 'Awa Ouédraogo',
            role: MemberRole.owner,
            active: true,
            email: 'chef@exemple.bf',
          ),
          TeamMember(
            userId: 'u-ctl',
            displayName: 'Issa Kaboré',
            role: MemberRole.controller,
            active: true,
            email: 'issa@exemple.bf',
          ),
        ],
      )
      ..activities['u-ctl'] = MemberActivity(
        validated: 245,
        validated30d: 37,
        eventsWorked: 4,
        lastValidatedAt: DateTime.utc(2030, 6, 20, 21, 5),
        assignments: [
          (
            eventId: 'e1',
            eventTitle: 'Gala de fin d’année',
            status: EventStatus.published,
            startsAt: DateTime.utc(2030, 7, 1, 19),
            endsAt: DateTime.utc(2030, 7, 1, 23),
            timezone: 'Africa/Ouagadougou',
            checkpointName: 'Porte Nord',
          ),
        ],
      );

/// Badges d'accès de l'événement en cours (e2).
FakeBadgeRepository _showcaseBadges({bool stats = false}) {
  final repository = FakeBadgeRepository(
    categories: {
      'e2': [
        badgeCategory(),
        badgeCategory(
          id: 'cat-press',
          name: 'Presse',
          color: '#1F4FB8',
          photoRequired: true,
        ),
        badgeCategory(id: 'cat-artist', name: 'Artiste', color: '#5B21B6'),
      ],
    },
    badges: {
      'e2': [
        accessBadge(passages: 4, passagesToday: 2),
        accessBadge(
          id: 'b2',
          number: 2,
          categoryId: 'cat-press',
          holderName: 'Ibrahim Kaboré',
          jobTitle: 'Photographe',
          company: 'Radio Kpz',
        ),
        accessBadge(
          id: 'b3',
          number: 3,
          categoryId: 'cat-artist',
          holderName: 'Fatou Diallo',
          status: BadgeStatus.revoked,
          revokedReason: 'Badge perdu',
        ),
        // Badge sans nom, généré en lot (ADR 0065).
        accessBadge(id: 'b4', number: 4, holderName: null, jobTitle: null),
      ],
    },
    passages: {
      'b1': [
        (
          id: 'p1',
          at: DateTime.utc(2030, 6, 20, 18, 5),
          day: const BadgeDay(2030, 6, 20),
          number: 1,
          checkpoint: 'Entrée artistes',
        ),
      ],
    },
    quotaLimit: 50,
  );
  if (stats) {
    repository.statsByEvent['e2'] = const BadgeStats(
      badges: 4,
      today: (passages: 7, people: 3, refused: 1),
      total: (passages: 18, people: 4, refused: 2),
      categories: [
        (
          id: 'cat-staff',
          name: 'Staff',
          color: '#006B5B',
          badges: 3,
          passagesToday: 5,
          peopleToday: 2,
          passages: 14,
        ),
        (
          id: 'cat-press',
          name: 'Presse',
          color: '#1F4FB8',
          badges: 1,
          passagesToday: 2,
          peopleToday: 1,
          passages: 4,
        ),
      ],
      doors: [
        (
          id: 'cp-artists',
          name: 'Entrée artistes',
          color: null,
          badges: 0,
          passagesToday: 7,
          peopleToday: 0,
          passages: 18,
        ),
      ],
    );
  }
  return repository;
}
