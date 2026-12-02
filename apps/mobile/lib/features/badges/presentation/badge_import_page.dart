import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ticketsur/app/navigation.dart';
import 'package:ticketsur/app/routes.dart';
import 'package:ticketsur/design_system/components/cards.dart';
import 'package:ticketsur/design_system/components/controls.dart';
import 'package:ticketsur/design_system/components/hero_header.dart';
import 'package:ticketsur/design_system/ticketsur_spacing.dart';
import 'package:ticketsur/design_system/tikeo_tints.dart';
import 'package:ticketsur/design_system/widgets/toaster.dart';
import 'package:ticketsur/features/badges/application/badge_providers.dart';
import 'package:ticketsur/features/badges/domain/badge.dart';
import 'package:ticketsur/features/badges/domain/badge_import.dart';
import 'package:ticketsur/features/badges/presentation/badge_widgets.dart';
import 'package:ticketsur/features/ticket_import/application/import_providers.dart';
import 'package:ticketsur/features/ticket_import/domain/table_reader.dart';
import 'package:ticketsur/l10n/l10n.dart';

/// Import d'une liste de badges (Excel ou CSV) : une ligne par personne,
/// colonnes reconnues par leur en-tête ; les photos s'ajoutent ensuite.
class BadgeImportPage extends ConsumerStatefulWidget {
  const new({required this.eventId, super.key});

  final String eventId;

  @override
  ConsumerState<BadgeImportPage> createState() => _BadgeImportPageState();
}

class _BadgeImportPageState extends ConsumerState<BadgeImportPage> {
  CellTable? _table;
  String? _fileName;
  String? _fileError;
  String? _defaultCategoryId;
  bool _busy = false;
  String? _error;

  /// 1 000 lignes au plus par fichier (envoyées par 500).
  static const int maxRows = 1000;

  Future<void> _pick() async {
    final l10n = context.l10n;
    PickedFile? picked;
    try {
      picked = await ref.read(importFilePickerProvider)();
    } on ImportFileTooLarge {
      setState(() => _fileError = l10n.importErrorTooLarge);
      return;
    } on Object {
      setState(() => _fileError = l10n.importErrorUnreadable);
      return;
    }
    if (picked == null || !mounted) return;
    try {
      final table = readTable(picked.name, picked.bytes);
      setState(() {
        _table = table;
        _fileName = picked!.name;
        _fileError = null;
        _error = null;
      });
    } on TableReadFailure catch (failure) {
      setState(() {
        _table = null;
        _fileError = switch (failure) {
          TableReadFailure.unsupported => l10n.importErrorUnsupported,
          TableReadFailure.legacyExcel => l10n.importErrorLegacy,
          TableReadFailure.unreadable => l10n.importErrorUnreadable,
        };
      });
    }
  }

  Future<void> _submit(List<BadgeDraft> drafts) async {
    final l10n = context.l10n;
    final toast = Toaster.of(context);
    setState(() {
      _busy = true;
      _error = null;
    });
    var created = 0;
    try {
      final repository = ref.read(badgeRepositoryProvider);
      for (var start = 0; start < drafts.length; start += 500) {
        final chunk = drafts.sublist(
          start,
          (start + 500).clamp(0, drafts.length),
        );
        created += (await repository.create(widget.eventId, chunk)).length;
      }
      toast.success(
        l10n.badgeImportDone(created),
        key: const Key('badge-import-done'),
      );
      refreshBadges(ref, widget.eventId);
      if (mounted) context.popOr(AppRoutes.badges(widget.eventId));
    } on BadgeFailure catch (failure) {
      refreshBadges(ref, widget.eventId);
      if (mounted) {
        setState(
          () => _error = created == 0
              ? badgeFailureMessage(l10n, failure)
              : l10n.badgeImportPartial(
                  created,
                  badgeFailureMessage(l10n, failure),
                ),
        );
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  String _problem(AppLocalizations l10n, BadgeImportRow row) =>
      switch (row.problem) {
        BadgeRowProblem.nameMissing => l10n.importProblemNameMissing,
        BadgeRowProblem.nameTooLong => l10n.importProblemNameTooLong,
        BadgeRowProblem.phoneInvalid => l10n.importProblemPhone,
        BadgeRowProblem.textTooLong => l10n.badgeImportProblemText,
        BadgeRowProblem.categoryUnknown when row.categoryLabel != null =>
          l10n.importProblemCategory(row.categoryLabel!),
        _ => l10n.importProblemNoCategory,
      };

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final tints = context.tints;
    final setup = ref.watch(badgeSetupProvider(widget.eventId)).value;
    final categories = setup?.categories ?? const <BadgeCategory>[];
    final defaultId = _defaultCategoryId ?? categories.firstOrNull?.id;
    final plan = switch (_table) {
      final table? => buildBadgeImportPlan(
        table,
        categories: categories,
        defaultCategoryId: defaultId,
      ),
      null => null,
    };
    final drafts = plan?.drafts ?? const <BadgeDraft>[];
    final problems = plan?.problems ?? const <BadgeImportRow>[];
    final tooMany = (plan?.rows.length ?? 0) > maxRows;
    final noName = plan != null && !plan.columns.contains(BadgeColumn.name);
    final quota = setup?.quotaLimit;
    final overQuota = quota != null && setup!.quotaUsed + drafts.length > quota;

    return Scaffold(
      appBar: TikeoAppBar(title: Text(l10n.badgeImportTitle)),
      body: SingleChildScrollView(
        key: const Key('badge-import'),
        padding: const EdgeInsets.all(TicketSurSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(l10n.badgeImportIntro, style: theme.textTheme.bodyMedium),
            const SizedBox(height: TicketSurSpacing.md),
            OutlinedButton.icon(
              key: const Key('badge-import-pick'),
              onPressed: _busy ? null : () => unawaited(_pick()),
              icon: const Icon(Icons.upload_file_rounded),
              label: Text(_table == null ? l10n.importPick : l10n.importChange),
            ),
            if (_fileName case final name?) ...[
              const SizedBox(height: 8),
              Text(name, style: theme.textTheme.bodySmall),
            ],
            if (_fileError case final error?) ...[
              const SizedBox(height: TicketSurSpacing.sm),
              TintedBanner(
                key: const Key('badge-import-file-error'),
                tint: tints.red,
                icon: Icons.error_rounded,
                title: error,
              ),
            ],
            if (categories.isEmpty) ...[
              const SizedBox(height: TicketSurSpacing.sm),
              TintedBanner(
                key: const Key('badge-import-no-category'),
                tint: tints.amber,
                icon: Icons.category_rounded,
                title: l10n.badgesNoCategoryBody,
              ),
            ],
            if (plan != null && categories.isNotEmpty) ...[
              const SizedBox(height: TicketSurSpacing.md),
              Text(
                l10n.importDefaultCategory,
                style: theme.textTheme.titleSmall,
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final category in categories)
                    ChoiceChip(
                      key: Key('badge-import-default-${category.id}'),
                      avatar: CircleAvatar(
                        backgroundColor: badgeColor(category.color),
                        radius: 7,
                      ),
                      label: Text(category.name),
                      selected: category.id == defaultId,
                      onSelected: (_) =>
                          setState(() => _defaultCategoryId = category.id),
                    ),
                ],
              ),
              const SizedBox(height: TicketSurSpacing.md),
              TikeoCard(
                key: const Key('badge-import-summary'),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      l10n.badgeImportReady(drafts.length),
                      key: const Key('badge-import-ready'),
                      style: theme.textTheme.titleMedium,
                    ),
                    if (problems.isNotEmpty)
                      Text(
                        l10n.importErrorCount(problems.length),
                        key: const Key('badge-import-errors'),
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: tints.red.text,
                        ),
                      ),
                    if (quota != null)
                      Text(
                        l10n.badgesQuota(setup!.quotaUsed, quota),
                        style: theme.textTheme.bodySmall,
                      ),
                    const SizedBox(height: 8),
                    Text(
                      l10n.badgeImportPhotosLater,
                      style: theme.textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
              if (noName) ...[
                const SizedBox(height: TicketSurSpacing.sm),
                TintedBanner(
                  key: const Key('badge-import-no-name'),
                  tint: tints.red,
                  icon: Icons.error_rounded,
                  title: l10n.importErrorNoName,
                ),
              ],
              if (tooMany) ...[
                const SizedBox(height: TicketSurSpacing.sm),
                TintedBanner(
                  key: const Key('badge-import-too-many'),
                  tint: tints.red,
                  icon: Icons.error_rounded,
                  title: l10n.badgeImportTooMany(maxRows),
                ),
              ],
              if (overQuota) ...[
                const SizedBox(height: TicketSurSpacing.sm),
                TintedBanner(
                  key: const Key('badge-import-quota'),
                  tint: tints.amber,
                  icon: Icons.warning_rounded,
                  title: l10n.badgeImportOverQuota(quota - setup.quotaUsed),
                ),
              ],
              if (problems.isNotEmpty) ...[
                const SizedBox(height: TicketSurSpacing.md),
                Text(l10n.importErrorsTitle, style: theme.textTheme.titleSmall),
                for (final row in problems.take(20))
                  Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: Text(
                      l10n.importLine(row.line, _problem(l10n, row)),
                      key: Key('badge-import-problem-${row.line}'),
                      style: theme.textTheme.bodyMedium,
                    ),
                  ),
                if (problems.length > 20)
                  Text(l10n.importMore(problems.length - 20)),
              ],
              if (drafts.isNotEmpty) ...[
                const SizedBox(height: TicketSurSpacing.md),
                Text(
                  l10n.badgeImportPreview,
                  style: theme.textTheme.titleSmall,
                ),
                for (final (index, draft) in drafts.take(10).indexed)
                  ListTile(
                    key: Key('badge-import-row-$index'),
                    contentPadding: EdgeInsets.zero,
                    leading: CircleAvatar(
                      radius: 8,
                      backgroundColor: badgeColor(
                        setup?.category(draft.categoryId)?.color ?? '#374151',
                      ),
                    ),
                    title: Text(draft.holderName ?? ''),
                    subtitle: Text(
                      [
                        setup?.category(draft.categoryId)?.name ?? '',
                        ?draft.jobTitle,
                        ?draft.company,
                      ].where((t) => t.isNotEmpty).join(' · '),
                    ),
                  ),
                if (drafts.length > 10)
                  Text(l10n.importMore(drafts.length - 10)),
              ],
            ],
            if (_error case final error?) ...[
              const SizedBox(height: TicketSurSpacing.sm),
              Text(
                error,
                key: const Key('badge-import-error'),
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.error,
                ),
              ),
            ],
            const SizedBox(height: TicketSurSpacing.md),
            TikeoPrimaryButton(
              key: const Key('badge-import-submit'),
              label: l10n.badgeImportSubmit(drafts.length),
              icon: Icons.badge_rounded,
              busy: _busy,
              onPressed:
                  drafts.isEmpty || noName || tooMany || _busy || overQuota
                  ? null
                  : () => unawaited(_submit(drafts)),
            ),
          ],
        ),
      ),
    );
  }
}
