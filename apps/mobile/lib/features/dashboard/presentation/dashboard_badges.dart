// Partie de `event_dashboard_page.dart` : passages des badges d'accès,
// séparés des entrées du public (spécification des badges, section 4 ;
// ADR 0068).
part of 'event_dashboard_page.dart';

class _BadgesCard extends ConsumerWidget {
  const new({required this.eventId});

  final String eventId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Une relecture garde les chiffres affichés ; une erreur masque la carte
    // (le tableau de bord du public reste la priorité).
    final stats = switch (ref.watch(eventBadgeStatsProvider(eventId))) {
      AsyncValue(:final BadgeStats value) => value,
      _ => null,
    };
    if (stats == null || stats.isEmpty) return const SizedBox.shrink();
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final peakCategory = stats.categories.fold<int>(
      1,
      (peak, c) => math.max(peak, c.passagesToday),
    );
    final peakDoor = stats.doors.fold<int>(
      1,
      (peak, d) => math.max(peak, d.passagesToday),
    );
    return Padding(
      padding: const EdgeInsets.only(top: TikeoSizes.cardGap),
      child: FadeSlideIn(
        delay: const Duration(milliseconds: 260),
        child: DashboardSectionCard(
          key: const Key('dashboard-badges'),
          icon: Icons.badge_rounded,
          title: l10n.dashboardBadgesTitle,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                l10n.dashboardBadgesToday(
                  stats.today.passages,
                  stats.today.people,
                ),
                key: const Key('dashboard-badges-today'),
                style: theme.textTheme.titleMedium,
              ),
              if (stats.today.refused > 0)
                Text(
                  l10n.dashboardBadgesRefused(stats.today.refused),
                  key: const Key('dashboard-badges-refused'),
                  style: theme.textTheme.bodyMedium,
                ),
              Text(
                l10n.dashboardBadgesTotal(stats.total.passages, stats.badges),
                key: const Key('dashboard-badges-total'),
                style: theme.textTheme.bodySmall,
              ),
              if (stats.categories.any((c) => c.passages > 0)) ...[
                const SizedBox(height: TicketSurSpacing.sm),
                Text(
                  l10n.dashboardBadgesByCategory,
                  style: theme.textTheme.titleSmall,
                ),
                for (final c in stats.categories)
                  if (c.passages > 0)
                    DashboardBarRow(
                      key: Key('dashboard-badges-category-${c.id}'),
                      label: c.name,
                      trailing: formatCount(c.passagesToday),
                      detail: l10n.dashboardBadgesCategoryLine(
                        c.peopleToday,
                        c.passages,
                      ),
                      value: c.passagesToday / peakCategory,
                      color: badgeColor(c.color ?? '#374151'),
                    ),
              ],
              if (stats.doors.isNotEmpty) ...[
                const SizedBox(height: TicketSurSpacing.sm),
                Text(
                  l10n.dashboardBadgesByDoor,
                  style: theme.textTheme.titleSmall,
                ),
                for (final d in stats.doors)
                  DashboardBarRow(
                    key: Key('dashboard-badges-door-${d.id}'),
                    label: d.name,
                    trailing: formatCount(d.passagesToday),
                    detail: l10n.dashboardBadgesDoorLine(d.passages),
                    value: d.passagesToday / peakDoor,
                    color: context.palette.accentText,
                  ),
              ],
              const SizedBox(height: TicketSurSpacing.xs),
              Text(
                l10n.dashboardBadgesNote,
                key: const Key('dashboard-badges-note'),
                style: theme.textTheme.bodySmall,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
