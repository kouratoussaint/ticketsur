import 'package:material_ui/material_ui.dart';
import 'package:ticketsur/features/badges/presentation/badge_design_page.dart';
import 'package:ticketsur/features/ticket_templates/presentation/template_pages.dart';
import 'package:ticketsur/l10n/l10n.dart';

/// « Modèles et designs » d'un événement (ADR 0069) : les modèles des
/// tickets et des invitations, et les designs des badges, sur une même page
/// à deux onglets.
class TemplatesAndDesignsPage extends StatelessWidget {
  const new({required this.eventId, this.initialIndex = 0, super.key});

  final String eventId;

  /// 0 : tickets et invitations ; 1 : badges.
  final int initialIndex;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return DefaultTabController(
      length: 2,
      initialIndex: initialIndex,
      child: Scaffold(
        appBar: AppBar(
          title: Text(l10n.templatesAndDesignsTitle),
          bottom: TabBar(
            tabs: [
              Tab(
                key: const Key('designs-tab-tickets'),
                text: l10n.templatesAndDesignsTickets,
              ),
              Tab(
                key: const Key('designs-tab-badges'),
                text: l10n.templatesAndDesignsBadges,
              ),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            TicketTemplatesPage(eventId: eventId, embedded: true),
            BadgeDesignPage(eventId: eventId, embedded: true),
          ],
        ),
      ),
    );
  }
}
