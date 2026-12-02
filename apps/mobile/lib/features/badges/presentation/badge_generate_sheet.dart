import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ticketsur/design_system/components/cards.dart';
import 'package:ticketsur/design_system/components/controls.dart';
import 'package:ticketsur/design_system/ticketsur_spacing.dart';
import 'package:ticketsur/design_system/tikeo_tints.dart';
import 'package:ticketsur/design_system/widgets/toaster.dart';
import 'package:ticketsur/features/badges/application/badge_providers.dart';
import 'package:ticketsur/features/badges/domain/badge.dart';
import 'package:ticketsur/features/badges/presentation/badge_widgets.dart';
import 'package:ticketsur/features/events/domain/event.dart';
import 'package:ticketsur/l10n/l10n.dart';

/// Badges générés en une fois au plus.
const int maxGeneratedBadges = 500;

/// Générer des badges sans nom, par lot (ADR 0065) : catégorie, nombre,
/// validité. Nom, fonction et photo peuvent s'ajouter ensuite, badge par
/// badge. Renvoie le nombre de badges créés.
Future<int?> showBadgeGenerateSheet(
  BuildContext context, {
  required TicketEvent event,
  required BadgeSetup setup,
}) => showModalBottomSheet<int>(
  context: context,
  useRootNavigator: true,
  isScrollControlled: true,
  showDragHandle: true,
  useSafeArea: true,
  builder: (_) => _GenerateSheet(event: event, setup: setup),
);

class _GenerateSheet extends ConsumerStatefulWidget {
  const new({required this.event, required this.setup});

  final TicketEvent event;
  final BadgeSetup setup;

  @override
  ConsumerState<_GenerateSheet> createState() => _GenerateSheetState();
}

class _GenerateSheetState extends ConsumerState<_GenerateSheet> {
  late String? _categoryId = widget.setup.categories
      .where((c) => !c.photoRequired)
      .firstOrNull
      ?.id;
  final _count = TextEditingController(text: '10');
  late bool _wholeEvent;
  late BadgeDay _from;
  late BadgeDay _until;
  bool _busy = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _applyCategoryValidity();
  }

  @override
  void dispose() {
    _count.dispose();
    super.dispose();
  }

  BadgeCategory? get _category =>
      _categoryId == null ? null : widget.setup.category(_categoryId!);

  int? get _number => int.tryParse(_count.text.trim());

  void _applyCategoryValidity() {
    final category = _category;
    _wholeEvent = category?.validFrom == null && category?.validUntil == null;
    _from = category?.validFrom ?? widget.setup.eventFrom;
    _until = category?.validUntil ?? widget.setup.eventUntil;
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
    final count = _number;
    final category = _category;
    if (category == null) {
      setState(() => _error = l10n.badgeErrorCategoryNotFound);
      return;
    }
    if (count == null || count < 1 || count > maxGeneratedBadges) {
      setState(() => _error = l10n.badgeGenerateCountError(maxGeneratedBadges));
      return;
    }
    if (widget.setup.quotaLimit case final limit?
        when widget.setup.quotaUsed + count > limit) {
      setState(
        () => _error = l10n.badgeImportOverQuota(
          (limit - widget.setup.quotaUsed).clamp(0, limit),
        ),
      );
      return;
    }
    setState(() {
      _busy = true;
      _error = null;
    });
    final toast = Toaster.of(context);
    try {
      final created = await ref.read(badgeRepositoryProvider).create(
        widget.event.id,
        [
          for (var i = 0; i < count; i++)
            BadgeDraft(
              categoryId: category.id,
              validFrom: _wholeEvent ? null : _from,
              validUntil: _wholeEvent ? null : _until,
            ),
        ],
      );
      toast.success(
        l10n.badgeGenerated(created.length, category.name),
        key: const Key('badge-generated'),
      );
      if (mounted) Navigator.of(context).pop(created.length);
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
    final count = _number;
    return Padding(
      padding: EdgeInsets.only(
        left: TicketSurSpacing.md,
        right: TicketSurSpacing.md,
        bottom: MediaQuery.viewInsetsOf(context).bottom + TicketSurSpacing.md,
      ),
      child: SingleChildScrollView(
        key: const Key('badge-generate-sheet'),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(l10n.badgeGenerateTitle, style: theme.textTheme.titleLarge),
            const SizedBox(height: TicketSurSpacing.xs),
            Text(l10n.badgeGenerateBody, style: theme.textTheme.bodyMedium),
            const SizedBox(height: TicketSurSpacing.md),
            Text(l10n.badgeFormCategory, style: theme.textTheme.titleSmall),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final c in widget.setup.categories)
                  ChoiceChip(
                    key: Key('badge-generate-category-${c.id}'),
                    avatar: CircleAvatar(
                      backgroundColor: badgeColor(c.color),
                      radius: 7,
                    ),
                    label: Text(c.name),
                    selected: c.id == _categoryId,
                    // Photo obligatoire : un badge sans photo ne s'imprime pas.
                    onSelected: c.photoRequired
                        ? null
                        : (_) => setState(() {
                            _categoryId = c.id;
                            _applyCategoryValidity();
                          }),
                  ),
              ],
            ),
            if (widget.setup.categories.any((c) => c.photoRequired)) ...[
              const SizedBox(height: 6),
              Text(
                l10n.badgeGeneratePhotoCategories,
                key: const Key('badge-generate-photo-note'),
                style: theme.textTheme.bodySmall,
              ),
            ],
            const SizedBox(height: TicketSurSpacing.md),
            TextField(
              key: const Key('badge-generate-count'),
              controller: _count,
              keyboardType: TextInputType.number,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              maxLength: 3,
              decoration: InputDecoration(
                labelText: l10n.badgeGenerateCount,
                helperText: l10n.badgeGenerateCountHint(maxGeneratedBadges),
              ),
              onChanged: (_) => setState(() => _error = null),
            ),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final n in const [10, 25, 50, 100])
                  ActionChip(
                    key: Key('badge-generate-quick-$n'),
                    label: Text('$n'),
                    onPressed: () => setState(() {
                      _count.text = '$n';
                      _error = null;
                    }),
                  ),
              ],
            ),
            const SizedBox(height: TicketSurSpacing.sm),
            SwitchListTile(
              key: const Key('badge-generate-whole-event'),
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
                keyPrefix: 'badge-generate',
                onPick: (from) => unawaited(_pickDay(from: from)),
              ),
            TintedBanner(
              key: const Key('badge-generate-later'),
              tint: context.tints.mint,
              icon: Icons.edit_note_rounded,
              title: l10n.badgeGenerateLater,
            ),
            if (_error case final error?) ...[
              const SizedBox(height: TicketSurSpacing.sm),
              Text(
                error,
                key: const Key('badge-generate-error'),
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.error,
                ),
              ),
            ],
            const SizedBox(height: TicketSurSpacing.md),
            TikeoPrimaryButton(
              key: const Key('badge-generate-submit'),
              label: l10n.badgeGenerateSubmit(count ?? 0),
              icon: Icons.auto_awesome_motion_rounded,
              busy: _busy,
              onPressed: _busy || _categoryId == null
                  ? null
                  : () => unawaited(_submit()),
            ),
          ],
        ),
      ),
    );
  }
}
