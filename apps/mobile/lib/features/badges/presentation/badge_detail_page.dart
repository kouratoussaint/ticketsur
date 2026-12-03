import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ticketsur/app/app_locale.dart';
import 'package:ticketsur/app/navigation.dart';
import 'package:ticketsur/app/routes.dart';
import 'package:ticketsur/design_system/components/cards.dart';
import 'package:ticketsur/design_system/components/controls.dart';
import 'package:ticketsur/design_system/components/hero_header.dart';
import 'package:ticketsur/design_system/components/tiles.dart';
import 'package:ticketsur/design_system/tikeo_tints.dart';
import 'package:ticketsur/design_system/tikeo_tokens.dart';
import 'package:ticketsur/design_system/widgets/empty_state.dart';
import 'package:ticketsur/design_system/widgets/skeleton.dart';
import 'package:ticketsur/design_system/widgets/toaster.dart';
import 'package:ticketsur/features/badges/application/badge_providers.dart';
import 'package:ticketsur/features/badges/domain/badge.dart';
import 'package:ticketsur/features/badges/presentation/badge_print.dart';
import 'package:ticketsur/features/badges/presentation/badge_print_sheet.dart';
import 'package:ticketsur/features/badges/presentation/badge_widgets.dart';
import 'package:ticketsur/features/events/application/event_providers.dart';
import 'package:ticketsur/features/events/domain/event.dart';
import 'package:ticketsur/features/events/domain/event_time.dart';
import 'package:ticketsur/l10n/l10n.dart';

/// B7 · Fiche d'un badge : photo, catégorie, validité, passages ;
/// modifier, révoquer, révoquer et réémettre (ADR 0062).
class BadgeDetailPage extends ConsumerStatefulWidget {
  const new({required this.eventId, required this.badgeId, super.key});

  final String eventId;
  final String badgeId;

  @override
  ConsumerState<BadgeDetailPage> createState() => _BadgeDetailPageState();
}

class _BadgeDetailPageState extends ConsumerState<BadgeDetailPage> {
  bool _busy = false;

  Future<void> _refresh() async {
    refreshBadges(ref, widget.eventId);
    ref.invalidate(badgePassagesProvider(widget.badgeId));
    try {
      await ref.read(eventBadgesProvider(widget.eventId).future);
    } on Object {
      // L'échec s'affiche dans la page.
    }
  }

  Future<void> _revoke(AccessBadge badge) async {
    final l10n = context.l10n;
    final toast = Toaster.of(context);
    final reason = await askRevokeReason(
      context,
      title: l10n.badgeRevokeTitle(badgeTitle(l10n, badge)),
      body: l10n.badgeRevokeBody,
      confirmLabel: l10n.badgeRevokeConfirm,
    );
    if (reason == null || !mounted) return;
    setState(() => _busy = true);
    try {
      await ref.read(badgeRepositoryProvider).revoke([
        badge.id,
      ], reason: reason.isEmpty ? null : reason);
      toast.success(l10n.badgeRevokedToast, key: const Key('badge-revoked'));
      await _refresh();
    } on BadgeFailure catch (failure) {
      toast.error(badgeFailureMessage(l10n, failure));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _reissue(AccessBadge badge) async {
    final l10n = context.l10n;
    final toast = Toaster.of(context);
    final String? reason;
    if (badge.isActive) {
      reason = await askRevokeReason(
        context,
        title: l10n.badgeReissueTitle(badgeTitle(l10n, badge)),
        body: l10n.badgeReissueBody,
        confirmLabel: l10n.badgeReissueConfirm,
      );
    } else {
      reason = '';
    }
    if (reason == null || !mounted) return;
    setState(() => _busy = true);
    try {
      final created = await ref
          .read(badgeRepositoryProvider)
          .reissue(badge.id, reason: reason.isEmpty ? null : reason);
      toast.success(
        l10n.badgeReissued(created.number),
        key: const Key('badge-reissued'),
      );
      refreshBadges(ref, widget.eventId);
      if (mounted) {
        context.pushReplacement(AppRoutes.badge(widget.eventId, created.id));
      }
    } on BadgeFailure catch (failure) {
      toast.error(badgeFailureMessage(l10n, failure));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final event = ref.watch(eventByIdProvider(widget.eventId));
    final setup = ref.watch(badgeSetupProvider(widget.eventId));
    final badges = ref.watch(eventBadgesProvider(widget.eventId));
    final back = AppRoutes.badges(widget.eventId);

    final body = switch ((setup, badges)) {
      (AsyncData(value: final s), AsyncData(value: final list)) => switch (list
          .where((b) => b.id == widget.badgeId)
          .firstOrNull) {
        final badge? => _Detail(
          event: event,
          setup: s,
          badge: badge,
          replacement: list.where((b) => b.replacesId == badge.id).firstOrNull,
          busy: _busy,
          onRevoke: () => unawaited(_revoke(badge)),
          onReissue: () => unawaited(_reissue(badge)),
        ),
        null => _Message(
          title: l10n.badgeErrorNotFound,
          onBack: () => context.popOr(back),
        ),
      },
      (AsyncError(:final error), _) ||
      (_, AsyncError(:final error)) => _Message(
        title: badgeFailureMessage(l10n, error),
        onBack: () => context.popOr(back),
        onRetry: () => unawaited(_refresh()),
      ),
      _ => ListView(
        children: [
          TikeoHeroHeader(
            title: l10n.badgeDetailTitle,
            onBack: () => context.popOr(back),
            overlap: 0,
          ),
          const Padding(
            padding: EdgeInsets.all(TikeoSizes.screenMargin),
            child: Shimmer(child: SkeletonBox(height: 260, radius: 16)),
          ),
        ],
      ),
    };
    return Scaffold(
      body: RefreshIndicator(onRefresh: _refresh, child: body),
    );
  }
}

class _Message extends StatelessWidget {
  const new({required this.title, required this.onBack, this.onRetry});

  final String title;
  final VoidCallback onBack;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) => ListView(
    physics: const AlwaysScrollableScrollPhysics(),
    children: [
      TikeoHeroHeader(
        title: context.l10n.badgeDetailTitle,
        onBack: onBack,
        overlap: 0,
      ),
      Padding(
        padding: const EdgeInsets.all(TikeoSizes.screenMargin),
        child: EmptyState(
          key: const Key('badge-error'),
          icon: Icons.badge_rounded,
          title: title,
          actionLabel: onRetry == null ? null : context.l10n.badgesRetry,
          onAction: onRetry,
        ),
      ),
    ],
  );
}

class _Detail extends ConsumerWidget {
  const new({
    required this.event,
    required this.setup,
    required this.badge,
    required this.replacement,
    required this.busy,
    required this.onRevoke,
    required this.onReissue,
  });

  final TicketEvent? event;
  final BadgeSetup setup;
  final AccessBadge badge;
  final AccessBadge? replacement;
  final bool busy;
  final VoidCallback onRevoke;
  final VoidCallback onReissue;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final tints = context.tints;
    final category = setup.category(badge.categoryId);
    final writable = event != null && badgesWritable(event!);
    final eventId = event?.id ?? '';
    final zone = event?.timezone ?? 'Africa/Ouagadougou';
    final time = DateFormat.yMMMd(appLocaleTag).add_Hm();
    final passages = ref.watch(badgePassagesProvider(badge.id));
    Widget padded(Widget child) => Padding(
      padding: const EdgeInsets.symmetric(horizontal: TikeoSizes.screenMargin),
      child: child,
    );

    return ListView(
      key: const Key('badge-detail'),
      physics: const AlwaysScrollableScrollPhysics(),
      scrollCacheExtent: const ScrollCacheExtent.pixels(1500),
      padding: const EdgeInsets.only(bottom: TikeoSizes.sectionGap),
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TikeoHeroHeader(
              title: l10n.badgeDetailTitle,
              subtitle: l10n.badgeNumberReference(
                badge.number,
                badge.reference,
              ),
              onBack: () => context.popOr(AppRoutes.badges(eventId)),
            ),
            TikeoOverlapCard(
              child: TikeoCard(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    BadgeAvatar(
                      key: const Key('badge-photo'),
                      badge: badge,
                      category: category,
                      width: 96,
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            badgeTitle(l10n, badge),
                            key: const Key('badge-name'),
                            style: theme.textTheme.titleLarge,
                          ),
                          if (badge.role case final role?) ...[
                            const SizedBox(height: 4),
                            Text(role, style: theme.textTheme.bodyMedium),
                          ],
                          const SizedBox(height: 8),
                          Wrap(
                            spacing: 6,
                            runSpacing: 4,
                            children: [
                              BadgeCategoryPill(category: category),
                              if (badge.isActive)
                                TikeoPill(
                                  label: l10n.badgeStateActive,
                                  tint: tints.green,
                                  icon: Icons.check_circle_rounded,
                                )
                              else
                                const BadgeRevokedPill(),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: TikeoSizes.cardGap),
        if (!badge.isActive) ...[
          padded(
            TintedBanner(
              key: const Key('badge-revoked-banner'),
              tint: tints.red,
              icon: Icons.block_rounded,
              title: badge.revokedAt == null
                  ? l10n.badgeStateRevoked
                  : l10n.badgeRevokedOn(
                      time.format(wallTimeIn(zone, badge.revokedAt!)),
                    ),
              body: badge.revokedReason,
            ),
          ),
          const SizedBox(height: TikeoSizes.cardGap),
        ],
        if (replacement case final next?) ...[
          padded(
            TikeoCard(
              padding: const EdgeInsets.all(4),
              child: SettingsRow(
                key: const Key('badge-replaced-by'),
                icon: Icons.autorenew_rounded,
                tint: tints.blue,
                title: l10n.badgeReplacedBy(next.number),
                onTap: () =>
                    context.pushReplacement(AppRoutes.badge(eventId, next.id)),
              ),
            ),
          ),
          const SizedBox(height: TikeoSizes.cardGap),
        ],
        padded(
          TikeoCard(
            key: const Key('badge-info'),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _InfoLine(
                  key: const Key('badge-validity'),
                  icon: Icons.date_range_rounded,
                  text: badgeValidity(l10n, badge, setup),
                ),
                _InfoLine(
                  icon: Icons.door_front_door_rounded,
                  text: l10n.badgeAllDoors,
                ),
                _InfoLine(
                  key: const Key('badge-passages-count'),
                  icon: Icons.login_rounded,
                  text: l10n.badgePassagesCount(
                    badge.passages,
                    badge.passagesToday,
                  ),
                ),
                if (badge.phone case final phone?)
                  _InfoLine(icon: Icons.phone_rounded, text: phone),
                if (badge.photoPath == null &&
                    (category?.photoRequired ?? false))
                  _InfoLine(
                    key: const Key('badge-photo-missing'),
                    icon: Icons.no_photography_rounded,
                    text: l10n.badgeErrorPhotoRequired,
                    color: tints.amber.text,
                  ),
              ],
            ),
          ),
        ),
        if (badge.isActive && event != null) ...[
          const SizedBox(height: TikeoSizes.cardGap),
          padded(
            TikeoPrimaryButton(
              key: const Key('badge-print'),
              label: l10n.badgePrintAction,
              icon: Icons.print_rounded,
              onPressed: busy
                  ? null
                  : () => unawaited(
                      showBadgePrintSheet(
                        context,
                        job: badgePrintJob(
                          ref,
                          event: event!,
                          setup: setup,
                          badges: [badge],
                        ),
                      ),
                    ),
            ),
          ),
        ],
        if (badge.isActive && writable) ...[
          const SizedBox(height: TikeoSizes.cardGap),
          padded(
            OutlinedButton.icon(
              key: const Key('badge-edit'),
              onPressed: busy
                  ? null
                  : () => unawaited(
                      context.push(AppRoutes.editBadge(eventId, badge.id)),
                    ),
              icon: const Icon(Icons.edit_rounded),
              label: Text(l10n.badgeEdit),
            ),
          ),
        ],
        const SizedBox(height: TikeoSizes.sectionGap - 12),
        padded(
          SectionHeader(
            title: l10n.badgeHistoryTitle,
            icon: Icons.history_rounded,
          ),
        ),
        const SizedBox(height: 8),
        ...switch (passages) {
          AsyncData(:final value) when value.isEmpty => [
            padded(
              Text(
                l10n.badgeHistoryEmpty,
                key: const Key('badge-history-empty'),
                style: theme.textTheme.bodyMedium,
              ),
            ),
          ],
          AsyncData(:final value) => [
            for (final passage in value)
              padded(
                ListTile(
                  key: Key('badge-passage-${passage.id}'),
                  contentPadding: EdgeInsets.zero,
                  leading: CircleAvatar(
                    backgroundColor: tints.mint.background,
                    foregroundColor: tints.mint.text,
                    child: Text('${passage.number}'),
                  ),
                  title: Text(passage.checkpoint ?? l10n.badgeHistoryDoor),
                  subtitle: Text(
                    l10n.badgeHistoryLine(
                      time.format(wallTimeIn(zone, passage.at)),
                      passage.number,
                    ),
                  ),
                ),
              ),
          ],
          AsyncError() => [
            padded(
              Text(
                l10n.badgeHistoryError,
                key: const Key('badge-history-error'),
                style: theme.textTheme.bodyMedium,
              ),
            ),
          ],
          _ => [padded(const LinearProgressIndicator())],
        },
        // Révocation possible à tout moment ; réémission tant que
        // l'événement accepte des badges.
        if (badge.isActive || (writable && replacement == null)) ...[
          const SizedBox(height: TikeoSizes.sectionGap),
          if (badge.isActive)
            padded(
              TikeoDangerButton(
                key: const Key('badge-revoke'),
                label: l10n.badgeRevoke,
                icon: Icons.block_rounded,
                onPressed: busy ? null : onRevoke,
              ),
            ),
          const SizedBox(height: 8),
        ],
        if (writable && replacement == null)
          padded(
            OutlinedButton.icon(
              key: const Key('badge-reissue'),
              onPressed: busy ? null : onReissue,
              icon: const Icon(Icons.autorenew_rounded),
              label: Text(
                badge.isActive ? l10n.badgeRevokeReissue : l10n.badgeReissue,
              ),
            ),
          ),
      ],
    );
  }
}

class _InfoLine extends StatelessWidget {
  const new({required this.icon, required this.text, this.color, super.key});

  final IconData icon;
  final String text;
  final Color? color;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 6),
    child: Row(
      children: [
        Icon(icon, size: 20, color: color ?? context.tints.mint.icon),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            text,
            style: Theme.of(context).textTheme.bodyLarge
                ?.copyWith(color: color),
          ),
        ),
      ],
    ),
  );
}
