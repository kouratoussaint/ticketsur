import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ticketsur/design_system/components/cards.dart';
import 'package:ticketsur/design_system/components/controls.dart';
import 'package:ticketsur/design_system/components/hero_header.dart';
import 'package:ticketsur/design_system/components/tiles.dart';
import 'package:ticketsur/design_system/ticketsur_spacing.dart';
import 'package:ticketsur/design_system/tikeo_tints.dart';
import 'package:ticketsur/design_system/widgets/toaster.dart';
import 'package:ticketsur/features/badges/application/badge_providers.dart';
import 'package:ticketsur/features/badges/domain/badge.dart';
import 'package:ticketsur/features/badges/presentation/artwork/badge_artwork.dart';
import 'package:ticketsur/features/badges/presentation/badge_print.dart';
import 'package:ticketsur/features/badges/presentation/badge_schematic.dart';
import 'package:ticketsur/features/badges/presentation/badge_widgets.dart';
import 'package:ticketsur/features/events/application/event_providers.dart';
import 'package:ticketsur/features/organizations/application/organization_providers.dart';
import 'package:ticketsur/l10n/l10n.dart';

/// Nom d'un des 13 designs de badges.
String badgeDesignName(AppLocalizations l10n, int design) => switch (design) {
  1 => l10n.badgeDesign1,
  2 => l10n.badgeDesign2,
  3 => l10n.badgeDesign3,
  4 => l10n.badgeDesign4,
  5 => l10n.badgeDesign5,
  6 => l10n.badgeDesign6,
  7 => l10n.badgeDesign7,
  8 => l10n.badgeDesign8,
  9 => l10n.badgeDesign9,
  10 => l10n.badgeDesign10,
  11 => l10n.badgeDesign11,
  12 => l10n.badgeDesign12,
  _ => l10n.badgeDesign13,
};

/// Libellé d'une information affichée.
String badgeFieldLabel(AppLocalizations l10n, String key) => switch (key) {
  'photo' => l10n.badgeFieldPhoto,
  'job_title' => l10n.badgeFieldJob,
  'company' => l10n.badgeFieldCompany,
  'category_name' => l10n.badgeFieldCategoryName,
  'category_color' => l10n.badgeFieldCategoryColor,
  'validity' => l10n.badgeFieldValidity,
  'number' => l10n.badgeFieldNumber,
  'event' => l10n.badgeFieldEvent,
  'logo' => l10n.badgeFieldLogo,
  'personal_notice' => l10n.badgeFieldPersonal,
  _ => l10n.badgeFieldSeal,
};

/// B11 · Design des badges : 13 designs, par événement ou par catégorie,
/// et informations affichées (activer / désactiver). Aperçu simplifié : le
/// rendu final et l'import d'un design arrivent avec l'impression (PR 3).
class BadgeDesignPage extends ConsumerWidget {
  const new({required this.eventId, this.embedded = false, super.key});

  final String eventId;

  /// Dans l'onglet « Badges » de « Modèles et designs » (ADR 0069) : sans
  /// barre de titre.
  final bool embedded;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final setup = ref.watch(badgeSetupProvider(eventId));
    // Rechargement après un enregistrement : l'éditeur reste affiché.
    final body = switch (setup) {
      AsyncValue(value: final value?) => _Editor(
        key: ValueKey('badge-design-$eventId'),
        eventId: eventId,
        setup: value,
      ),
      AsyncError(:final error) => Center(
        child: Padding(
          padding: const EdgeInsets.all(TicketSurSpacing.md),
          child: Text(
            badgeFailureMessage(l10n, error),
            key: const Key('badge-design-error'),
            textAlign: TextAlign.center,
          ),
        ),
      ),
      _ => const Center(child: CircularProgressIndicator()),
    };
    if (embedded) return body;
    return Scaffold(
      appBar: TikeoAppBar(title: Text(l10n.badgeDesignTitle)),
      body: body,
    );
  }
}

/// Réglage en cours d'édition pour l'événement ou une catégorie.
typedef _Draft = ({
  bool inherit,
  Map<String, Object?> design,
  Map<String, bool> fields,
});

class _Editor extends ConsumerStatefulWidget {
  const new({required this.eventId, required this.setup, super.key});

  final String eventId;
  final BadgeSetup setup;

  @override
  ConsumerState<_Editor> createState() => _EditorState();
}

class _EditorState extends ConsumerState<_Editor> {
  late BadgeSetup _setup = widget.setup;

  /// Catégorie réglée ; `null` : l'événement.
  String? _scope;
  late _Draft _draft = _draftFor(null);
  BadgeFormat _format = BadgeFormat.a6;
  bool _busy = false;

  _Draft _draftFor(String? categoryId) {
    final event = (
      inherit: false,
      design: Map<String, Object?>.of(_setup.design),
      fields: badgeFieldsOf(_setup.fields),
    );
    if (categoryId == null) return event;
    final category = _setup.category(categoryId);
    if (category == null ||
        (category.design == null && category.fields == null)) {
      return (inherit: true, design: event.design, fields: event.fields);
    }
    return (
      inherit: false,
      design: Map<String, Object?>.of(category.design ?? _setup.design),
      fields: badgeFieldsOf(category.fields ?? _setup.fields),
    );
  }

  void _select(String? scope) => setState(() {
    _scope = scope;
    _draft = _draftFor(scope);
  });

  void _update({
    bool? inherit,
    Map<String, Object?>? design,
    Map<String, bool>? fields,
  }) => setState(
    () => _draft = (
      inherit: inherit ?? _draft.inherit,
      design: design ?? _draft.design,
      fields: fields ?? _draft.fields,
    ),
  );

  Future<void> _save() async {
    final l10n = context.l10n;
    final toast = Toaster.of(context);
    setState(() => _busy = true);
    try {
      final setup = await ref
          .read(badgeRepositoryProvider)
          .saveDesign(
            widget.eventId,
            categoryId: _scope,
            design: _draft.inherit ? null : _draft.design,
            fields: _draft.inherit ? null : _draft.fields,
          );
      setState(() => _setup = setup);
      ref.invalidate(badgeSetupProvider(widget.eventId));
      toast.success(
        l10n.badgeDesignSaved,
        key: const Key('badge-design-saved'),
      );
    } on BadgeFailure catch (failure) {
      toast.error(badgeFailureMessage(l10n, failure));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final tints = context.tints;
    final event = ref.watch(eventByIdProvider(widget.eventId));
    final category = _scope == null
        ? _setup.categories.firstOrNull
        : _setup.category(_scope!);
    final designNumber = badgeDesignNumber(_draft.design);
    final editable = !_draft.inherit;
    final previewDesign = designNumber ?? 1;
    final logoUrl = ref.watch(activeOrganizationProvider)?.logoUrl;

    // Formulaire de taille raisonnable : tout est construit.
    return SingleChildScrollView(
      key: const Key('badge-design'),
      padding: const EdgeInsets.all(TicketSurSpacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(l10n.badgeDesignIntro, style: theme.textTheme.bodyMedium),
          const SizedBox(height: TicketSurSpacing.sm),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              ChoiceChip(
                key: const Key('badge-design-scope-event'),
                label: Text(l10n.badgeDesignScopeEvent),
                selected: _scope == null,
                onSelected: (_) => _select(null),
              ),
              for (final c in _setup.categories)
                ChoiceChip(
                  key: Key('badge-design-scope-${c.id}'),
                  avatar: CircleAvatar(
                    backgroundColor: badgeColor(c.color),
                    radius: 7,
                  ),
                  label: Text(c.name),
                  selected: _scope == c.id,
                  onSelected: (_) => _select(c.id),
                ),
            ],
          ),
          if (_scope != null)
            SwitchListTile(
              key: const Key('badge-design-inherit'),
              contentPadding: EdgeInsets.zero,
              value: _draft.inherit,
              title: Text(l10n.badgeDesignInherit),
              subtitle: Text(l10n.badgeDesignInheritHint),
              onChanged: (value) => value
                  ? _update(
                      inherit: true,
                      design: _setup.design,
                      fields: badgeFieldsOf(_setup.fields),
                    )
                  : _update(inherit: false),
            ),
          const SizedBox(height: TicketSurSpacing.sm),
          Center(
            child: Wrap(
              spacing: 8,
              children: [
                for (final (format, label) in [
                  (BadgeFormat.a6, l10n.badgePrintFormatA6),
                  (BadgeFormat.cr80, l10n.badgePrintFormatCr80),
                ])
                  ChoiceChip(
                    key: Key('badge-design-format-${format.name}'),
                    label: Text(label),
                    selected: _format == format,
                    onSelected: (_) => setState(() => _format = format),
                  ),
              ],
            ),
          ),
          const SizedBox(height: TicketSurSpacing.sm),
          Center(
            child: SizedBox(
              height: 320,
              child: ExcludeSemantics(
                child: FittedBox(
                  key: const Key('badge-design-preview'),
                  child: BadgeArtwork(
                    design: previewDesign,
                    format: _format,
                    fields: _draft.fields,
                    data: BadgeArtData(
                      name: l10n.badgeDesignSampleName,
                      job: l10n.badgeDesignSampleJob,
                      company: l10n.badgeDesignSampleCompany,
                      category:
                          category?.name ?? l10n.badgeDesignSampleCategory,
                      color: badgeColor(category?.color ?? '#006B5B'),
                      validity: badgeValidityLabel(
                        l10n,
                        _setup.eventFrom,
                        _setup.eventUntil,
                      ),
                      number: 12,
                      eventTitle: event?.title ?? '',
                      eventLine: event == null
                          ? null
                          : badgeEventLine(l10n, _setup, event),
                      logo: switch (logoUrl) {
                        final url? => NetworkImage(url),
                        null => null,
                      },
                      photoPlaceholder: true,
                    ),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            designNumber == null
                ? l10n.badgeDesignCustomCurrent
                : l10n.badgeDesignPreviewHint,
            key: const Key('badge-design-preview-hint'),
            textAlign: TextAlign.center,
            style: theme.textTheme.bodySmall,
          ),
          const SizedBox(height: TicketSurSpacing.md),
          SectionHeader(
            title: l10n.badgeDesignChoose,
            icon: Icons.style_rounded,
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 10,
            runSpacing: 12,
            children: [
              for (var n = 1; n <= 13; n++)
                _DesignTile(
                  key: Key('badge-design-$n'),
                  number: n,
                  name: badgeDesignName(l10n, n),
                  color: badgeColor(category?.color ?? '#006B5B'),
                  selected: designNumber == n,
                  onTap: editable
                      ? () => _update(design: {'kind': 'builtin', 'design': n})
                      : null,
                ),
            ],
          ),
          const SizedBox(height: 8),
          TintedBanner(
            key: const Key('badge-design-custom'),
            tint: tints.blue,
            icon: Icons.add_photo_alternate_rounded,
            title: l10n.badgeDesignCustomSoon,
          ),
          const SizedBox(height: TicketSurSpacing.md),
          SectionHeader(title: l10n.badgeFieldsTitle, icon: Icons.tune_rounded),
          SwitchListTile(
            key: const Key('badge-field-name'),
            contentPadding: EdgeInsets.zero,
            value: true,
            title: Text(l10n.badgeFieldName),
            subtitle: Text(l10n.badgeFieldAlways),
            onChanged: null,
          ),
          for (final key in badgeDefaultFields.keys)
            SwitchListTile(
              key: Key('badge-field-$key'),
              contentPadding: EdgeInsets.zero,
              value: _draft.fields[key] ?? false,
              title: Text(badgeFieldLabel(l10n, key)),
              subtitle: switch (key) {
                'photo' => Text(l10n.badgeFieldPhotoHint),
                'seal' => Text(l10n.badgeFieldSealHint),
                _ => null,
              },
              onChanged: editable
                  ? (value) => _update(fields: {..._draft.fields, key: value})
                  : null,
            ),
          SwitchListTile(
            key: const Key('badge-field-qr'),
            contentPadding: EdgeInsets.zero,
            value: true,
            title: Text(l10n.badgeFieldQr),
            subtitle: Text(l10n.badgeFieldAlways),
            onChanged: null,
          ),
          if (!(_draft.fields['category_name'] ?? true))
            TintedBanner(
              key: const Key('badge-field-warning'),
              tint: tints.amber,
              icon: Icons.warning_rounded,
              title: l10n.badgeFieldCategoryWarning,
            ),
          const SizedBox(height: TicketSurSpacing.md),
          TikeoPrimaryButton(
            key: const Key('badge-design-save'),
            label: l10n.badgeDesignSave,
            icon: Icons.check_rounded,
            busy: _busy,
            onPressed: _busy ? null : () => unawaited(_save()),
          ),
        ],
      ),
    );
  }
}

class _DesignTile extends StatelessWidget {
  const new({
    required this.number,
    required this.name,
    required this.color,
    required this.selected,
    required this.onTap,
    super.key,
  });

  final int number;
  final String name;
  final Color color;
  final bool selected;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Semantics(
      button: true,
      selected: selected,
      label: name,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          width: 96,
          padding: const EdgeInsets.all(6),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: selected ? scheme.primary : scheme.outlineVariant,
              width: selected ? 2.5 : 1,
            ),
          ),
          child: Column(
            children: [
              ExcludeSemantics(
                child: BadgeSchematic(
                  design: number,
                  color: color,
                  fields: badgeDefaultFields,
                  width: 60,
                ),
              ),
              const SizedBox(height: 4),
              ExcludeSemantics(
                child: Text(
                  '${number.toString().padLeft(2, '0')} · $name',
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.labelSmall,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
