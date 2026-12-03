import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ticketsur/app/routes.dart';
import 'package:ticketsur/design_system/components/cards.dart';
import 'package:ticketsur/design_system/components/controls.dart';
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

/// B1 · Volet « Badges » de l'onglet Tickets (ADR 0063, 0069) : chiffres,
/// catégories, liste, sélection multiple (imprimer, copier vers un autre
/// événement, révoquer), bouton « Émettre » commun aux trois volets.
class BadgesVolet extends ConsumerStatefulWidget {
  const new({required this.event, required this.top, super.key});

  final TicketEvent event;

  /// En-tête de l'onglet (avec ces actions), puis la carte du choix de
  /// l'événement et des volets : les mêmes que pour les tickets.
  final Widget Function(List<Widget> actions) top;

  @override
  ConsumerState<BadgesVolet> createState() => _BadgesVoletState();
}

class _BadgesVoletState extends ConsumerState<BadgesVolet> {
  _Filter _filter = (categoryId: null, revoked: false);
  String _query = '';
  final Set<String> _selected = {};
  bool _selecting = false;
  bool _busy = false;

  String get _eventId => widget.event.id;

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

  /// « Émettre » : un badge nominatif, un lot sans nom ou une liste.
  Future<void> _issue(TicketEvent event, BadgeSetup setup) async {
    final l10n = context.l10n;
    final choice = await showModalBottomSheet<String>(
      context: context,
      useRootNavigator: true,
      showDragHandle: true,
      builder: (sheet) {
        Widget option(String key, IconData icon, String title, String body) =>
            ListTile(
              key: Key(key),
              leading: Icon(icon),
              title: Text(title),
              subtitle: Text(body),
              onTap: () => Navigator.of(sheet).pop(key),
            );
        return SafeArea(
          child: SingleChildScrollView(
            key: const Key('badges-issue-sheet'),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Text(
                    l10n.badgesIssueTitle,
                    style: Theme.of(sheet).textTheme.titleLarge,
                  ),
                ),
                const SizedBox(height: 8),
                option(
                  'badges-create',
                  Icons.person_add_alt_1_rounded,
                  l10n.badgesIssueOne,
                  l10n.badgesIssueOneBody,
                ),
                option(
                  'badges-generate',
                  Icons.auto_awesome_motion_rounded,
                  l10n.badgeGenerateEntry,
                  l10n.badgesIssueBatchBody,
                ),
                option(
                  'badges-import',
                  Icons.upload_file_rounded,
                  l10n.badgeImportEntry,
                  l10n.badgesIssueImportBody,
                ),
              ],
            ),
          ),
        );
      },
    );
    if (choice == null || !mounted) return;
    switch (choice) {
      case 'badges-create':
        await context.push(AppRoutes.newBadge(_eventId));
      case 'badges-generate':
        await _generate(event, setup);
      case 'badges-import':
        await context.push(AppRoutes.badgeImport(_eventId));
    }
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
    final event = widget.event;
    final events = ref.watch(eventsProvider).value ?? const <TicketEvent>[];
    final setup = ref.watch(badgeSetupProvider(_eventId));
    final badges = ref.watch(eventBadgesProvider(_eventId));
    final writable = badgesWritable(event);
    final otherEvents = [
      for (final e in events)
        if (e.status != EventStatus.archived) e,
    ];
    final s = setup.value;
    final b = badges.value;
    final visible = b == null ? const <AccessBadge>[] : _visible(b);

    // Actions de l'en-tête, comme celles des tickets.
    final actions = <Widget>[
      if (s != null && visible.any((badge) => badge.isActive))
        IconButton(
          key: const Key('badges-print'),
          tooltip: l10n.badgePrintEntry,
          color: TicketSurColors.white,
          onPressed: () => unawaited(_print(event, s, visible)),
          icon: const Icon(Icons.print_rounded),
        ),
      IconButton(
        key: const Key('badges-design'),
        tooltip: l10n.badgeDesignTitle,
        color: TicketSurColors.white,
        onPressed: () =>
            unawaited(context.push(AppRoutes.badgeDesign(_eventId))),
        icon: const Icon(Icons.palette_rounded),
      ),
      IconButton(
        key: const Key('badges-categories'),
        tooltip: l10n.badgeCategoriesTitle,
        color: TicketSurColors.white,
        onPressed: () =>
            unawaited(context.push(AppRoutes.badgeCategories(_eventId))),
        icon: const Icon(Icons.category_rounded),
      ),
    ];

    final body = switch ((setup, badges)) {
      (AsyncValue(value: final s?), AsyncValue(value: final b?)) => _Content(
        top: widget.top(actions),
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
        onOpen: (badge) => _selecting
            ? _toggle(badge.id)
            : unawaited(context.push(AppRoutes.badge(_eventId, badge.id))),
        onSelect: (badge) => setState(() {
          _selecting = true;
          _selected.add(badge.id);
        }),
      ),
      (AsyncError(:final error), _) ||
      (_, AsyncError(:final error)) => _Failure(
        top: widget.top(actions),
        error: error,
        onRetry: () => unawaited(_refresh()),
      ),
      _ => _Loading(top: widget.top(actions)),
    };

    final visibleIds = [for (final badge in visible) badge.id];
    final selectedActive =
        b?.any((badge) => _selected.contains(badge.id) && badge.isActive) ??
        false;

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
                    onPressed: _busy || !selectedActive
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
        // « Émettre », comme pour les tickets et les invitations.
        floatingActionButton:
            writable && !_selecting && s != null && s.categories.isNotEmpty
            ? FloatingActionButton.extended(
                key: const Key('tickets-issue'),
                heroTag: 'badges-issue',
                onPressed: () => unawaited(_issue(event, s)),
                icon: const Icon(Icons.add_card_rounded),
                label: Text(l10n.ticketsIssue),
              )
            : null,
        body: RefreshIndicator(onRefresh: _refresh, child: body),
      ),
    );
  }
}

class _Loading extends StatelessWidget {
  const new({required this.top});

  final Widget top;

  @override
  Widget build(BuildContext context) => ListView(
    physics: const AlwaysScrollableScrollPhysics(),
    children: [
      top,
      const Padding(
        padding: EdgeInsets.all(TikeoSizes.screenMargin),
        child: Shimmer(child: SkeletonBox(height: 220, radius: 16)),
      ),
    ],
  );
}

class _Failure extends StatelessWidget {
  const new({required this.top, required this.error, required this.onRetry});

  final Widget top;
  final Object error;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      children: [
        top,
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
    required this.top,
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
    required this.onOpen,
    required this.onSelect,
  });

  final Widget top;
  final TicketEvent event;
  final BadgeSetup setup;
  final List<AccessBadge> badges;
  final List<AccessBadge> visible;
  final _Filter filter;
  final bool writable;
  final bool selecting;
  final Set<String> selected;
  final ValueChanged<_Filter> onFilter;
  final ValueChanged<String> onQuery;
  final ValueChanged<AccessBadge> onOpen;
  final ValueChanged<AccessBadge> onSelect;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final tints = context.tints;
    final eventId = event.id;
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
        top,
        // Résumé, comme celui des tickets.
        Padding(
          padding: const EdgeInsets.fromLTRB(
            TikeoSizes.screenMargin,
            TikeoSizes.cardGap,
            TikeoSizes.screenMargin,
            0,
          ),
          child: TikeoCard(
            padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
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
          padded(
            TikeoSearchBar(
              hint: l10n.badgesSearchHint,
              fieldKey: const Key('badges-search'),
              onChanged: onQuery,
            ),
          ),
          const SizedBox(height: 8),
          // Catégories, puis état : comme les types et les statuts des
          // tickets.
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
                  selected: filter.categoryId == null,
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
                    selected: filter.categoryId == category.id,
                    onTap: () => onFilter((
                      categoryId: category.id,
                      revoked: filter.revoked,
                    )),
                  ),
              ],
            ),
          ),
          if (revoked > 0) ...[
            const SizedBox(height: 4),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(
                horizontal: TikeoSizes.screenMargin,
              ),
              child: Row(
                children: [
                  _Chip(
                    key: const Key('badges-state-active'),
                    label: l10n.badgesStatActive,
                    selected: !filter.revoked,
                    onTap: () => onFilter((
                      categoryId: filter.categoryId,
                      revoked: false,
                    )),
                  ),
                  _Chip(
                    key: const Key('badges-filter-revoked'),
                    label: l10n.badgesFilterRevoked(revoked),
                    selected: filter.revoked,
                    onTap: () => onFilter((
                      categoryId: filter.categoryId,
                      revoked: true,
                    )),
                  ),
                ],
              ),
            ),
          ],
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
