import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ticketsur/app/navigation.dart';
import 'package:ticketsur/app/routes.dart';
import 'package:ticketsur/design_system/components/cards.dart';
import 'package:ticketsur/design_system/components/controls.dart';
import 'package:ticketsur/design_system/components/hero_header.dart';
import 'package:ticketsur/design_system/components/selection.dart';
import 'package:ticketsur/design_system/components/tiles.dart';
import 'package:ticketsur/design_system/ticketsur_colors.dart';
import 'package:ticketsur/design_system/tikeo_tints.dart';
import 'package:ticketsur/design_system/tikeo_tokens.dart';
import 'package:ticketsur/design_system/widgets/empty_state.dart';
import 'package:ticketsur/design_system/widgets/skeleton.dart';
import 'package:ticketsur/design_system/widgets/toaster.dart';
import 'package:ticketsur/features/badges/application/badge_providers.dart';
import 'package:ticketsur/features/badges/domain/badge.dart';
import 'package:ticketsur/features/badges/presentation/badge_generate_sheet.dart';
import 'package:ticketsur/features/badges/presentation/badge_print.dart';
import 'package:ticketsur/features/badges/presentation/badge_print_sheet.dart';
import 'package:ticketsur/features/badges/presentation/badge_widgets.dart';
import 'package:ticketsur/features/events/application/event_providers.dart';
import 'package:ticketsur/features/events/domain/event.dart';
import 'package:ticketsur/l10n/l10n.dart';

/// Filtre de la liste : toutes les catégories, une catégorie, révoqués.
typedef _Filter = ({String? categoryId, bool revoked});

/// B1 · Badges d'un événement : chiffres, catégories, liste, sélection
/// multiple (copier vers un autre événement, révoquer) (ADR 0062).
class BadgesPage extends ConsumerStatefulWidget {
  const new({required this.eventId, super.key});

  final String eventId;

  @override
  ConsumerState<BadgesPage> createState() => _BadgesPageState();
}

class _BadgesPageState extends ConsumerState<BadgesPage> {
  _Filter _filter = (categoryId: null, revoked: false);
  String _query = '';
  final Set<String> _selected = {};
  bool _selecting = false;
  bool _busy = false;

  String get _eventId => widget.eventId;

  void _endSelection() => setState(() {
    _selecting = false;
    _selected.clear();
  });

  void _toggle(String id) => setState(() {
    if (!_selected.remove(id)) _selected.add(id);
    if (_selected.isEmpty) _selecting = false;
  });

  List<AccessBadge> _visible(List<AccessBadge> badges) {
    final query = _query.trim().toLowerCase();
    return [
      for (final badge in badges)
        if ((_filter.revoked ? !badge.isActive : badge.isActive) &&
            (_filter.categoryId == null ||
                badge.categoryId == _filter.categoryId) &&
            (query.isEmpty ||
                (badge.holderName?.toLowerCase().contains(query) ?? false) ||
                (badge.role?.toLowerCase().contains(query) ?? false) ||
                badge.reference.toLowerCase().contains(query) ||
                '${badge.number}' == query))
          badge,
    ];
  }

  Future<void> _refresh() async {
    refreshBadges(ref, _eventId);
    try {
      await ref.read(eventBadgesProvider(_eventId).future);
    } on Object {
      // L'échec s'affiche dans la page.
    }
  }

  Future<void> _chooseEvent(List<TicketEvent> events) async {
    final l10n = context.l10n;
    final event = await pickBadgeEvent(
      context,
      events: events,
      title: l10n.badgesChooseEvent,
      exclude: _eventId,
    );
    if (event == null || !mounted) return;
    context.pushReplacement(AppRoutes.badges(event.id));
  }

  Future<void> _generate(TicketEvent event, BadgeSetup setup) async {
    final created = await showBadgeGenerateSheet(
      context,
      event: event,
      setup: setup,
    );
    if (created != null && mounted) await _refresh();
  }

  Future<void> _print(
    TicketEvent event,
    BadgeSetup setup,
    List<AccessBadge> badges,
  ) => showBadgePrintSheet(
    context,
    job: badgePrintJob(ref, event: event, setup: setup, badges: badges),
  );

  Future<void> _printSelected(TicketEvent event) async {
    final setup = ref.read(badgeSetupProvider(_eventId)).value;
    final badges = ref.read(eventBadgesProvider(_eventId)).value;
    if (setup == null || badges == null) return;
    await _print(event, setup, [
      for (final badge in badges)
        if (_selected.contains(badge.id)) badge,
    ]);
  }

  Future<void> _revokeSelected() async {
    final l10n = context.l10n;
    final toast = Toaster.of(context);
    final ids = _selected.toList();
    final reason = await askRevokeReason(
      context,
      title: l10n.badgesRevokeTitle(ids.length),
      body: l10n.badgesRevokeBody,
      confirmLabel: l10n.badgesRevokeConfirm(ids.length),
    );
    if (reason == null || !mounted) return;
    setState(() => _busy = true);
    try {
      final count = await ref
          .read(badgeRepositoryProvider)
          .revoke(ids, reason: reason.isEmpty ? null : reason);
      toast.success(
        l10n.badgesRevoked(count),
        key: const Key('badges-revoked'),
      );
      _endSelection();
      await _refresh();
    } on BadgeFailure catch (failure) {
      toast.error(badgeFailureMessage(l10n, failure));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _copySelected(List<TicketEvent> events) async {
    final l10n = context.l10n;
    final toast = Toaster.of(context);
    final ids = _selected.toList();
    final target = await pickBadgeEvent(
      context,
      events: [
        for (final e in events)
          if (badgesWritable(e)) e,
      ],
      title: l10n.badgesCopyTitle(ids.length),
      body: l10n.badgesCopyBody,
      exclude: _eventId,
      keyPrefix: 'badges-copy',
    );
    if (target == null || !mounted) return;
    setState(() => _busy = true);
    try {
      final result = await ref
          .read(badgeRepositoryProvider)
          .copy(ids, target.id);
      toast.success(
        result.skipped == 0
            ? l10n.badgesCopied(result.copied, target.title)
            : l10n.badgesCopiedSkipped(
                result.copied,
                target.title,
                result.skipped,
              ),
        key: const Key('badges-copied'),
      );
      _endSelection();
      refreshBadges(ref, target.id);
    } on BadgeFailure catch (failure) {
      toast.error(badgeFailureMessage(l10n, failure));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final event = ref.watch(eventByIdProvider(_eventId));
    final events = ref.watch(eventsProvider).value ?? const <TicketEvent>[];
    final setup = ref.watch(badgeSetupProvider(_eventId));
    final badges = ref.watch(eventBadgesProvider(_eventId));
    final writable = event != null && badgesWritable(event);
    final otherEvents = [
      for (final e in events)
        if (e.status != EventStatus.archived) e,
    ];

    final body = switch ((setup, badges)) {
      (AsyncData(value: final s), AsyncData(value: final b)) => _Content(
        event: event,
        setup: s,
        badges: b,
        visible: _visible(b),
        filter: _filter,
        writable: writable,
        selecting: _selecting,
        selected: _selected,
        onFilter: (filter) => setState(() => _filter = filter),
        onQuery: (query) => setState(() => _query = query),
        onGenerate: event == null ? null : () => unawaited(_generate(event, s)),
        onPrint: event == null
            ? null
            : () => unawaited(_print(event, s, _visible(b))),
        onChooseEvent: otherEvents.length > 1
            ? () => unawaited(_chooseEvent(otherEvents))
            : null,
        onOpen: (badge) => _selecting
            ? _toggle(badge.id)
            : unawaited(context.push(AppRoutes.badge(_eventId, badge.id))),
        onSelect: (badge) => setState(() {
          _selecting = true;
          _selected.add(badge.id);
        }),
      ),
      (AsyncError(:final error), _) || (_, AsyncError(:final error)) =>
        _Failure(error: error, onRetry: () => unawaited(_refresh())),
      _ => const _Loading(),
    };

    final visibleIds = switch (badges) {
      AsyncData(:final value) => [for (final b in _visible(value)) b.id],
      _ => const <String>[],
    };
    final selectedActive = switch (badges) {
      AsyncData(:final value) => value.any(
        (b) => _selected.contains(b.id) && b.isActive,
      ),
      _ => false,
    };

    return PopScope(
      canPop: !_selecting,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _endSelection();
      },
      child: Scaffold(
        appBar: _selecting
            ? SelectionAppBar(
                key: const Key('badges-selection-bar'),
                count: _selected.length,
                onClose: _endSelection,
                onSelectAll: () => setState(() => _selected.addAll(visibleIds)),
              )
            : null,
        bottomNavigationBar: _selecting
            ? SelectionActionBar(
                busy: _busy,
                actions: [
                  SelectionAction(
                    key: const Key('badges-bulk-print'),
                    icon: Icons.print_rounded,
                    label: l10n.badgesActionPrint,
                    onPressed: _busy || !selectedActive || event == null
                        ? null
                        : () => unawaited(_printSelected(event)),
                  ),
                  SelectionAction(
                    key: const Key('badges-bulk-copy'),
                    icon: Icons.copy_all_rounded,
                    label: l10n.badgesActionCopy,
                    onPressed: _busy
                        ? null
                        : () => unawaited(_copySelected(otherEvents)),
                  ),
                  SelectionAction(
                    key: const Key('badges-bulk-revoke'),
                    icon: Icons.block_rounded,
                    label: l10n.badgesActionRevoke,
                    danger: true,
                    onPressed: _busy || !selectedActive
                        ? null
                        : () => unawaited(_revokeSelected()),
                  ),
                ],
              )
            : null,
        body: RefreshIndicator(onRefresh: _refresh, child: body),
      ),
    );
  }
}

class _Loading extends StatelessWidget {
  const new();

  @override
  Widget build(BuildContext context) => ListView(
    physics: const AlwaysScrollableScrollPhysics(),
    children: [
      TikeoHeroHeader(
        title: context.l10n.badgesTitle,
        onBack: () => context.popOr(AppRoutes.events),
        overlap: 0,
      ),
      const Padding(
        padding: EdgeInsets.all(TikeoSizes.screenMargin),
        child: Shimmer(child: SkeletonBox(height: 220, radius: 16)),
      ),
    ],
  );
}

class _Failure extends StatelessWidget {
  const new({required this.error, required this.onRetry});

  final Object error;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      children: [
        TikeoHeroHeader(
          title: l10n.badgesTitle,
          onBack: () => context.popOr(AppRoutes.events),
          overlap: 0,
        ),
        Padding(
          padding: const EdgeInsets.all(TikeoSizes.screenMargin),
          child: EmptyState(
            key: const Key('badges-error'),
            icon: Icons.wifi_off_rounded,
            title: badgeFailureMessage(l10n, error),
            actionLabel: l10n.badgesRetry,
            actionKey: const Key('badges-retry'),
            onAction: onRetry,
          ),
        ),
      ],
    );
  }
}

class _Content extends StatelessWidget {
  const new({
    required this.event,
    required this.setup,
    required this.badges,
    required this.visible,
    required this.filter,
    required this.writable,
    required this.selecting,
    required this.selected,
    required this.onFilter,
    required this.onQuery,
    required this.onGenerate,
    required this.onPrint,
    required this.onChooseEvent,
    required this.onOpen,
    required this.onSelect,
  });

  final TicketEvent? event;
  final BadgeSetup setup;
  final List<AccessBadge> badges;
  final List<AccessBadge> visible;
  final _Filter filter;
  final bool writable;
  final bool selecting;
  final Set<String> selected;
  final ValueChanged<_Filter> onFilter;
  final ValueChanged<String> onQuery;
  final VoidCallback? onGenerate;

  /// Impression ou envoi des badges affichés (B8).
  final VoidCallback? onPrint;
  final VoidCallback? onChooseEvent;
  final ValueChanged<AccessBadge> onOpen;
  final ValueChanged<AccessBadge> onSelect;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final tints = context.tints;
    final eventId = event?.id ?? '';
    final active = badges.where((b) => b.isActive).toList();
    final revoked = badges.length - active.length;
    final usedToday = active.where((b) => b.passagesToday > 0).length;
    Widget padded(Widget child) => Padding(
      padding: const EdgeInsets.symmetric(horizontal: TikeoSizes.screenMargin),
      child: child,
    );

    return ListView(
      key: const Key('badges-list'),
      physics: const AlwaysScrollableScrollPhysics(),
      scrollCacheExtent: const ScrollCacheExtent.pixels(1500),
      padding: const EdgeInsets.only(bottom: TikeoSizes.sectionGap),
      children: [
        // En-tête et carte dans une même colonne : la carte reste touchable.
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TikeoHeroHeader(
              title: l10n.badgesTitle,
              subtitle: l10n.badgesSubtitle,
              onBack: () => context.popOr(
                event == null
                    ? AppRoutes.events
                    : AppRoutes.eventDetail(eventId),
              ),
              actions: [
                IconButton(
                  key: const Key('badges-design'),
                  tooltip: l10n.badgeDesignTitle,
                  color: TicketSurColors.white,
                  onPressed: () =>
                      unawaited(context.push(AppRoutes.badgeDesign(eventId))),
                  icon: const Icon(Icons.palette_rounded),
                ),
                IconButton(
                  key: const Key('badges-categories'),
                  tooltip: l10n.badgeCategoriesTitle,
                  color: TicketSurColors.white,
                  onPressed: () => unawaited(
                    context.push(AppRoutes.badgeCategories(eventId)),
                  ),
                  icon: const Icon(Icons.category_rounded),
                ),
              ],
            ),
            TikeoOverlapCard(
              child: TikeoCard(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    ListTile(
                      key: const Key('badges-event'),
                      contentPadding: EdgeInsets.zero,
                      leading: const Icon(Icons.event_rounded),
                      title: Text(
                        event?.title ?? l10n.badgesTitle,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.titleMedium,
                      ),
                      subtitle: Text(
                        badgeValidityLabel(
                          l10n,
                          setup.eventFrom,
                          setup.eventUntil,
                        ),
                      ),
                      trailing: onChooseEvent == null
                          ? null
                          : const Icon(Icons.swap_horiz_rounded),
                      onTap: onChooseEvent,
                    ),
                    StatStrip(
                      key: const Key('badges-stats'),
                      valueKeys: const [
                        Key('badges-stat-active'),
                        Key('badges-stat-today'),
                        Key('badges-stat-revoked'),
                      ],
                      items: [
                        (
                          value: '${active.length}',
                          label: l10n.badgesStatActive,
                          color: null,
                        ),
                        (
                          value: '$usedToday',
                          label: l10n.badgesStatToday,
                          color: tints.mint.text,
                        ),
                        (
                          value: '$revoked',
                          label: l10n.badgesStatRevoked,
                          color: revoked > 0 ? tints.red.text : null,
                        ),
                      ],
                    ),
                    if (setup.quotaLimit case final limit?) ...[
                      const SizedBox(height: 8),
                      Text(
                        l10n.badgesQuota(setup.quotaUsed, limit),
                        key: const Key('badges-quota'),
                        textAlign: TextAlign.center,
                        style: theme.textTheme.bodySmall,
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: TikeoSizes.cardGap),
        if (!writable) ...[
          padded(
            TintedBanner(
              key: const Key('badges-readonly'),
              tint: tints.amber,
              icon: Icons.lock_rounded,
              title: l10n.badgesReadOnly,
            ),
          ),
          const SizedBox(height: TikeoSizes.cardGap),
        ],
        if (setup.categories.isEmpty)
          padded(
            EmptyState(
              key: const Key('badges-no-category'),
              icon: Icons.category_rounded,
              title: l10n.badgesNoCategoryTitle,
              body: l10n.badgesNoCategoryBody,
              actionLabel: writable ? l10n.badgesFirstCategory : null,
              actionKey: const Key('badges-first-category'),
              onAction: writable
                  ? () => unawaited(
                      context.push(AppRoutes.badgeCategories(eventId)),
                    )
                  : null,
            ),
          )
        else ...[
          if (writable && !selecting) ...[
            padded(
              TikeoPrimaryButton(
                key: const Key('badges-create'),
                label: l10n.badgesCreate,
                icon: Icons.add_rounded,
                onPressed: () =>
                    unawaited(context.push(AppRoutes.newBadge(eventId))),
              ),
            ),
            const SizedBox(height: 8),
            padded(
              OutlinedButton.icon(
                key: const Key('badges-generate'),
                onPressed: onGenerate,
                icon: const Icon(Icons.auto_awesome_motion_rounded),
                label: Text(l10n.badgeGenerateEntry),
              ),
            ),
            const SizedBox(height: 8),
            padded(
              OutlinedButton.icon(
                key: const Key('badges-import'),
                onPressed: () =>
                    unawaited(context.push(AppRoutes.badgeImport(eventId))),
                icon: const Icon(Icons.upload_file_rounded),
                label: Text(l10n.badgeImportEntry),
              ),
            ),
            const SizedBox(height: TikeoSizes.cardGap),
          ],
          if (!selecting &&
              onPrint != null &&
              visible.any((b) => b.isActive)) ...[
            padded(
              OutlinedButton.icon(
                key: const Key('badges-print'),
                onPressed: onPrint,
                icon: const Icon(Icons.print_rounded),
                label: Text(l10n.badgePrintEntry),
              ),
            ),
            const SizedBox(height: TikeoSizes.cardGap),
          ],
          padded(
            TikeoSearchBar(
              hint: l10n.badgesSearchHint,
              fieldKey: const Key('badges-search'),
              onChanged: onQuery,
            ),
          ),
          const SizedBox(height: 8),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(
              horizontal: TikeoSizes.screenMargin,
            ),
            child: Row(
              children: [
                _Chip(
                  key: const Key('badges-filter-all'),
                  label: l10n.badgesFilterAll(active.length),
                  selected: filter.categoryId == null && !filter.revoked,
                  onTap: () => onFilter((categoryId: null, revoked: false)),
                ),
                for (final category in setup.categories)
                  _Chip(
                    key: Key('badges-filter-${category.id}'),
                    label: l10n.badgesFilterCategory(
                      category.name,
                      active.where((b) => b.categoryId == category.id).length,
                    ),
                    color: badgeColor(category.color),
                    selected:
                        filter.categoryId == category.id && !filter.revoked,
                    onTap: () =>
                        onFilter((categoryId: category.id, revoked: false)),
                  ),
                if (revoked > 0)
                  _Chip(
                    key: const Key('badges-filter-revoked'),
                    label: l10n.badgesFilterRevoked(revoked),
                    selected: filter.revoked,
                    onTap: () => onFilter((categoryId: null, revoked: true)),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          if (badges.isEmpty)
            padded(
              EmptyState(
                key: const Key('badges-empty'),
                icon: Icons.badge_rounded,
                title: l10n.badgesEmptyTitle,
                body: writable ? l10n.badgesEmptyBody : null,
              ),
            )
          else if (visible.isEmpty)
            padded(
              Text(
                l10n.badgesNoMatch,
                key: const Key('badges-no-match'),
                textAlign: TextAlign.center,
                style: theme.textTheme.bodyLarge,
              ),
            )
          else ...[
            if (!selecting)
              padded(
                Text(
                  l10n.badgesSelectHint,
                  key: const Key('badges-select-hint'),
                  style: theme.textTheme.bodySmall,
                ),
              ),
            for (final badge in visible)
              Padding(
                key: ValueKey('badge-row-${badge.id}'),
                padding: const EdgeInsets.fromLTRB(
                  TikeoSizes.screenMargin,
                  8,
                  TikeoSizes.screenMargin,
                  0,
                ),
                child: _BadgeRow(
                  badge: badge,
                  setup: setup,
                  selecting: selecting,
                  selected: selected.contains(badge.id),
                  onTap: () => onOpen(badge),
                  onLongPress: () => onSelect(badge),
                ),
              ),
          ],
        ],
      ],
    );
  }
}

class _Chip extends StatelessWidget {
  const new({
    required this.label,
    required this.selected,
    required this.onTap,
    this.color,
    super.key,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;
  final Color? color;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(right: 8),
    child: ChoiceChip(
      avatar: color == null
          ? null
          : CircleAvatar(backgroundColor: color, radius: 6),
      label: Text(label),
      selected: selected,
      onSelected: (_) => onTap(),
    ),
  );
}

class _BadgeRow extends StatelessWidget {
  const new({
    required this.badge,
    required this.setup,
    required this.selecting,
    required this.selected,
    required this.onTap,
    required this.onLongPress,
  });

  final AccessBadge badge;
  final BadgeSetup setup;
  final bool selecting;
  final bool selected;
  final VoidCallback onTap;
  final VoidCallback onLongPress;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final category = setup.category(badge.categoryId);
    return SelectableFrame(
      selected: selected,
      child: TikeoListRow(
        key: Key('badge-${badge.id}'),
        stripe: badgeColor(category?.color ?? '#374151'),
        leading: BadgeAvatar(badge: badge, category: category),
        title: badgeTitle(l10n, badge),
        subtitle: badge.role,
        lines: [
          [
            l10n.badgeNumber(badge.number),
            badgeValidity(l10n, badge, setup),
            if (badge.passagesToday > 0)
              l10n.badgePassagesToday(badge.passagesToday),
          ].join(' · '),
        ],
        badge: Wrap(
          spacing: 6,
          runSpacing: 4,
          children: [
            BadgeCategoryPill(category: category),
            if (!badge.isActive) const BadgeRevokedPill(),
          ],
        ),
        trailing: selecting
            ? Checkbox(
                key: Key('badge-check-${badge.id}'),
                value: selected,
                onChanged: (_) => onTap(),
              )
            : null,
        onTap: onTap,
        onLongPress: selecting ? null : onLongPress,
      ),
    );
  }
}
