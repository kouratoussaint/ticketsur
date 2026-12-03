import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ticketsur/app/filter_requests.dart';
import 'package:ticketsur/app/remembered_filters.dart';
import 'package:ticketsur/app/routes.dart';
import 'package:ticketsur/features/tickets/application/ticket_providers.dart';
import 'package:ticketsur/l10n/l10n.dart';

/// Volets de l'onglet Tickets (ADR 0069) : la billetterie d'un événement
/// réunit ses tickets, ses invitations et ses badges d'accès.
enum TicketsVolet {
  tickets,
  invitations,
  badges;

  /// Filtre des catégories de tickets : faux = tickets, vrai = invitations.
  bool? get invitation => switch (this) {
    TicketsVolet.tickets => false,
    TicketsVolet.invitations => true,
    TicketsVolet.badges => null,
  };
}

/// Volet demandé par un autre écran (Accueil, fiche d'un événement, ancienne
/// adresse des badges), appliqué même si l'onglet est déjà ouvert.
final NotifierProvider<
  FilterRequestController<TicketsVolet>,
  FilterRequest<TicketsVolet>?
>
ticketsVoletRequestProvider =
    NotifierProvider<
      FilterRequestController<TicketsVolet>,
      FilterRequest<TicketsVolet>?
    >(FilterRequestController<TicketsVolet>.new);

/// Ouvre l'onglet Tickets sur [volet] de l'événement [eventId] (celui déjà
/// choisi si [eventId] est nul).
void openTicketsVolet(
  BuildContext context,
  WidgetRef ref,
  String? eventId,
  TicketsVolet volet,
) {
  if (eventId != null) {
    ref.read(selectedTicketEventProvider.notifier).eventId = eventId;
  }
  ref.read(rememberedFiltersProvider).write('tickets.volet', volet.name);
  ref.read(ticketsVoletRequestProvider.notifier).request(volet);
  context.go(AppRoutes.tickets);
}

/// « Émettre » depuis l'Accueil : choix du volet, puis l'onglet Tickets.
Future<void> chooseTicketsVolet(BuildContext context, WidgetRef ref) async {
  final l10n = context.l10n;
  final volet = await showModalBottomSheet<TicketsVolet>(
    context: context,
    useRootNavigator: true,
    showDragHandle: true,
    builder: (sheet) => SafeArea(
      child: SingleChildScrollView(
        key: const Key('issue-kind-sheet'),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Text(
                l10n.homeQuickIssue,
                style: Theme.of(sheet).textTheme.titleLarge,
              ),
            ),
            const SizedBox(height: 8),
            for (final (volet, icon, title, body) in [
              (
                TicketsVolet.tickets,
                Icons.confirmation_number_rounded,
                l10n.ticketsVoletTickets,
                l10n.issueKindTicketsBody,
              ),
              (
                TicketsVolet.invitations,
                Icons.card_giftcard_rounded,
                l10n.ticketsVoletInvitations,
                l10n.issueKindInvitationsBody,
              ),
              (
                TicketsVolet.badges,
                Icons.badge_rounded,
                l10n.ticketsVoletBadges,
                l10n.issueKindBadgesBody,
              ),
            ])
              ListTile(
                key: Key('issue-kind-${volet.name}'),
                leading: Icon(icon),
                title: Text(title),
                subtitle: Text(body),
                onTap: () => Navigator.of(sheet).pop(volet),
              ),
          ],
        ),
      ),
    ),
  );
  if (volet == null || !context.mounted) return;
  openTicketsVolet(context, ref, null, volet);
}
