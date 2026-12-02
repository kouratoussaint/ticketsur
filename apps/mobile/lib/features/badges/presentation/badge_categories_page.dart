import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ticketsur/app/navigation.dart';
import 'package:ticketsur/app/routes.dart';
import 'package:ticketsur/design_system/components/cards.dart';
import 'package:ticketsur/design_system/components/confirm.dart';
import 'package:ticketsur/design_system/components/controls.dart';
import 'package:ticketsur/design_system/components/hero_header.dart';
import 'package:ticketsur/design_system/ticketsur_spacing.dart';
import 'package:ticketsur/design_system/tikeo_tints.dart';
import 'package:ticketsur/design_system/tikeo_tokens.dart';
import 'package:ticketsur/design_system/widgets/empty_state.dart';
import 'package:ticketsur/design_system/widgets/skeleton.dart';
import 'package:ticketsur/design_system/widgets/toaster.dart';
import 'package:ticketsur/features/badges/application/badge_providers.dart';
import 'package:ticketsur/features/badges/domain/badge.dart';
import 'package:ticketsur/features/badges/presentation/badge_widgets.dart';
import 'package:ticketsur/features/events/application/event_providers.dart';
import 'package:ticketsur/features/events/domain/event.dart';
import 'package:ticketsur/l10n/l10n.dart';

/// Catégories de badges d'un événement (B2 en feuille).
class BadgeCategoriesPage extends ConsumerWidget {
  const new({required this.eventId, super.key});

  final String eventId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final event = ref.watch(eventByIdProvider(eventId));
    final setup = ref.watch(badgeSetupProvider(eventId));
    final writable = event != null && badgesWritable(event);

    Future<void> open(BadgeSetup setup, [BadgeCategory? category]) async {
      if (event == null) return;
      final saved = await showBadgeCategorySheet(
        context,
        event: event,
        setup: setup,
        category: category,
      );
      if (saved ?? false) refreshBadges(ref, eventId);
    }

    final content = switch (setup) {
      AsyncData(:final value) => [
        Text(
          l10n.badgeCategoriesRules,
          key: const Key('badge-categories-rules'),
          style: theme.textTheme.bodyMedium,
        ),
        const SizedBox(height: TikeoSizes.cardGap),
        if (value.categories.isEmpty)
          EmptyState(
            key: const Key('badge-categories-empty'),
            icon: Icons.category_rounded,
            title: l10n.badgesNoCategoryTitle,
            body: l10n.badgeCategoriesEmptyBody,
          ),
        for (final category in value.categories)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: TikeoListRow(
              key: Key('badge-category-${category.id}'),
              stripe: badgeColor(category.color),
              leading: CircleAvatar(
                radius: 14,
                backgroundColor: badgeColor(category.color),
              ),
              title: category.name,
              lines: [
                [
                  l10n.badgeCategoryCount(category.badges),
                  badgeValidityLabel(
                    l10n,
                    category.validFrom ?? value.eventFrom,
                    category.validUntil ?? value.eventUntil,
                  ),
                  if (category.photoRequired) l10n.badgeCategoryPhotoRequired,
                ].join(' · '),
              ],
              onTap: writable ? () => unawaited(open(value, category)) : null,
              chevron: writable,
            ),
          ),
        if (writable) ...[
          const SizedBox(height: 8),
          TikeoPrimaryButton(
            key: const Key('badge-categories-add'),
            label: l10n.badgeCategoryNew,
            icon: Icons.add_rounded,
            onPressed: () => unawaited(open(value)),
          ),
        ],
      ],
      AsyncError(:final error) => [
        EmptyState(
          key: const Key('badge-categories-error'),
          icon: Icons.wifi_off_rounded,
          title: badgeFailureMessage(l10n, error),
          actionLabel: l10n.badgesRetry,
          onAction: () => ref.invalidate(badgeSetupProvider(eventId)),
        ),
      ],
      _ => [const Shimmer(child: SkeletonBox(height: 160, radius: 16))],
    };

    return Scaffold(
      body: ListView(
        key: const Key('badge-categories'),
        padding: const EdgeInsets.only(bottom: TikeoSizes.sectionGap),
        children: [
          TikeoHeroHeader(
            title: l10n.badgeCategoriesTitle,
            subtitle: event?.title,
            onBack: () => context.popOr(AppRoutes.badges(eventId)),
            overlap: 0,
          ),
          const SizedBox(height: TikeoSizes.cardGap),
          for (final child in content)
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: TikeoSizes.screenMargin,
              ),
              child: child,
            ),
        ],
      ),
    );
  }
}

/// B2 · Créer ou modifier une catégorie. Renvoie vrai si elle a été
/// enregistrée ou supprimée.
Future<bool?> showBadgeCategorySheet(
  BuildContext context, {
  required TicketEvent event,
  required BadgeSetup setup,
  BadgeCategory? category,
}) => showModalBottomSheet<bool>(
  context: context,
  useRootNavigator: true,
  isScrollControlled: true,
  showDragHandle: true,
  useSafeArea: true,
  builder: (_) =>
      _CategorySheet(event: event, setup: setup, category: category),
);

class _CategorySheet extends ConsumerStatefulWidget {
  const new({required this.event, required this.setup, this.category});

  final TicketEvent event;
  final BadgeSetup setup;
  final BadgeCategory? category;

  @override
  ConsumerState<_CategorySheet> createState() => _CategorySheetState();
}

class _CategorySheetState extends ConsumerState<_CategorySheet> {
  late final _name = TextEditingController(text: widget.category?.name ?? '');
  late String _color =
      widget.category?.color ??
      badgeCategoryColors[widget.setup.categories.length %
          badgeCategoryColors.length];
  late bool _photo = widget.category?.photoRequired ?? false;
  late bool _wholeEvent =
      widget.category?.validFrom == null && widget.category?.validUntil == null;
  late BadgeDay _from = widget.category?.validFrom ?? widget.setup.eventFrom;
  late BadgeDay _until = widget.category?.validUntil ?? widget.setup.eventUntil;
  String? _error;
  bool _busy = false;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  Future<void> _pickDay({required bool from}) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: (from ? _from : _until).date,
      firstDate: widget.setup.eventFrom.date,
      lastDate: widget.setup.eventUntil.date,
    );
    if (picked == null) return;
    setState(() {
      final day = BadgeDay.of(picked);
      if (from) {
        _from = day;
        if (_until.compareTo(day) < 0) _until = day;
      } else {
        _until = day;
        if (_from.compareTo(day) > 0) _from = day;
      }
    });
  }

  Future<void> _submit() async {
    final l10n = context.l10n;
    if (_name.text.trim().isEmpty) {
      setState(() => _error = l10n.badgeErrorCategoryName);
      return;
    }
    setState(() {
      _busy = true;
      _error = null;
    });
    final repository = ref.read(badgeRepositoryProvider);
    try {
      final from = _wholeEvent ? null : _from;
      final until = _wholeEvent ? null : _until;
      if (widget.category case final category?) {
        await repository.updateCategory(
          category.id,
          name: _name.text.trim(),
          color: _color,
          photoRequired: _photo,
          validFrom: from,
          validUntil: until,
        );
      } else {
        await repository.createCategory(
          widget.event.id,
          name: _name.text.trim(),
          color: _color,
          photoRequired: _photo,
          validFrom: from,
          validUntil: until,
        );
      }
      if (mounted) Navigator.of(context).pop(true);
    } on BadgeFailure catch (failure) {
      if (mounted) {
        setState(() => _error = badgeFailureMessage(l10n, failure));
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _delete(BadgeCategory category) async {
    final l10n = context.l10n;
    final confirmed = await confirmAction(
      context,
      title: l10n.badgeCategoryDeleteTitle(category.name),
      confirmLabel: l10n.badgeCategoryDelete,
      danger: true,
      confirmKey: const Key('badge-category-delete-confirm'),
    );
    if (!confirmed || !mounted) return;
    setState(() => _busy = true);
    try {
      await ref.read(badgeRepositoryProvider).deleteCategory(category.id);
      if (mounted) {
        Toaster.of(context).success(l10n.badgeCategoryDeleted);
        Navigator.of(context).pop(true);
      }
    } on BadgeFailure catch (failure) {
      if (mounted) {
        setState(() => _error = badgeFailureMessage(l10n, failure));
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final category = widget.category;
    return Padding(
      padding: EdgeInsets.only(
        left: TicketSurSpacing.md,
        right: TicketSurSpacing.md,
        bottom: MediaQuery.viewInsetsOf(context).bottom + TicketSurSpacing.md,
      ),
      child: SingleChildScrollView(
        key: const Key('badge-category-sheet'),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              category == null ? l10n.badgeCategoryNew : l10n.badgeCategoryEdit,
              style: theme.textTheme.titleLarge,
            ),
            const SizedBox(height: TicketSurSpacing.md),
            TextField(
              key: const Key('badge-category-name'),
              controller: _name,
              maxLength: 40,
              textCapitalization: TextCapitalization.sentences,
              decoration: InputDecoration(
                labelText: l10n.badgeCategoryName,
                hintText: l10n.badgeCategoryNameHint,
              ),
            ),
            const SizedBox(height: TicketSurSpacing.xs),
            Text(l10n.badgeCategoryColor, style: theme.textTheme.titleSmall),
            const SizedBox(height: 8),
            Wrap(
              spacing: 12,
              runSpacing: 12,
              children: [
                for (final (index, hex) in badgeCategoryColors.indexed)
                  Semantics(
                    selected: _color == hex,
                    button: true,
                    label: l10n.badgeCategoryColorLabel(index + 1),
                    child: InkResponse(
                      key: Key('badge-category-color-$index'),
                      radius: 26,
                      onTap: () => setState(() => _color = hex),
                      child: CircleAvatar(
                        radius: 20,
                        backgroundColor: badgeColor(hex),
                        child: _color == hex
                            ? const Icon(
                                Icons.check_rounded,
                                color: Colors.white,
                              )
                            : null,
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: TicketSurSpacing.sm),
            SwitchListTile(
              key: const Key('badge-category-whole-event'),
              contentPadding: EdgeInsets.zero,
              value: _wholeEvent,
              title: Text(l10n.badgeWholeEvent),
              subtitle: Text(
                badgeValidityLabel(
                  l10n,
                  widget.setup.eventFrom,
                  widget.setup.eventUntil,
                ),
              ),
              onChanged: (value) => setState(() => _wholeEvent = value),
            ),
            if (!_wholeEvent)
              BadgeDayRange(
                from: _from,
                until: _until,
                keyPrefix: 'badge-category',
                onPick: (from) => unawaited(_pickDay(from: from)),
              ),
            SwitchListTile(
              key: const Key('badge-category-photo'),
              contentPadding: EdgeInsets.zero,
              value: _photo,
              title: Text(l10n.badgeCategoryPhotoSwitch),
              subtitle: Text(l10n.badgeCategoryPhotoHint),
              onChanged: (value) => setState(() => _photo = value),
            ),
            TintedBanner(
              key: const Key('badge-category-rules'),
              tint: context.tints.mint,
              icon: Icons.door_front_door_rounded,
              title: l10n.badgeCategoryRulesTitle,
            ),
            if (_error case final error?) ...[
              const SizedBox(height: TicketSurSpacing.sm),
              Text(
                error,
                key: const Key('badge-category-error'),
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.error,
                ),
              ),
            ],
            const SizedBox(height: TicketSurSpacing.md),
            TikeoPrimaryButton(
              key: const Key('badge-category-submit'),
              label: category == null
                  ? l10n.badgeCategoryCreate
                  : l10n.badgeCategorySave,
              busy: _busy,
              onPressed: _busy ? null : () => unawaited(_submit()),
            ),
            if (category != null && category.badges + category.revoked == 0)
              TextButton.icon(
                key: const Key('badge-category-delete'),
                onPressed: _busy ? null : () => unawaited(_delete(category)),
                icon: const Icon(Icons.delete_rounded),
                label: Text(l10n.badgeCategoryDelete),
              ),
          ],
        ),
      ),
    );
  }
}
