import 'dart:async';
import 'dart:math' as math;
import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ticketsur/app/navigation.dart';
import 'package:ticketsur/app/routes.dart';
import 'package:ticketsur/design_system/components/cards.dart';
import 'package:ticketsur/design_system/ticketsur_palette.dart';
import 'package:ticketsur/design_system/ticketsur_spacing.dart';
import 'package:ticketsur/design_system/tikeo_tints.dart';
import 'package:ticketsur/design_system/widgets/empty_state.dart';
import 'package:ticketsur/design_system/widgets/toaster.dart';
import 'package:ticketsur/features/events/application/event_providers.dart';
import 'package:ticketsur/features/events/application/event_setup_providers.dart';
import 'package:ticketsur/features/events/domain/event.dart';
import 'package:ticketsur/features/events/domain/event_setup.dart';
import 'package:ticketsur/features/organizations/application/organization_providers.dart';
import 'package:ticketsur/features/ticket_templates/application/template_providers.dart';
import 'package:ticketsur/features/ticket_templates/domain/ticket_template.dart';
import 'package:ticketsur/features/ticket_templates/domain/ticket_theme.dart';
import 'package:ticketsur/features/ticket_templates/presentation/ticket_artwork.dart';
import 'package:ticketsur/features/ticket_templates/presentation/ticket_fields_page.dart';
import 'package:ticketsur/l10n/l10n.dart';

/// Données d'exemple des aperçus (jamais un vrai ticket).
const _sampleNumber = 123;
const _sampleReference = 'TS-7K2M-9QXA';
final _sampleToken = 'TS1.${'A' * 43}';

/// Nom d'un thème intégré.
String themeName(AppLocalizations l10n, int id) => switch (id) {
  1 => l10n.ticketTheme1,
  2 => l10n.ticketTheme2,
  3 => l10n.ticketTheme3,
  4 => l10n.ticketTheme4,
  5 => l10n.ticketTheme5,
  6 => l10n.ticketTheme6,
  7 => l10n.ticketTheme7,
  8 => l10n.ticketTheme8,
  9 => l10n.ticketTheme9,
  10 => l10n.ticketTheme10,
  11 => l10n.ticketTheme11,
  _ => l10n.ticketTheme12,
};

/// Nom d'un modèle d'invitation (ADR 0073).
String invitationDesignName(AppLocalizations l10n, int id) => switch (id) {
  1 => l10n.invitationDesign1,
  2 => l10n.invitationDesign2,
  3 => l10n.invitationDesign3,
  4 => l10n.invitationDesign4,
  5 => l10n.invitationDesign5,
  6 => l10n.invitationDesign6,
  7 => l10n.invitationDesign7,
  _ => l10n.invitationDesign8,
};

/// Nom d'un format (bande, carte paysage, carte portrait).
String ticketFormatName(AppLocalizations l10n, TicketFormat format) =>
    switch (format) {
      TicketFormat.band => l10n.ticketFormatBand,
      TicketFormat.cardLandscape => l10n.ticketFormatCardLandscape,
      TicketFormat.cardPortrait => l10n.ticketFormatCardPortrait,
    };

/// Taille à l'impression d'un design importé : « A5 portrait », « Bande »…
String printName(AppLocalizations l10n, TicketFormat format, CardSize size) =>
    format.card
    ? l10n.printNameCard(
        size.wireName.toUpperCase(),
        format == TicketFormat.cardPortrait
            ? l10n.cardOrientationPortrait
            : l10n.cardOrientationLandscape,
      )
    : l10n.ticketFormatBand;

/// Nombre décimal court (« 14,8 » en français).
String _decimal(AppLocalizations l10n, double value) => value
    .toStringAsFixed(1)
    .replaceAll('.', l10n.localeName == 'fr' ? ',' : '.');

/// Message d'un échec d'enregistrement ou d'import.
String templateFailureText(AppLocalizations l10n, TemplateFailure failure) =>
    switch (failure) {
      TemplateFailure.qrTooSmall => l10n.templateErrorQrTooSmall,
      TemplateFailure.imageInvalid => l10n.templateErrorImage,
      TemplateFailure.imageTooLarge => l10n.templateErrorTooLarge,
      TemplateFailure.imageFormat => l10n.templateErrorFormat,
      TemplateFailure.locked => l10n.templateErrorLocked,
      TemplateFailure.notFound => l10n.templateErrorNotFound,
      TemplateFailure.invalid => l10n.templateErrorInvalid,
      TemplateFailure.textTooLong => l10n.ticketFieldsTextTooLong,
      TemplateFailure.network => l10n.templateErrorNetwork,
    };

/// Aperçu dessiné avec des données d'exemple et l'événement réel ; un
/// invité d'exemple sur les modèles d'invitation.
Widget _preview(
  BuildContext context,
  TicketArt art,
  TicketTemplate template,
  TicketCategory category, {
  Key? key,
  double maxHeight = 360,
}) {
  final artwork = TicketArtArtwork(
    key: key,
    art: art,
    template: template,
    categoryName: category.name,
    invitation: category.isInvitation,
    holderName: template is InvitationTemplate
        ? context.l10n.invitationSampleGuest
        : null,
    display: art.displayFor(category.id, invitation: category.isInvitation),
  );
  // Une carte portrait ne prend pas tout l'écran.
  if (template.format != TicketFormat.cardPortrait) return artwork;
  return Center(
    child: ConstrainedBox(
      constraints: BoxConstraints(maxHeight: maxHeight),
      child: artwork,
    ),
  );
}

/// [TicketArtwork] avec les données d'exemple.
class TicketArtArtwork extends StatelessWidget {
  const new({
    required this.art,
    required this.template,
    required this.categoryName,
    this.invitation = false,
    this.holderName,
    this.display,
    super.key,
  });

  final TicketArt art;
  final TicketTemplate template;
  final String categoryName;
  final bool invitation;

  /// Informations affichées de la catégorie.
  final TicketDisplay? display;

  /// Titulaire d'exemple (placement du nom sur un design importé).
  final String? holderName;

  @override
  Widget build(BuildContext context) => TicketArtwork(
    art: art,
    template: template,
    categoryName: categoryName,
    invitation: invitation,
    number: _sampleNumber,
    reference: _sampleReference,
    token: _sampleToken,
    holderName: holderName,
    display: display,
  );
}

/// Ce dont les pages de modèles ont besoin : événement, catégories, modèles.
({
  TicketEvent? event,
  AsyncValue<List<TicketCategory>> categories,
  AsyncValue<Map<String, TicketTemplate>> templates,
  TicketArt? art,
})
_watchTemplates(WidgetRef ref, String eventId) {
  final event = ref.watch(eventByIdProvider(eventId));
  final categories = ref.watch(categoriesProvider(eventId));
  final templates = ref.watch(eventTemplatesProvider(eventId));
  // Informations affichées : valeurs par défaut tant qu'elles se chargent.
  final display = ref.watch(eventTicketDisplayProvider(eventId)).value;
  final organization = ref.watch(activeOrganizationProvider);
  return (
    event: event,
    categories: categories,
    templates: templates,
    art: event == null
        ? null
        : TicketArt(
            event: event,
            organizationName: organization?.name ?? '',
            organizationLogoUrl: organization?.logoUrl,
            templates: templates.value ?? const {},
            display: display ?? const TicketDisplaySettings(),
          ),
  );
}

/// Modèles des tickets d'un événement : un par catégorie.
class TicketTemplatesPage extends ConsumerWidget {
  const new({required this.eventId, this.embedded = false, super.key});

  final String eventId;

  /// Dans l'onglet « Tickets et invitations » de « Modèles et designs »
  /// (ADR 0069) : sans barre de titre.
  final bool embedded;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final data = _watchTemplates(ref, eventId);
    final art = data.art;
    final categories = data.categories.value;
    final loading =
        art == null ||
        categories == null ||
        (data.templates.isLoading && !data.templates.hasValue);
    final failed = data.templates.hasError || data.categories.hasError;
    final body = switch ((loading, failed)) {
      (_, true) => EmptyState(
        icon: Icons.cloud_off_rounded,
        title: l10n.templatesLoadError,
        actionLabel: l10n.orgRetry,
        actionKey: const Key('templates-retry'),
        onAction: () {
          ref
            ..invalidate(eventTemplatesProvider(eventId))
            ..invalidate(categoriesProvider(eventId));
        },
      ),
      (true, _) => const Center(child: CircularProgressIndicator()),
      _ => ListView(
        key: const Key('templates-list'),
        padding: const EdgeInsets.all(TicketSurSpacing.md),
        children: [
          TintedBanner(
            key: const Key('templates-intro'),
            tint: context.tints.blue,
            icon: Icons.info_rounded,
            title: l10n.templatesIntro,
          ),
          const SizedBox(height: TicketSurSpacing.md),
          TikeoCard(
            key: const Key('templates-fields'),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  l10n.templatesFieldsTitle,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 4),
                Text(
                  l10n.templatesFieldsHint,
                  style: Theme.of(context).textTheme.bodySmall,
                ),
                for (final (invitation, label, icon) in [
                  (
                    false,
                    l10n.templatesFieldsTickets,
                    Icons.confirmation_number_rounded,
                  ),
                  (
                    true,
                    l10n.templatesFieldsInvitations,
                    Icons.card_giftcard_rounded,
                  ),
                ])
                  ListTile(
                    key: Key(
                      invitation
                          ? 'templates-fields-invitations'
                          : 'templates-fields-tickets',
                    ),
                    contentPadding: EdgeInsets.zero,
                    leading: Icon(icon),
                    title: Text(label),
                    trailing: const Icon(Icons.chevron_right_rounded),
                    onTap: () => unawaited(
                      openTicketFields(
                        context,
                        eventId: eventId,
                        invitation: invitation,
                      ),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: TicketSurSpacing.md),
          for (final category in categories!)
            Card(
              key: Key('templates-category-${category.id}'),
              clipBehavior: Clip.antiAlias,
              child: InkWell(
                onTap: () => unawaited(
                  context.push(AppRoutes.ticketTemplate(eventId, category.id)),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(TicketSurSpacing.sm),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _preview(
                        context,
                        art!,
                        art.templateFor(category.id),
                        category,
                      ),
                      const SizedBox(height: TicketSurSpacing.xs),
                      Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  category.name,
                                  style: Theme.of(context).textTheme.titleSmall,
                                ),
                                Text(
                                  _templateLabel(
                                    l10n,
                                    art.templates[category.id],
                                    art.templateFor(category.id),
                                  ),
                                  key: Key('templates-label-${category.id}'),
                                  style: Theme.of(context).textTheme.bodySmall,
                                ),
                                if (art.display.categories[category.id]?.fields
                                    case _?)
                                  Text(
                                    l10n.templatesFieldsOwn,
                                    key: Key(
                                      'templates-fields-own-${category.id}',
                                    ),
                                    style: Theme.of(context)
                                        .textTheme
                                        .bodySmall,
                                  ),
                              ],
                            ),
                          ),
                          const Icon(Icons.chevron_right_rounded),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
    };
    if (embedded) return body;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.templatesTitle)),
      body: body,
    );
  }

  static String _templateLabel(
    AppLocalizations l10n,
    TicketTemplate? saved,
    TicketTemplate shown,
  ) => switch ((saved, shown)) {
    (null, BuiltinTemplate(:final themeId)) => l10n.templatesProposed(
      themeName(l10n, themeId),
    ),
    (BuiltinTemplate(:final themeId), _) => l10n.templatesChosen(
      themeName(l10n, themeId),
    ),
    (InvitationTemplate(:final design, :final format), _) =>
      l10n.templatesInvitationChosen(
        invitationDesignName(l10n, design),
        ticketFormatName(l10n, format),
      ),
    (CustomTemplate(invitation: true, :final format, :final cardSize), _) =>
      l10n.templatesInvitationCustom(printName(l10n, format, cardSize)),
    _ => l10n.templatesCustom,
  };
}

/// Choix du modèle d'une catégorie : thèmes intégrés ou design importé.
class TemplateEditorPage extends ConsumerStatefulWidget {
  const new({required this.eventId, required this.categoryId, super.key});

  final String eventId;
  final String categoryId;

  @override
  ConsumerState<TemplateEditorPage> createState() => _TemplateEditorPageState();
}

class _TemplateEditorPageState extends ConsumerState<TemplateEditorPage> {
  TicketTemplate? _selected;
  bool _singleFont = false;

  /// Catégorie d'invitations : modèles d'invitation (sinon thèmes de
  /// tickets et design importé, comme aujourd'hui).
  bool _invitationDesigns = false;

  /// Format des modèles d'invitation proposés.
  TicketFormat _format = TicketFormat.cardLandscape;

  /// Luminance de l'image importée (couleurs « Auto » d'une invitation).
  ImageLuma? _luma;
  String _mimeType = 'image/jpeg';
  bool _busy = false;
  bool _initialized = false;

  void _init(TicketArt art, TicketCategory category) {
    if (_initialized) return;
    _initialized = true;
    final current = art.templateFor(widget.categoryId);
    _selected = current;
    if (current is BuiltinTemplate) _singleFont = current.singleFontTitle;
    final saved = art.templates[widget.categoryId];
    _invitationDesigns =
        category.isInvitation &&
        (saved == null ||
            saved is InvitationTemplate ||
            (saved is CustomTemplate && saved.invitation));
    if (current is InvitationTemplate) _format = current.format;
  }

  void _chooseFormat(TicketFormat format) => setState(() {
    _format = format;
    if (_selected case final InvitationTemplate invitation) {
      _selected = invitation.copyWith(format: format);
    }
  });

  /// Modèle réservé aux catégories d'invitations.
  static bool _invitationOnly(TicketTemplate template) =>
      template is InvitationTemplate ||
      (template is CustomTemplate && template.invitation);

  TicketTemplate _effective() => switch (_selected) {
    final BuiltinTemplate builtin => builtin.copyWith(
      singleFontTitle: _singleFont,
    ),
    final other? => other,
    null => const BuiltinTemplate(1),
  };

  Future<void> _import(TicketArt art, TicketCategory category) async {
    // Une catégorie d'invitations importe toujours un design d'invitation
    // (proportions libres, taille à l'impression, ADR 0075).
    if (category.isInvitation) {
      await _importInvitation(art, category);
      return;
    }
    final toaster = Toaster.of(context);
    final l10n = context.l10n;
    final picked = await ref.read(templateImagePickerProvider)();
    if (picked == null || !mounted) return;
    if (picked.bytes.length > 2 * 1024 * 1024) {
      toaster.error(templateFailureText(l10n, TemplateFailure.imageTooLarge));
      return;
    }
    AnalyzedImage analyzed;
    try {
      analyzed = await ref.read(templateImageAnalyzerProvider)(picked.bytes);
    } on Object {
      toaster.error(templateFailureText(l10n, TemplateFailure.imageFormat));
      return;
    }
    // Proportions libres de 1:4 à 4:1 (ADR 0076).
    if (!importableImage(analyzed.width, analyzed.height)) {
      toaster.error(
        templateFailureText(l10n, TemplateFailure.imageFormat),
        key: const Key('template-import-error'),
      );
      return;
    }
    final placement = defaultPlacement(
      width: analyzed.width,
      height: analyzed.height,
      square: analyzed.lightSquare,
      sampleWidth: analyzed.sampleWidth,
      sampleHeight: analyzed.sampleHeight,
    );
    final found =
        analyzed.lightSquare != null &&
        analyzed.lightSquare!.side / analyzed.sampleHeight >=
            QrPlacement.minSizeFor(
              TicketFormat.band,
              analyzed.width / analyzed.height,
            );
    final custom = CustomTemplate(
      width: analyzed.width,
      height: analyzed.height,
      placement: placement,
      localBytes: picked.bytes,
    );
    setState(() {
      _selected = custom;
      _mimeType = picked.mimeType;
    });
    toaster.info(
      found ? l10n.placementFoundSquare : l10n.placementFallback,
      key: const Key('template-placement-info'),
    );
    await _adjust(art, category, custom, auto: placement);
  }

  Future<void> _adjust(
    TicketArt art,
    TicketCategory category,
    CustomTemplate template, {
    QrPlacement? auto,
  }) async {
    final result = await Navigator.of(context).push<CustomTemplate>(
      MaterialPageRoute(
        builder: (_) => TemplatePlacementPage(
          art: art,
          template: template,
          categoryName: category.name,
          auto: auto ?? template.placement,
          luma: template.localBytes == null ? null : _luma,
        ),
      ),
    );
    if (result == null || !mounted) return;
    setState(() => _selected = result);
  }

  /// Import d'un design d'invitation (ADR 0074) : format détecté d'après
  /// les proportions, QR, numéro et nom de l'invité placés.
  Future<void> _importInvitation(TicketArt art, TicketCategory category) async {
    final toaster = Toaster.of(context);
    final l10n = context.l10n;
    final picked = await ref.read(templateImagePickerProvider)();
    if (picked == null || !mounted) return;
    if (picked.bytes.length > 2 * 1024 * 1024) {
      toaster.error(templateFailureText(l10n, TemplateFailure.imageTooLarge));
      return;
    }
    AnalyzedImage analyzed;
    try {
      analyzed = await ref.read(templateImageAnalyzerProvider)(picked.bytes);
    } on Object {
      toaster.error(
        l10n.invitationImportFormatError,
        key: const Key('invitation-import-error'),
      );
      return;
    }
    final format = detectImportFormat(analyzed.width, analyzed.height);
    if (format == null) {
      toaster.error(
        l10n.invitationImportFormatError,
        key: const Key('invitation-import-error'),
      );
      return;
    }
    final placement = defaultInvitationPlacement(
      width: analyzed.width,
      height: analyzed.height,
      format: format,
      square: analyzed.lightSquare,
      sampleWidth: analyzed.sampleWidth,
      sampleHeight: analyzed.sampleHeight,
    );
    final custom = withAutoInks(
      CustomTemplate(
        width: analyzed.width,
        height: analyzed.height,
        placement: placement,
        localBytes: picked.bytes,
        format: format,
        style: const CustomInvitationStyle(),
      ),
      analyzed.luma,
    );
    setState(() {
      _selected = custom;
      _mimeType = picked.mimeType;
      _luma = analyzed.luma;
      _invitationDesigns = true;
    });
    toaster.info(
      l10n.invitationImportDetected(printName(l10n, format, CardSize.a6)),
      key: const Key('invitation-import-detected'),
    );
    await _adjust(art, category, custom, auto: placement);
  }

  /// Enregistre le modèle pour cette catégorie et, s'il y en a, pour
  /// [others] (copie vers d'autres catégories).
  Future<void> _save(TicketEvent event, {Set<String> others = const {}}) async {
    final toaster = Toaster.of(context);
    final l10n = context.l10n;
    final repository = ref.read(ticketTemplateRepositoryProvider);
    setState(() => _busy = true);
    try {
      var template = _effective();
      if (template case CustomTemplate(:final Uint8List localBytes)) {
        final path = await repository.uploadImage(event, localBytes, _mimeType);
        template = template.uploaded(path, repository.imageUrl(path));
        // Une seule image envoyée, même en cas de nouvel essai.
        _selected = template;
      }
      for (final categoryId in {widget.categoryId, ...others}) {
        await repository.save(categoryId, template);
      }
      ref.invalidate(eventTemplatesProvider(widget.eventId));
      if (others.isEmpty) {
        toaster.success(l10n.templateSaved, key: const Key('template-saved'));
      } else {
        toaster.success(
          l10n.templateCopied(others.length + 1),
          key: const Key('template-copied'),
        );
      }
      if (mounted) context.popOr(AppRoutes.ticketTemplates(widget.eventId));
    } on TemplateFailure catch (failure) {
      toaster.error(
        templateFailureText(l10n, failure),
        key: const Key('template-error'),
      );
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  /// Choix des autres catégories qui recevront ce modèle.
  Future<void> _copy(TicketEvent event, List<TicketCategory> others) async {
    final chosen = await showModalBottomSheet<Set<String>>(
      context: context,
      useRootNavigator: true,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => _CopySheet(
        categories: others,
        note: _invitationOnly(_effective())
            ? context.l10n.templateCopyInvitationsOnly
            : null,
      ),
    );
    if (chosen == null || chosen.isEmpty || !mounted) return;
    await _save(event, others: chosen);
  }

  /// Cadrage de la photo de couverture (thème intégré).
  Future<void> _crop(
    TicketArt art,
    TicketCategory category,
    BuiltinTemplate template,
  ) async {
    final result = await Navigator.of(context).push<BuiltinTemplate>(
      MaterialPageRoute(
        builder: (_) => CoverCropPage(
          art: art,
          template: template,
          categoryName: category.name,
        ),
      ),
    );
    if (result == null || !mounted) return;
    setState(() => _selected = result);
  }

  Future<void> _reset() async {
    final toaster = Toaster.of(context);
    final l10n = context.l10n;
    setState(() => _busy = true);
    try {
      await ref
          .read(ticketTemplateRepositoryProvider)
          .save(widget.categoryId, null);
      ref.invalidate(eventTemplatesProvider(widget.eventId));
      toaster.success(l10n.templateResetDone);
      if (mounted) context.popOr(AppRoutes.ticketTemplates(widget.eventId));
    } on TemplateFailure catch (failure) {
      toaster.error(templateFailureText(l10n, failure));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  /// Format, puis les 8 modèles d'invitation et le lien vers les thèmes
  /// de tickets (maquette I3).
  List<Widget> _invitationSection(TicketArt art, TicketCategory category) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final selected = _selected;
    return [
      Text(l10n.invitationFormatSection, style: theme.textTheme.titleMedium),
      const SizedBox(height: TicketSurSpacing.xs),
      Wrap(
        spacing: TicketSurSpacing.xs,
        runSpacing: TicketSurSpacing.xs,
        children: [
          for (final format in const [
            TicketFormat.cardLandscape,
            TicketFormat.cardPortrait,
            TicketFormat.band,
          ])
            ChoiceChip(
              key: Key('invitation-format-${format.wireName}'),
              label: Text(ticketFormatName(l10n, format)),
              selected: _format == format,
              onSelected: _busy ? null : (_) => _chooseFormat(format),
            ),
        ],
      ),
      const SizedBox(height: TicketSurSpacing.xxs),
      Text(
        _format.card ? l10n.ticketFormatCardHint : l10n.ticketFormatBandHint,
        key: const Key('invitation-format-hint'),
        style: theme.textTheme.bodySmall,
      ),
      const SizedBox(height: TicketSurSpacing.md),
      Text(l10n.invitationDesignsSection, style: theme.textTheme.titleMedium),
      const SizedBox(height: TicketSurSpacing.xxs),
      Text(l10n.invitationDesignsHint, style: theme.textTheme.bodySmall),
      const SizedBox(height: TicketSurSpacing.xs),
      // Import d'un design (maquette I6), en tête de la grille.
      Card(
        margin: EdgeInsets.zero,
        shape: selected is CustomTemplate && selected.invitation
            ? RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(TicketSurRadii.md),
                side: BorderSide(color: theme.colorScheme.primary, width: 3),
              )
            : null,
        child: Padding(
          padding: const EdgeInsets.all(TicketSurSpacing.sm),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (selected case final CustomTemplate custom
                  when custom.invitation) ...[
                Text(
                  l10n.invitationCustomChosen(
                    printName(l10n, custom.format, custom.cardSize),
                  ),
                  key: const Key('invitation-custom-chosen'),
                  style: theme.textTheme.titleSmall,
                ),
                const SizedBox(height: TicketSurSpacing.xs),
                OutlinedButton.icon(
                  key: const Key('invitation-custom-adjust'),
                  onPressed: _busy
                      ? null
                      : () => unawaited(_adjust(art, category, custom)),
                  icon: const Icon(Icons.open_with_rounded),
                  label: Text(l10n.invitationCustomAdjust),
                ),
                const SizedBox(height: TicketSurSpacing.xs),
              ] else ...[
                Text(
                  l10n.invitationImportHint,
                  style: theme.textTheme.bodySmall,
                ),
                const SizedBox(height: TicketSurSpacing.xs),
              ],
              OutlinedButton.icon(
                key: const Key('invitation-import'),
                onPressed: _busy
                    ? null
                    : () => unawaited(_importInvitation(art, category)),
                icon: const Icon(Icons.upload_file_rounded),
                label: Text(l10n.invitationImport),
              ),
            ],
          ),
        ),
      ),
      const SizedBox(height: TicketSurSpacing.sm),
      for (var row = 1; row <= InvitationTemplate.count; row += 2)
        Padding(
          padding: const EdgeInsets.only(bottom: TicketSurSpacing.sm),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (final id in [row, row + 1]) ...[
                if (id > row) const SizedBox(width: TicketSurSpacing.sm),
                Expanded(
                  child: _DesignChoice(
                    key: Key('template-invitation-$id'),
                    label: invitationDesignName(l10n, id),
                    selected:
                        selected is InvitationTemplate && selected.design == id,
                    onTap: _busy
                        ? null
                        : () => setState(
                            () => _selected = InvitationTemplate(
                              id,
                              format: _format,
                            ),
                          ),
                    preview: _preview(
                      context,
                      art,
                      InvitationTemplate(id, format: _format),
                      category,
                      maxHeight: 260,
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      Card(
        margin: EdgeInsets.zero,
        child: ListTile(
          key: const Key('invitation-use-ticket-theme'),
          leading: const Icon(Icons.confirmation_number_rounded),
          title: Text(l10n.invitationUseTicketTheme),
          subtitle: Text(l10n.invitationUseTicketThemeHint),
          trailing: const Icon(Icons.chevron_right_rounded),
          onTap: _busy
              ? null
              : () => setState(() => _invitationDesigns = false),
        ),
      ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final data = _watchTemplates(ref, widget.eventId);
    final art = data.art;
    final category = data.categories.value
        ?.where((c) => c.id == widget.categoryId)
        .firstOrNull;
    if (art == null || category == null || !data.templates.hasValue) {
      return Scaffold(
        appBar: AppBar(title: Text(l10n.templatesTitle)),
        body: const Center(child: CircularProgressIndicator()),
      );
    }
    _init(art, category);
    final effective = _effective();
    // Un modèle d'invitation ne sert qu'aux catégories d'invitations.
    final others = [
      for (final c in data.categories.value ?? const <TicketCategory>[])
        if (c.id != widget.categoryId &&
            (!_invitationOnly(effective) || c.isInvitation))
          c,
    ];
    final saved = art.templates[widget.categoryId];
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(
        title: Text(
          category.isInvitation
              ? l10n.invitationTemplatesTitle(category.name)
              : l10n.templateEditorTitle(category.name),
        ),
      ),
      body: ListView(
        key: const Key('template-editor'),
        padding: const EdgeInsets.all(TicketSurSpacing.md),
        children: [
          _preview(
            context,
            art,
            effective,
            category,
            key: const Key('template-preview'),
          ),
          const SizedBox(height: TicketSurSpacing.xs),
          OutlinedButton.icon(
            key: const Key('template-fields'),
            onPressed: _busy
                ? null
                : () => unawaited(
                    openTicketFields(
                      context,
                      eventId: widget.eventId,
                      categoryId: widget.categoryId,
                    ),
                  ),
            icon: const Icon(Icons.checklist_rounded),
            label: Text(l10n.templateFields),
          ),
          const SizedBox(height: TicketSurSpacing.md),
          if (_invitationDesigns)
            ..._invitationSection(art, category)
          else ...[
            if (category.isInvitation)
              Align(
                alignment: Alignment.centerLeft,
                child: TextButton.icon(
                  key: const Key('invitation-back-to-designs'),
                  onPressed: _busy
                      ? null
                      : () => setState(() => _invitationDesigns = true),
                  icon: const Icon(Icons.arrow_back_rounded),
                  label: Text(l10n.invitationBackToDesigns),
                ),
              ),
            Text(
              l10n.templateBuiltinSection,
              style: theme.textTheme.titleMedium,
            ),
            const SizedBox(height: TicketSurSpacing.xs),
            for (var row = 0; row < ticketThemes.length; row += 2)
              Padding(
                padding: const EdgeInsets.only(bottom: TicketSurSpacing.sm),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    for (final (i, ticketTheme)
                        in ticketThemes.skip(row).take(2).indexed) ...[
                      if (i > 0) const SizedBox(width: TicketSurSpacing.sm),
                      Expanded(
                        child: _ThemeChoice(
                          art: art,
                          category: category,
                          themeId: ticketTheme.id,
                          singleFont: _singleFont,
                          selected:
                              _selected is BuiltinTemplate &&
                              (_selected! as BuiltinTemplate).themeId ==
                                  ticketTheme.id,
                          onTap: _busy
                              ? null
                              : () => setState(
                                  () => _selected = BuiltinTemplate(
                                    ticketTheme.id,
                                  ),
                                ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            if (effective is BuiltinTemplate)
              SwitchListTile(
                key: const Key('template-single-font'),
                contentPadding: EdgeInsets.zero,
                title: Text(l10n.templateSingleFont),
                subtitle: Text(l10n.templateSingleFontHint),
                value: _singleFont,
                onChanged: _busy
                    ? null
                    : (value) => setState(() => _singleFont = value),
              ),
            if (effective case final BuiltinTemplate builtin
                when art.event.coverUrl != null)
              OutlinedButton.icon(
                key: const Key('template-crop'),
                onPressed: _busy
                    ? null
                    : () => unawaited(_crop(art, category, builtin)),
                icon: const Icon(Icons.crop_rounded),
                label: Text(l10n.templateCrop),
              ),
            const SizedBox(height: TicketSurSpacing.sm),
            Text(
              l10n.templateCustomSection,
              style: theme.textTheme.titleMedium,
            ),
            const SizedBox(height: TicketSurSpacing.xxs),
            Text(
              category.isInvitation
                  ? l10n.invitationImportHint
                  : l10n.templateImportHint,
              style: theme.textTheme.bodySmall,
            ),
            const SizedBox(height: TicketSurSpacing.xs),
            OutlinedButton.icon(
              key: const Key('template-import'),
              onPressed: _busy ? null : () => unawaited(_import(art, category)),
              icon: const Icon(Icons.upload_file_rounded),
              label: Text(l10n.templateImport),
            ),
            if (effective case final CustomTemplate custom) ...[
              const SizedBox(height: TicketSurSpacing.xs),
              OutlinedButton.icon(
                key: const Key('template-adjust'),
                onPressed: _busy
                    ? null
                    : () => unawaited(_adjust(art, category, custom)),
                icon: const Icon(Icons.open_with_rounded),
                label: Text(l10n.templateAdjust),
              ),
            ],
          ],
          const SizedBox(height: TicketSurSpacing.lg),
          FilledButton(
            key: const Key('template-save'),
            onPressed: _busy ? null : () => unawaited(_save(art.event)),
            child: _busy
                ? const SizedBox.square(
                    dimension: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : Text(l10n.templateSave),
          ),
          if (others.isNotEmpty) ...[
            const SizedBox(height: TicketSurSpacing.xs),
            OutlinedButton.icon(
              key: const Key('template-copy'),
              onPressed: _busy
                  ? null
                  : () => unawaited(_copy(art.event, others)),
              icon: const Icon(Icons.copy_all_rounded),
              label: Text(l10n.templateCopy),
            ),
          ],
          if (saved != null) ...[
            const SizedBox(height: TicketSurSpacing.xs),
            TextButton(
              key: const Key('template-reset'),
              onPressed: _busy ? null : () => unawaited(_reset()),
              child: Text(l10n.templateReset),
            ),
          ],
          const SizedBox(height: TicketSurSpacing.xl),
        ],
      ),
    );
  }
}

/// Vignette d'un modèle d'invitation : aperçu et nom, cadre si choisi.
class _DesignChoice extends StatelessWidget {
  const new({
    required this.label,
    required this.selected,
    required this.onTap,
    required this.preview,
    super.key,
  });

  final String label;
  final bool selected;
  final VoidCallback? onTap;
  final Widget preview;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Semantics(
      button: true,
      selected: selected,
      label: label,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(TicketSurRadii.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            DecoratedBox(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(TicketSurRadii.md),
                border: Border.all(
                  color: selected ? scheme.primary : Colors.transparent,
                  width: 3,
                ),
              ),
              child: Padding(
                padding: const EdgeInsets.all(2),
                child: ExcludeSemantics(child: preview),
              ),
            ),
            const SizedBox(height: TicketSurSpacing.xxs),
            Row(
              children: [
                if (selected)
                  Padding(
                    padding: const EdgeInsets.only(right: 4),
                    child: Icon(
                      Icons.check_circle_rounded,
                      size: 16,
                      color: context.palette.accentText,
                    ),
                  ),
                Expanded(
                  child: ExcludeSemantics(
                    child: Text(
                      label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.labelMedium,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _ThemeChoice extends StatelessWidget {
  const new({
    required this.art,
    required this.category,
    required this.themeId,
    required this.singleFont,
    required this.selected,
    required this.onTap,
  });

  final TicketArt art;
  final TicketCategory category;
  final int themeId;
  final bool singleFont;
  final bool selected;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final scheme = Theme.of(context).colorScheme;
    return Semantics(
      button: true,
      selected: selected,
      label: themeName(l10n, themeId),
      child: InkWell(
        key: Key('template-theme-$themeId'),
        onTap: onTap,
        borderRadius: BorderRadius.circular(TicketSurRadii.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            DecoratedBox(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(TicketSurRadii.md),
                border: Border.all(
                  color: selected ? scheme.primary : Colors.transparent,
                  width: 3,
                ),
              ),
              child: Padding(
                padding: const EdgeInsets.all(2),
                child: ExcludeSemantics(
                  child: _preview(
                    context,
                    art,
                    BuiltinTemplate(themeId, singleFontTitle: singleFont),
                    category,
                  ),
                ),
              ),
            ),
            const SizedBox(height: TicketSurSpacing.xxs),
            Row(
              children: [
                if (selected)
                  Padding(
                    padding: const EdgeInsets.only(right: 4),
                    child: Icon(
                      Icons.check_circle_rounded,
                      size: 16,
                      color: context.palette.accentText,
                    ),
                  ),
                Expanded(
                  child: ExcludeSemantics(
                    child: Text(
                      themeName(l10n, themeId),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.labelMedium,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// Placement du QR et de la référence sur un design importé : glisser,
/// pincer, ou régler la taille ; jamais sous 35 % de la hauteur.
class TemplatePlacementPage extends StatefulWidget {
  const new({
    required this.art,
    required this.template,
    required this.categoryName,
    required this.auto,
    this.luma,
    super.key,
  });

  final TicketArt art;
  final CustomTemplate template;
  final String categoryName;

  /// Placement automatique (bouton « Placement automatique »).
  final QrPlacement auto;

  /// Luminance de l'image (couleurs « Auto » d'une invitation) ; `null` :
  /// les couleurs restent celles enregistrées.
  final ImageLuma? luma;

  @override
  State<TemplatePlacementPage> createState() => _TemplatePlacementPageState();
}

class _TemplatePlacementPageState extends State<TemplatePlacementPage> {
  late QrPlacement _placement = widget.template.placement;
  late CustomInvitationStyle? _style = widget.template.style;
  double _startSize = 0;
  bool _minReached = false;

  double get _aspect => widget.template.aspectRatio;

  /// Taille minimale du QR : 35 % de la hauteur d'une bande, 2,5 cm
  /// imprimé pour une carte (ADR 0074).
  double get _min => _current.minQrSize;

  /// Taille à l'impression choisie (ADR 0075).
  late TicketFormat _format = widget.template.format;
  late CardSize _size = widget.template.cardSize;

  bool get _invitation => widget.template.invitation;

  /// Design tel qu'il sera enregistré.
  CustomTemplate get _current => widget.template
      .withPrint(_format, _size)
      .withPlacement(_placement)
      .withStyle(_style);

  void _update(QrPlacement next, {bool shrinking = false}) {
    final clamped = next.clamped(_aspect, min: _min);
    setState(() {
      _placement = clamped;
      _minReached = shrinking && clamped.qrSize <= _min + 0.0001;
      // Les couleurs « Auto » suivent l'image sous les textes déplacés.
      _style = withAutoInks(_current, widget.luma).style;
    });
  }

  void _restyle(CustomInvitationStyle next) => setState(
    () => _style = withAutoInks(
      widget.template
          .withPrint(_format, _size)
          .withPlacement(_placement)
          .withStyle(next),
      widget.luma,
    ).style,
  );

  /// Taille à l'impression : le QR grandit s'il passe sous 2,5 cm.
  void _choosePrint(TicketFormat format, CardSize size) {
    setState(() {
      _format = format;
      _size = size;
    });
    _update(_placement);
  }

  /// Image sous 150 points par pouce à la taille choisie.
  bool get _lowResolution {
    if (!_format.card) return false;
    final printed = templatePrintSizeMm(_current);
    final inches = math.max(printed.width, printed.height) / 25.4;
    final pixels = math.max(widget.template.width, widget.template.height);
    return pixels / inches < recommendedPrintDpi;
  }

  QrPlacement _with({
    double? qrX,
    double? qrY,
    double? qrSize,
    double? refX,
    double? refY,
  }) => QrPlacement(
    qrX: qrX ?? _placement.qrX,
    qrY: qrY ?? _placement.qrY,
    qrSize: qrSize ?? _placement.qrSize,
    refX: refX ?? _placement.refX,
    refY: refY ?? _placement.refY,
    holderX: _placement.holderX,
    holderY: _placement.holderY,
  );

  /// Taille demandée : centre du QR gardé, minimum signalé.
  void _resize(double size) {
    final shrinking = size < _placement.qrSize || size < _min;
    final target = size.clamp(_min, QrPlacement.maxSize(_aspect));
    final centerX = _placement.qrX + _placement.qrSize / _aspect / 2;
    final centerY = _placement.qrY + _placement.qrSize / 2;
    _update(
      _with(
        qrSize: target,
        qrX: centerX - target / _aspect / 2,
        qrY: centerY - target / 2,
      ),
      shrinking: shrinking && size <= _min + 0.0001,
    );
  }

  /// Cadre déplaçable posé sur l'aperçu.
  Widget _handle({
    required Key key,
    required Rect rect,
    required Color color,
    required GestureDragUpdateCallback onPanUpdate,
  }) => Positioned.fromRect(
    rect: rect,
    child: GestureDetector(
      key: key,
      onPanUpdate: onPanUpdate,
      child: DecoratedBox(
        decoration: BoxDecoration(border: Border.all(color: color, width: 2)),
      ),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final p = _placement;
    final format = _format;
    final style = _style;
    final maxSize = QrPlacement.maxSize(_aspect);
    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.placementTitle),
        actions: [
          TextButton(
            key: const Key('placement-done'),
            onPressed: () => Navigator.of(context).pop(_current),
            child: Text(l10n.placementDone),
          ),
        ],
      ),
      body: ListView(
        key: const Key('placement'),
        padding: const EdgeInsets.all(TicketSurSpacing.md),
        children: [
          Text(
            _invitation ? l10n.placementInvitationHelp : l10n.placementHelp,
            style: theme.textTheme.bodyMedium,
          ),
          if (_invitation) ...[
            const SizedBox(height: TicketSurSpacing.sm),
            Text(l10n.placementPrintSection, style: theme.textTheme.titleSmall),
            const SizedBox(height: TicketSurSpacing.xxs),
            Wrap(
              spacing: TicketSurSpacing.xs,
              runSpacing: TicketSurSpacing.xxs,
              children: [
                for (final (optionFormat, optionSize) in importPrintOptions(
                  widget.template.width,
                  widget.template.height,
                ))
                  ChoiceChip(
                    key: Key(
                      optionFormat.card
                          ? 'placement-print-${optionSize.wireName}'
                          : 'placement-print-band',
                    ),
                    label: Text(switch ((optionFormat.card, optionSize)) {
                      (false, _) => l10n.printSizeBand,
                      (_, CardSize.a6) => l10n.printSizeA6,
                      (_, CardSize.a5) => l10n.printSizeA5,
                      (_, CardSize.a4) => l10n.printSizeA4,
                    }),
                    selected:
                        _format == optionFormat &&
                        (!optionFormat.card || _size == optionSize),
                    onSelected: (_) => _choosePrint(optionFormat, optionSize),
                  ),
              ],
            ),
            const SizedBox(height: TicketSurSpacing.xxs),
            Text(
              format.card
                  ? l10n.placementPrintedSize(
                      _decimal(l10n, templatePrintSizeMm(_current).width / 10),
                      _decimal(l10n, templatePrintSizeMm(_current).height / 10),
                    )
                  : l10n.placementPrintedBand,
              key: const Key('placement-format'),
              style: theme.textTheme.bodySmall,
            ),
            if (_lowResolution)
              Padding(
                padding: const EdgeInsets.only(top: TicketSurSpacing.xxs),
                child: Text(
                  l10n.placementResolutionWarning,
                  key: const Key('placement-resolution-warning'),
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: context.palette.warningText,
                  ),
                ),
              ),
          ],
          const SizedBox(height: TicketSurSpacing.md),
          LayoutBuilder(
            builder: (context, constraints) {
              // Une carte portrait garde une hauteur raisonnable.
              final width = math.min(
                constraints.maxWidth,
                format == TicketFormat.cardPortrait
                    ? 420 * _aspect
                    : constraints.maxWidth,
              );
              final height = width / _aspect;
              final side = p.qrSize * height;
              final unit = width / TicketGeometry.width;
              Rect scaled(Rect r) => Rect.fromLTWH(
                r.left * unit,
                r.top * unit,
                r.width * unit,
                r.height * unit,
              );
              final blockWidth = TicketGeometry.customBlockWidth * unit;
              final texts = _invitation
                  ? customInvitationTexts(_current)
                  : null;
              return Center(
                child: SizedBox(
                  width: width,
                  height: height,
                  child: Stack(
                    children: [
                      Positioned.fill(
                        child: TicketArtArtwork(
                          art: widget.art,
                          template: _current,
                          categoryName: widget.categoryName,
                          invitation: _invitation,
                          holderName: l10n.placementSampleHolder,
                        ),
                      ),
                      Positioned(
                        left: p.qrX * width,
                        top: p.qrY * height,
                        width: side,
                        height: side,
                        child: GestureDetector(
                          key: const Key('placement-qr'),
                          onScaleStart: (_) => _startSize = p.qrSize,
                          onScaleUpdate: (details) {
                            if (details.pointerCount > 1) {
                              _resize(_startSize * details.scale);
                            }
                            final current = _placement;
                            _update(
                              QrPlacement(
                                qrX:
                                    current.qrX +
                                    details.focalPointDelta.dx / width,
                                qrY:
                                    current.qrY +
                                    details.focalPointDelta.dy / height,
                                qrSize: current.qrSize,
                                refX: current.refX,
                                refY: current.refY,
                                holderX: current.holderX,
                                holderY: current.holderY,
                              ),
                              shrinking: _minReached,
                            );
                          },
                          child: DecoratedBox(
                            decoration: BoxDecoration(
                              border: Border.all(
                                color: theme.colorScheme.primary,
                                width: 2,
                              ),
                            ),
                          ),
                        ),
                      ),
                      _handle(
                        key: const Key('placement-ref'),
                        rect: texts == null
                            ? Rect.fromLTWH(
                                p.refX * width - blockWidth / 2,
                                p.refY * height,
                                blockWidth,
                                blockWidth * 0.32,
                              )
                            : scaled(
                                texts.number.rect.expandToInclude(
                                  texts.reference.rect,
                                ),
                              ),
                        color: theme.colorScheme.tertiary,
                        onPanUpdate: (details) => _update(
                          _with(
                            refX: _placement.refX + details.delta.dx / width,
                            refY: _placement.refY + details.delta.dy / height,
                          ),
                        ),
                      ),
                      if (p.holderPlaced)
                        _handle(
                          key: const Key('placement-holder'),
                          rect: texts == null
                              ? Rect.fromLTWH(
                                  p.holderX! * width - blockWidth / 2,
                                  p.holderY! * height,
                                  blockWidth,
                                  blockWidth * 0.14,
                                )
                              : scaled(texts.guest.rect),
                          color: theme.colorScheme.secondary,
                          onPanUpdate: (details) => _update(
                            _placement.withHolder(
                              _placement.holderX! + details.delta.dx / width,
                              _placement.holderY! + details.delta.dy / height,
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              );
            },
          ),
          if (!_invitation)
            SwitchListTile(
              key: const Key('placement-holder-free'),
              contentPadding: EdgeInsets.zero,
              title: Text(l10n.placementHolderFree),
              subtitle: Text(l10n.placementHolderFreeHint),
              value: p.holderPlaced,
              onChanged: (free) => _update(
                free
                    ? _placement.withHolder(
                        p.refX,
                        (p.refY + 0.2).clamp(0, 0.9),
                      )
                    : _placement.withHolder(null, null),
              ),
            ),
          const SizedBox(height: TicketSurSpacing.md),
          Text(l10n.placementSize, style: theme.textTheme.titleSmall),
          Slider(
            key: const Key('placement-qr-size'),
            min: _min,
            max: maxSize,
            value: p.qrSize.clamp(_min, maxSize),
            label: '${(p.qrSize * 100).round()} %',
            onChanged: _resize,
          ),
          if (format.card)
            Text(
              l10n.placementQrPrinted(
                _decimal(
                  l10n,
                  p.qrSize * templatePrintSizeMm(_current).height / 10,
                ),
              ),
              key: const Key('placement-qr-cm'),
              style: theme.textTheme.bodySmall,
            ),
          if (_minReached)
            Text(
              format.card ? l10n.placementMinCard : l10n.placementMinReached,
              key: const Key('placement-min-message'),
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.error,
              ),
            ),
          if (style != null) ...[
            const SizedBox(height: TicketSurSpacing.md),
            Text(l10n.placementGuestSection, style: theme.textTheme.titleSmall),
            const SizedBox(height: TicketSurSpacing.xxs),
            _InkChoice(
              keyPrefix: 'placement-holder-color',
              value: style.holderInk,
              onChanged: (ink) => _restyle(style.copyWith(holderInk: ink)),
            ),
            const SizedBox(height: TicketSurSpacing.xxs),
            Wrap(
              spacing: TicketSurSpacing.xs,
              children: [
                for (final font in CustomFont.values)
                  ChoiceChip(
                    key: Key('placement-holder-font-${font.wireName}'),
                    label: Text(switch (font) {
                      CustomFont.simple => l10n.placementFontSimple,
                      CustomFont.elegant => l10n.placementFontElegant,
                      CustomFont.script => l10n.placementFontScript,
                    }),
                    selected: style.holderFont == font,
                    onSelected: (_) =>
                        _restyle(style.copyWith(holderFont: font)),
                  ),
              ],
            ),
            const SizedBox(height: TicketSurSpacing.sm),
            Text(
              l10n.placementNumberSection,
              style: theme.textTheme.titleSmall,
            ),
            const SizedBox(height: TicketSurSpacing.xxs),
            _InkChoice(
              keyPrefix: 'placement-number-color',
              value: style.numberInk,
              onChanged: (ink) => _restyle(style.copyWith(numberInk: ink)),
            ),
          ],
          const SizedBox(height: TicketSurSpacing.sm),
          OutlinedButton.icon(
            key: const Key('placement-auto'),
            onPressed: () => _update(widget.auto),
            icon: const Icon(Icons.auto_fix_high_rounded),
            label: Text(l10n.placementAuto),
          ),
        ],
      ),
    );
  }
}

/// Couleur d'un texte d'invitation : Auto, Nuit, Blanc ou Or.
class _InkChoice extends StatelessWidget {
  const new({
    required this.keyPrefix,
    required this.value,
    required this.onChanged,
  });

  final String keyPrefix;
  final CustomInk value;
  final ValueChanged<CustomInk> onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final choices = [
      ('auto', l10n.placementColorAuto, null, value.auto, CustomInk.autoNuit),
      (
        'nuit',
        l10n.placementColorNuit,
        CustomInk.nuit.color,
        value == CustomInk.nuit,
        CustomInk.nuit,
      ),
      (
        'white',
        l10n.placementColorWhite,
        CustomInk.white.color,
        value == CustomInk.white,
        CustomInk.white,
      ),
      (
        'gold',
        l10n.placementColorGold,
        CustomInk.gold.color,
        value == CustomInk.gold,
        CustomInk.gold,
      ),
    ];
    return Wrap(
      spacing: TicketSurSpacing.xs,
      children: [
        for (final (name, label, color, selected, ink) in choices)
          ChoiceChip(
            key: Key('$keyPrefix-$name'),
            avatar: color == null
                ? const Icon(Icons.auto_awesome_rounded, size: 16)
                : DecoratedBox(
                    decoration: BoxDecoration(
                      color: color,
                      shape: BoxShape.circle,
                      border: Border.all(color: const Color(0xFF9CA3AF)),
                    ),
                    child: const SizedBox.square(dimension: 16),
                  ),
            label: Text(label),
            selected: selected,
            // « Auto » : la couleur est choisie d'après l'image.
            onSelected: (_) => onChanged(ink),
          ),
      ],
    );
  }
}

/// Catégories qui recevront le même modèle.
class _CopySheet extends StatefulWidget {
  const new({required this.categories, this.note});

  final List<TicketCategory> categories;

  /// Précision sous le titre (modèle d'invitation).
  final String? note;

  @override
  State<_CopySheet> createState() => _CopySheetState();
}

class _CopySheetState extends State<_CopySheet> {
  final _chosen = <String>{};

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(
          TicketSurSpacing.md,
          0,
          TicketSurSpacing.md,
          TicketSurSpacing.md,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              l10n.templateCopyTitle,
              style: Theme.of(context).textTheme.titleMedium,
            ),
            if (widget.note case final note?) ...[
              const SizedBox(height: TicketSurSpacing.xxs),
              Text(
                note,
                key: const Key('copy-note'),
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ],
            const SizedBox(height: TicketSurSpacing.xs),
            for (final category in widget.categories)
              CheckboxListTile(
                key: Key('copy-category-${category.id}'),
                contentPadding: EdgeInsets.zero,
                title: Text(category.name),
                value: _chosen.contains(category.id),
                onChanged: (value) => setState(
                  () => value == true
                      ? _chosen.add(category.id)
                      : _chosen.remove(category.id),
                ),
              ),
            const SizedBox(height: TicketSurSpacing.sm),
            FilledButton(
              key: const Key('copy-confirm'),
              onPressed: _chosen.isEmpty
                  ? null
                  : () => Navigator.of(context).pop(Set.of(_chosen)),
              child: Text(l10n.templateCopyConfirm(_chosen.length)),
            ),
          ],
        ),
      ),
    );
  }
}

/// Cadrage de la photo de couverture sur un thème intégré : glisser pour
/// choisir la partie visible, curseur pour le zoom.
class CoverCropPage extends StatefulWidget {
  const new({
    required this.art,
    required this.template,
    required this.categoryName,
    super.key,
  });

  final TicketArt art;
  final BuiltinTemplate template;
  final String categoryName;

  @override
  State<CoverCropPage> createState() => _CoverCropPageState();
}

class _CoverCropPageState extends State<CoverCropPage> {
  late BuiltinTemplate _template = widget.template;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.cropTitle),
        actions: [
          TextButton(
            key: const Key('crop-done'),
            onPressed: () => Navigator.of(context).pop(_template),
            child: Text(l10n.placementDone),
          ),
        ],
      ),
      body: ListView(
        key: const Key('crop'),
        padding: const EdgeInsets.all(TicketSurSpacing.md),
        children: [
          Text(l10n.cropHelp, style: theme.textTheme.bodyMedium),
          const SizedBox(height: TicketSurSpacing.md),
          LayoutBuilder(
            builder: (context, constraints) {
              final width = constraints.maxWidth;
              return GestureDetector(
                key: const Key('crop-area'),
                onPanUpdate: (details) => setState(() {
                  // Le doigt tire la photo : la partie visible va à l'opposé.
                  final speed = 1.6 / _template.coverZoom;
                  _template = _template.copyWith(
                    coverX:
                        (_template.coverX - details.delta.dx / width * speed)
                            .clamp(0, 1),
                    coverY:
                        (_template.coverY -
                                details.delta.dy / (width / 2.4) * speed)
                            .clamp(0, 1),
                  );
                }),
                child: TicketArtArtwork(
                  art: widget.art,
                  template: _template,
                  categoryName: widget.categoryName,
                ),
              );
            },
          ),
          const SizedBox(height: TicketSurSpacing.md),
          Text(l10n.cropZoom, style: theme.textTheme.titleSmall),
          Slider(
            key: const Key('crop-zoom'),
            min: 1,
            max: BuiltinTemplate.maxZoom,
            value: _template.coverZoom,
            label: '× ${_template.coverZoom.toStringAsFixed(1)}',
            onChanged: (zoom) =>
                setState(() => _template = _template.copyWith(coverZoom: zoom)),
          ),
          OutlinedButton.icon(
            key: const Key('crop-reset'),
            onPressed: () => setState(
              () => _template = _template.copyWith(
                coverX: 1,
                coverY: 0.5,
                coverZoom: 1,
              ),
            ),
            icon: const Icon(Icons.restart_alt_rounded),
            label: Text(l10n.cropReset),
          ),
        ],
      ),
    );
  }
}
