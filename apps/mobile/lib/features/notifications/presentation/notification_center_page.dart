import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ticketsur/app/app_locale.dart';
import 'package:ticketsur/app/navigation.dart';
import 'package:ticketsur/app/routes.dart';
import 'package:ticketsur/design_system/components/cards.dart';
import 'package:ticketsur/design_system/components/confirm.dart';
import 'package:ticketsur/design_system/components/hero_header.dart';
import 'package:ticketsur/design_system/illustrations.dart';
import 'package:ticketsur/design_system/ticketsur_colors.dart';
import 'package:ticketsur/design_system/ticketsur_palette.dart';
import 'package:ticketsur/design_system/ticketsur_spacing.dart';
import 'package:ticketsur/design_system/tikeo_tints.dart';
import 'package:ticketsur/design_system/tikeo_tokens.dart';
import 'package:ticketsur/design_system/widgets/empty_state.dart';
import 'package:ticketsur/features/notifications/application/notification_center_providers.dart';
import 'package:ticketsur/features/notifications/domain/notification_center.dart';
import 'package:ticketsur/features/notifications/domain/push.dart';
import 'package:ticketsur/l10n/l10n.dart';

/// Heure de référence du centre (fixée dans les tests).
final notificationClockProvider = Provider<DateTime Function()>(
  (ref) => DateTime.now,
);

/// Cloche de l'en-tête : ouvre le centre ; point rouge s'il y a du nouveau.
class NotificationsBell extends ConsumerWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) => TikeoHeaderBell(
    key: const Key('notifications-bell'),
    tooltip: context.l10n.notificationsTitle,
    dot: ref.watch(unreadNotificationsProvider) > 0,
    onPressed: () => unawaited(context.push(AppRoutes.notifications)),
  );
}

/// Centre de notifications (ADR 0061) : messages des 30 derniers jours,
/// regroupés par jour, les nouveaux marqués ; un appui ouvre la page liée.
class NotificationCenterPage extends ConsumerStatefulWidget {
  const new({super.key});

  @override
  ConsumerState<NotificationCenterPage> createState() =>
      _NotificationCenterPageState();
}

class _NotificationCenterPageState
    extends ConsumerState<NotificationCenterPage> {
  /// « Lu jusqu'à » avant l'ouverture : ce qui est plus récent est nouveau.
  DateTime? _seenBefore;

  @override
  void initState() {
    super.initState();
    _seenBefore = ref.read(notificationInboxProvider).seen;
    // Liste relue à chaque ouverture (après l'image : pas pendant la
    // construction de l'arbre).
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) ref.invalidate(notificationsProvider);
    });
    ref.listenManual(notificationsProvider, (_, next) {
      final list = next.value;
      if (list == null || list.isEmpty) return;
      final newest = list
          .map((n) => n.createdAt)
          .reduce((a, b) => a.isAfter(b) ? a : b);
      // Tout est lu : le point de la cloche s'éteint.
      unawaited(
        Future.microtask(() async {
          if (!mounted) return;
          await ref.read(notificationInboxProvider.notifier).markSeen(newest);
        }),
      );
    }, fireImmediately: true);
  }

  Future<void> _clear(List<AppNotification> visible) async {
    final l10n = context.l10n;
    final ok = await confirmAction(
      context,
      title: l10n.notificationsClearTitle,
      body: l10n.notificationsClearBody,
      confirmLabel: l10n.notificationsClear,
      icon: Icons.delete_sweep_rounded,
      danger: true,
      confirmKey: const Key('notifications-clear-confirm'),
    );
    if (!ok || !mounted) return;
    final newest = visible
        .map((n) => n.createdAt)
        .reduce((a, b) => a.isAfter(b) ? a : b);
    await ref.read(notificationInboxProvider.notifier).clear(newest);
  }

  void _open(AppNotification notification) {
    final route = notification.route;
    if (route == null || route == '/' || !isSafePushRoute(route)) return;
    unawaited(context.push(route));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final async = ref.watch(notificationsProvider);
    final marks = ref.watch(notificationInboxProvider);
    final visible = switch (async.value) {
      final list? => visibleNotifications(list, marks),
      null => null,
    };
    final now = ref.watch(notificationClockProvider)();
    final header = TikeoHeroHeader(
      title: l10n.notificationsTitle,
      subtitle: l10n.notificationsSubtitle,
      onBack: () => context.popOr(AppRoutes.explore),
      actions: [
        if (visible != null && visible.isNotEmpty)
          IconButton(
            key: const Key('notifications-clear'),
            tooltip: l10n.notificationsClear,
            color: TicketSurColors.white,
            onPressed: () => unawaited(_clear(visible)),
            icon: const Icon(Icons.delete_sweep_rounded),
          ),
      ],
    );
    final content = switch ((visible, async)) {
      (final list?, _) when list.isEmpty => <Widget>[
        const SizedBox(height: TicketSurSpacing.lg),
        EmptyState(
          key: const Key('notifications-empty'),
          icon: Icons.notifications_none_rounded,
          illustration: TikeoIllustration.support,
          title: l10n.notificationsEmptyTitle,
          body: l10n.notificationsEmptyBody,
        ),
      ],
      (final list?, _) => _grouped(context, list, now),
      (null, AsyncValue(error: _?)) when !async.isLoading => <Widget>[
        const SizedBox(height: TicketSurSpacing.lg),
        EmptyState(
          key: const Key('notifications-error'),
          icon: Icons.cloud_off_rounded,
          title: l10n.notificationsErrorTitle,
          body: l10n.notificationsErrorBody,
          actionLabel: l10n.notificationsRetry,
          actionKey: const Key('notifications-retry'),
          onAction: () => ref.invalidate(notificationsProvider),
        ),
      ],
      _ => const <Widget>[
        Padding(
          padding: EdgeInsets.all(TicketSurSpacing.xl),
          child: Center(child: CircularProgressIndicator()),
        ),
      ],
    };
    return Scaffold(
      body: RefreshIndicator(
        onRefresh: () => ref.refresh(notificationsProvider.future),
        child: ListView(
          key: const Key('notifications-page'),
          physics: const AlwaysScrollableScrollPhysics(),
          padding: EdgeInsets.only(
            bottom:
                MediaQuery.paddingOf(context).bottom + TikeoSizes.sectionGap,
          ),
          children: [
            header,
            for (final child in content)
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: TikeoSizes.screenMargin,
                ),
                child: child,
              ),
          ],
        ),
      ),
    );
  }

  List<Widget> _grouped(
    BuildContext context,
    List<AppNotification> list,
    DateTime now,
  ) {
    final l10n = context.l10n;
    final tints = context.tints;
    final palette = context.palette;
    final textTheme = Theme.of(context).textTheme;
    final today = DateUtils.dateOnly(now.toLocal());
    String dayOf(DateTime at) {
      final day = DateUtils.dateOnly(at.toLocal());
      final days = today.difference(day).inDays;
      if (days == 0) return l10n.notificationsToday;
      if (days == 1) return l10n.notificationsYesterday;
      return DateFormat('EEEE d MMMM', appLocaleTag).format(day);
    }

    final widgets = <Widget>[];
    String? current;
    for (final n in list) {
      final day = dayOf(n.createdAt);
      if (day != current) {
        current = day;
        widgets.add(
          Padding(
            padding: const EdgeInsets.only(
              top: TicketSurSpacing.md,
              bottom: TicketSurSpacing.xs,
            ),
            child: Text(
              day,
              style: textTheme.titleSmall?.copyWith(color: palette.mutedText),
            ),
          ),
        );
      }
      final seenBefore = _seenBefore;
      final fresh = seenBefore == null || n.createdAt.isAfter(seenBefore);
      final openable =
          n.route != null && n.route != '/' && isSafePushRoute(n.route);
      widgets.add(
        Padding(
          padding: const EdgeInsets.only(bottom: TicketSurSpacing.xs),
          child: Semantics(
            label: fresh ? l10n.notificationsNew : null,
            child: TikeoListRow(
              key: Key('notification-${n.id}'),
              title: n.title,
              lines: [
                if (n.body.isNotEmpty) n.body,
                timeAgo(l10n, n.createdAt, now),
              ],
              stripe: fresh ? tints.mint.icon : null,
              leading: CircleAvatar(
                backgroundColor: _tintOf(context, n.route).background,
                child: Icon(
                  _iconOf(n.route),
                  color: _tintOf(context, n.route).icon,
                ),
              ),
              chevron: openable,
              onTap: openable ? () => _open(n) : null,
            ),
          ),
        ),
      );
    }
    return widgets;
  }
}

IconData _iconOf(String? route) => switch (route ?? '') {
  final r when r.startsWith('/support') || r.startsWith('/console/support') =>
    Icons.support_agent_rounded,
  final r when r.startsWith('/portefeuille') || r.startsWith('/mon-ticket') =>
    Icons.confirmation_number_rounded,
  final r when r.endsWith('/tableau-de-bord') => Icons.insights_rounded,
  final r when r.startsWith('/evenement') => Icons.event_rounded,
  final r
      when r.startsWith('/facturation') || r.startsWith('/console/encaisser') =>
    Icons.receipt_long_rounded,
  final r when r.startsWith('/console') => Icons.admin_panel_settings_rounded,
  final r when r.startsWith('/equipe') || r.startsWith('/postes') =>
    Icons.groups_rounded,
  final r when r.startsWith('/organisateur') => Icons.storefront_rounded,
  _ => Icons.campaign_rounded,
};

TikeoTint _tintOf(BuildContext context, String? route) {
  final tints = context.tints;
  return switch (route ?? '') {
    final r when r.endsWith('/tableau-de-bord') => tints.red,
    final r when r.startsWith('/portefeuille') || r.startsWith('/mon-ticket') =>
      tints.mint,
    final r when r.startsWith('/evenement') => tints.violet,
    final r when r.startsWith('/facturation') => tints.amber,
    final r when r.startsWith('/support') => tints.blue,
    _ => tints.sky,
  };
}
