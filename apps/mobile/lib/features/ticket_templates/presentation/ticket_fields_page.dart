import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ticketsur/design_system/components/cards.dart';
import 'package:ticketsur/design_system/components/controls.dart';
import 'package:ticketsur/design_system/ticketsur_spacing.dart';
import 'package:ticketsur/design_system/tikeo_tints.dart';
import 'package:ticketsur/design_system/widgets/empty_state.dart';
import 'package:ticketsur/design_system/widgets/toaster.dart';
import 'package:ticketsur/features/events/application/event_providers.dart';
import 'package:ticketsur/features/events/application/event_setup_providers.dart';
import 'package:ticketsur/features/events/domain/event_setup.dart';
import 'package:ticketsur/features/organizations/application/organization_providers.dart';
import 'package:ticketsur/features/ticket_templates/application/template_providers.dart';
import 'package:ticketsur/features/ticket_templates/domain/ticket_template.dart';
import 'package:ticketsur/features/ticket_templates/domain/ticket_theme.dart';
import 'package:ticketsur/features/ticket_templates/presentation/template_pages.dart';
import 'package:ticketsur/features/ticket_templates/presentation/ticket_artwork.dart';
import 'package:ticketsur/l10n/l10n.dart';

/// Nom d'une information affichée (tickets ou invitations).
String ticketFieldLabel(
  AppLocalizations l10n,
  TicketField field, {
  required bool invitation,
}) => switch (field) {
  TicketField.photo =>
    invitation ? l10n.invitationFieldPhoto : l10n.ticketFieldPhoto,
  TicketField.title => l10n.ticketFieldsAlways,
  TicketField.tagline => l10n.ticketFieldTagline,
  TicketField.datetime => l10n.ticketFieldDatetime,
  TicketField.venue => l10n.ticketFieldVenue,
  TicketField.categoryName => l10n.ticketFieldCategoryName,
  TicketField.price => l10n.ticketFieldPrice,
  TicketField.holder =>
    invitation ? l10n.invitationFieldHolder : l10n.ticketFieldHolder,
  TicketField.orgLogo => l10n.ticketFieldOrgLogo,
  TicketField.orgName => l10n.ticketFieldOrgName,
  TicketField.scanHere => l10n.ticketFieldScanHere,
  TicketField.number => l10n.ticketFieldNumber,
  TicketField.reference => l10n.ticketFieldReference,
  TicketField.personalNotice => l10n.ticketFieldPersonalNotice,
  TicketField.freeText => l10n.ticketFieldFreeText,
  TicketField.formula => l10n.ticketFieldFormula,
  TicketField.entries => l10n.ticketFieldEntries,
  TicketField.invitationMention => l10n.ticketFieldInvitationMention,
  TicketField.tikeoLogo || TicketField.qr => l10n.ticketFieldsAlways,
};

/// Ouvre « Informations affichées » : de l'événement ([categoryId] null ;
/// tickets ou invitations selon [invitation]) ou d'une catégorie.
Future<void> openTicketFields(
  BuildContext context, {
  required String eventId,
  String? categoryId,
  bool invitation = false,
}) => Navigator.of(context, rootNavigator: true).push(
  MaterialPageRoute<void>(
    builder: (_) => TicketFieldsPage(
      eventId: eventId,
      categoryId: categoryId,
      invitation: invitation,
    ),
  ),
);

/// I4 et I5 · Informations affichées (ADR 0072) : ce qui apparaît sur les
/// tickets ou les invitations de l'événement, ou sur ceux d'une catégorie
/// (« Comme l'événement » ou personnalisé), avec l'aperçu en direct.
class TicketFieldsPage extends ConsumerStatefulWidget {
  const new({
    required this.eventId,
    this.categoryId,
    this.invitation = false,
    super.key,
  });

  final String eventId;

  /// Catégorie réglée ; `null` : réglage de l'événement.
  final String? categoryId;

  /// Réglage de l'événement pour les invitations (sinon pour les tickets).
  final bool invitation;

  @override
  ConsumerState<TicketFieldsPage> createState() => _TicketFieldsPageState();
}

class _TicketFieldsPageState extends ConsumerState<TicketFieldsPage> {
  late final TextEditingController _freeText = TextEditingController();
  late final TextEditingController _formula = TextEditingController();
  TicketFields _draft = const TicketFields();
  bool _inherit = false;
  bool _initialized = false;
  bool _busy = false;

  @override
  void dispose() {
    _freeText.dispose();
    _formula.dispose();
    super.dispose();
  }

  void _init(TicketDisplaySettings settings, {required bool invitation}) {
    if (_initialized) return;
    _initialized = true;
    final own = switch (widget.categoryId) {
      final id? => settings.categories[id]?.fields,
      null => null,
    };
    _inherit = widget.categoryId != null && own == null;
    _draft = own ?? settings.eventFields(invitation: invitation);
    _freeText.text = _draft.freeText ?? '';
    _formula.text = _draft.formula ?? '';
  }

  /// Réglage montré : celui de l'événement tant que la catégorie le suit.
  TicketFields _current(TicketDisplaySettings settings, bool invitation) =>
      _inherit
      ? settings.eventFields(invitation: invitation)
      : _draft.withTexts(freeText: _freeText.text, formula: _formula.text);

  Future<void> _save(bool invitation) async {
    final l10n = context.l10n;
    final toaster = Toaster.of(context);
    setState(() => _busy = true);
    try {
      await ref
          .read(ticketTemplateRepositoryProvider)
          .saveFields(
            widget.eventId,
            categoryId: widget.categoryId,
            invitation: invitation,
            fields: _inherit
                ? null
                : _draft.withTexts(
                    freeText: _freeText.text,
                    formula: _formula.text,
                  ),
          );
      ref.invalidate(eventTicketDisplayProvider(widget.eventId));
      toaster.success(
        l10n.ticketFieldsSaved,
        key: const Key('ticket-fields-saved'),
      );
      if (mounted) Navigator.of(context).pop();
    } on TemplateFailure catch (failure) {
      toaster.error(
        templateFailureText(l10n, failure),
        key: const Key('ticket-fields-error'),
      );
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
    final categories = ref.watch(categoriesProvider(widget.eventId));
    final templates = ref.watch(eventTemplatesProvider(widget.eventId));
    final display = ref.watch(eventTicketDisplayProvider(widget.eventId));
    final organization = ref.watch(activeOrganizationProvider);
    final failed = display.hasError && !display.hasValue;
    final settings = display.value;
    final list = categories.value;
    if (failed) {
      return Scaffold(
        appBar: AppBar(title: Text(l10n.ticketFieldsTitle)),
        body: EmptyState(
          icon: Icons.cloud_off_rounded,
          title: l10n.ticketFieldsLoadError,
          actionLabel: l10n.orgRetry,
          actionKey: const Key('ticket-fields-retry'),
          onAction: () =>
              ref.invalidate(eventTicketDisplayProvider(widget.eventId)),
        ),
      );
    }
    if (event == null || settings == null || list == null) {
      return Scaffold(
        appBar: AppBar(title: Text(l10n.ticketFieldsTitle)),
        body: const Center(child: CircularProgressIndicator()),
      );
    }
    final category = list.where((c) => c.id == widget.categoryId).firstOrNull;
    final invitation = category?.isInvitation ?? widget.invitation;
    _init(settings, invitation: invitation);
    final art = TicketArt(
      event: event,
      organizationName: organization?.name ?? '',
      organizationLogoUrl: organization?.logoUrl,
      templates: templates.value ?? const {},
      display: settings,
    );
    // Catégorie montrée : la catégorie réglée, sinon la première du type.
    final sample =
        category ?? list.where((c) => c.isInvitation == invitation).firstOrNull;
    final template = sample == null
        ? BuiltinTemplate(defaultThemeFor(event.kind))
        : art.templateFor(sample.id);
    final custom = category != null && template is CustomTemplate;
    final current = _current(settings, invitation);
    final categoryDisplay = sample == null
        ? null
        : settings.categories[sample.id];
    final preview = TicketDisplay(
      fields: current,
      invitation: invitation,
      price: categoryDisplay?.price ?? sample?.indicativePrice ?? 5000,
      entryPolicy:
          categoryDisplay?.entryPolicy ??
          sample?.entryPolicy ??
          EntryPolicy.single,
      maxEntries: categoryDisplay?.maxEntries ?? sample?.maxEntries,
    );
    final fields = invitation
        ? TicketField.forInvitations
        : TicketField.forTickets;
    final editable = !_inherit && !_busy;
    bool shown(TicketField field) =>
        current.valueOf(field, invitation: invitation);
    Widget switchOf(TicketField field) {
      final inImage = custom && !field.onCustomDesign;
      return SwitchListTile(
        key: Key('ticket-field-${field.wireName}'),
        contentPadding: EdgeInsets.zero,
        title: Text(ticketFieldLabel(l10n, field, invitation: invitation)),
        subtitle: switch ((inImage, field)) {
          (true, _) => Text(l10n.ticketFieldsInImage),
          (_, TicketField.price) => Text(l10n.ticketFieldsPriceHint),
          _ => null,
        },
        value: shown(field),
        onChanged: editable && !inImage
            ? (value) =>
                  setState(() => _draft = _draft.withValue(field, shown: value))
            : null,
      );
    }

    return Scaffold(
      appBar: AppBar(title: Text(l10n.ticketFieldsTitle)),
      body: Column(
        key: const Key('ticket-fields'),
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Aperçu fixe : il reste visible pendant qu'on coche.
          Padding(
            padding: const EdgeInsets.fromLTRB(
              TicketSurSpacing.md,
              TicketSurSpacing.sm,
              TicketSurSpacing.md,
              TicketSurSpacing.sm,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  switch (category) {
                    final c? => l10n.ticketFieldsScopeCategory(c.name),
                    null when invitation => l10n.ticketFieldsScopeInvitations,
                    null => l10n.ticketFieldsScopeTickets,
                  },
                  key: const Key('ticket-fields-scope'),
                  style: theme.textTheme.titleMedium,
                ),
                const SizedBox(height: TicketSurSpacing.xs),
                // Une carte d'invitation reste à une hauteur raisonnable.
                Center(
                  child: ConstrainedBox(
                    constraints: BoxConstraints(
                      maxHeight: template.format.card ? 240 : double.infinity,
                    ),
                    child: TicketArtwork(
                      key: const Key('ticket-fields-preview'),
                      art: art,
                      template: template,
                      categoryName:
                          sample?.name ?? l10n.ticketFieldCategoryName,
                      invitation: invitation,
                      number: 123,
                      reference: 'TS-7K2M-9QXA',
                      token: 'TS1.${'A' * 43}',
                      holderName: 'Awa Ouédraogo',
                      display: preview,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const Divider(height: 1),
          Expanded(
            child: ListView(
              key: const Key('ticket-fields-list'),
              padding: const EdgeInsets.all(TicketSurSpacing.md),
              children: [
                if (category != null)
                  SwitchListTile(
                    key: const Key('ticket-fields-inherit'),
                    contentPadding: EdgeInsets.zero,
                    title: Text(l10n.ticketFieldsInherit),
                    subtitle: Text(l10n.ticketFieldsInheritHint),
                    value: _inherit,
                    onChanged: _busy
                        ? null
                        : (value) => setState(() {
                            if (!value) {
                              // Point de départ : le réglage de l'événement.
                              _draft = settings.eventFields(
                                invitation: invitation,
                              );
                              _freeText.text = _draft.freeText ?? '';
                              _formula.text = _draft.formula ?? '';
                            }
                            _inherit = value;
                          }),
                  ),
                Text(
                  l10n.ticketFieldsAlways,
                  key: const Key('ticket-fields-always'),
                  style: theme.textTheme.bodySmall,
                ),
                if (custom) ...[
                  const SizedBox(height: TicketSurSpacing.xs),
                  TintedBanner(
                    key: const Key('ticket-fields-custom'),
                    tint: tints.blue,
                    icon: Icons.image_rounded,
                    title: l10n.ticketFieldsCustomHint,
                  ),
                ],
                const SizedBox(height: TicketSurSpacing.xs),
                for (final field in fields) ...[
                  switchOf(field),
                  if (field == TicketField.freeText && shown(field))
                    TextField(
                      key: const Key('ticket-field-free-text-value'),
                      controller: _freeText,
                      enabled: editable && !custom,
                      maxLength: ticketFreeTextMax,
                      decoration: InputDecoration(
                        labelText: l10n.ticketFieldsFreeTextLabel,
                        hintText: l10n.ticketFieldsFreeTextHint,
                      ),
                      onChanged: (_) => setState(() {}),
                    ),
                  if (field == TicketField.formula && shown(field))
                    TextField(
                      key: const Key('ticket-field-formula-value'),
                      controller: _formula,
                      enabled: editable && !custom,
                      maxLength: ticketFormulaMax,
                      decoration: InputDecoration(
                        labelText: l10n.ticketFieldsFormulaLabel,
                        hintText: l10n.ticketFormulaDefault('{structure}'),
                        helperText: l10n.ticketFieldsFormulaHint('{structure}'),
                        helperMaxLines: 2,
                      ),
                      onChanged: (_) => setState(() {}),
                    ),
                  if (field == TicketField.categoryName && !shown(field))
                    TintedBanner(
                      key: const Key('ticket-fields-warn-category'),
                      tint: tints.amber,
                      icon: Icons.warning_amber_rounded,
                      title: l10n.ticketFieldsWarnCategory,
                    ),
                  if (field == TicketField.reference && !shown(field))
                    TintedBanner(
                      key: const Key('ticket-fields-warn-reference'),
                      tint: tints.amber,
                      icon: Icons.warning_amber_rounded,
                      title: l10n.ticketFieldsWarnReference,
                    ),
                ],
                const SizedBox(height: TicketSurSpacing.lg),
                TikeoPrimaryButton(
                  key: const Key('ticket-fields-save'),
                  label: l10n.ticketFieldsSave,
                  icon: Icons.check_rounded,
                  busy: _busy,
                  onPressed: _busy ? null : () => unawaited(_save(invitation)),
                ),
                const SizedBox(height: TicketSurSpacing.xl),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
