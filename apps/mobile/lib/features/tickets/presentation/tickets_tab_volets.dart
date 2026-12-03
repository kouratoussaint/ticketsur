// Partie de `tickets_tab_page.dart` : volets Tickets · Invitations · Badges
// (ADR 0069).
part of 'tickets_tab_page.dart';

/// Trois volets de même largeur sous le choix de l'événement, avec leur
/// nombre (émis, ou badges actifs).
class _VoletBar extends StatelessWidget {
  const new({
    required this.selected,
    required this.counts,
    required this.onSelected,
  });

  final TicketsVolet selected;
  final Map<TicketsVolet, int?> counts;
  final ValueChanged<TicketsVolet> onSelected;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final dark = theme.brightness == Brightness.dark;
    return Row(
      key: const Key('tickets-volets'),
      children: [
        for (final (i, volet) in TicketsVolet.values.indexed) ...[
          if (i > 0) const SizedBox(width: 6),
          Expanded(
            child: Semantics(
              selected: volet == selected,
              button: true,
              child: Material(
                key: Key('tickets-volet-${volet.name}'),
                color: volet == selected
                    ? (dark ? TicketSurColors.mint : TicketSurColors.mintDeep)
                    : theme.colorScheme.surfaceContainerHighest,
                borderRadius: BorderRadius.circular(TikeoRadii.tile),
                clipBehavior: Clip.antiAlias,
                child: InkWell(
                  onTap: () => onSelected(volet),
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(minHeight: 52),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 6,
                        vertical: 6,
                      ),
                      child: Center(
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: _VoletLabel(
                            icon: switch (volet) {
                              TicketsVolet.tickets =>
                                Icons.confirmation_number_rounded,
                              TicketsVolet.invitations =>
                                Icons.card_giftcard_rounded,
                              TicketsVolet.badges => Icons.badge_rounded,
                            },
                            label: switch (volet) {
                              TicketsVolet.tickets => l10n.ticketsVoletTickets,
                              TicketsVolet.invitations =>
                                l10n.ticketsVoletInvitations,
                              TicketsVolet.badges => l10n.ticketsVoletBadges,
                            },
                            count: counts[volet],
                            color: volet == selected
                                ? (dark
                                      ? TicketSurColors.navy
                                      : TicketSurColors.white)
                                : theme.colorScheme.onSurface,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ],
    );
  }
}

class _VoletLabel extends StatelessWidget {
  const new({
    required this.icon,
    required this.label,
    required this.count,
    required this.color,
  });

  final IconData icon;
  final String label;
  final int? count;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 18, color: color),
            const SizedBox(width: 6),
            Text(
              label,
              maxLines: 1,
              style: textTheme.labelMedium?.copyWith(
                color: color,
                fontWeight: FontWeight.w800,
              ),
            ),
          ],
        ),
        if (count case final value?)
          TabularFigures(
            child: Text(
              NumberFormat.decimalPattern(appLocaleTag).format(value),
              style: textTheme.labelSmall?.copyWith(
                color: color,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
      ],
    );
  }
}

/// Volet Invitations sans catégorie d'invitations : comment en créer une.
class _NoInvitationCategory extends StatelessWidget {
  const new({required this.event});

  final TicketEvent event;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Padding(
      padding: const EdgeInsets.all(TikeoSizes.screenMargin),
      child: EmptyState(
        key: const Key('tickets-no-invitation-category'),
        icon: Icons.card_giftcard_rounded,
        title: l10n.ticketsNoInvitationTitle,
        body: l10n.ticketsNoInvitationBody,
        actionLabel: l10n.ticketsNoInvitationAction,
        actionKey: const Key('tickets-invitation-category'),
        onAction: () =>
            unawaited(context.push(AppRoutes.eventDetail(event.id))),
      ),
    );
  }
}
