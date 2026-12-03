import 'dart:async';
import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ticketsur/design_system/components/cards.dart';
import 'package:ticketsur/design_system/components/confirm.dart';
import 'package:ticketsur/design_system/components/controls.dart';
import 'package:ticketsur/design_system/components/hero_header.dart';
import 'package:ticketsur/design_system/components/tiles.dart';
import 'package:ticketsur/design_system/ticketsur_palette.dart';
import 'package:ticketsur/design_system/ticketsur_spacing.dart';
import 'package:ticketsur/design_system/tikeo_tints.dart';
import 'package:ticketsur/design_system/widgets/toaster.dart';
import 'package:ticketsur/features/badges/application/badge_design_image.dart';
import 'package:ticketsur/features/badges/application/badge_providers.dart';
import 'package:ticketsur/features/badges/domain/badge.dart';
import 'package:ticketsur/features/badges/domain/badge_custom_design.dart';
import 'package:ticketsur/features/badges/presentation/artwork/badge_artwork.dart';
import 'package:ticketsur/features/badges/presentation/badge_widgets.dart';
import 'package:ticketsur/l10n/l10n.dart';

/// Nom court d'un élément d'un design importé.
String badgeElementLabel(AppLocalizations l10n, BadgeElementKind kind) =>
    switch (kind) {
      BadgeElementKind.photo => l10n.badgeElementPhoto,
      BadgeElementKind.name => l10n.badgeElementName,
      BadgeElementKind.jobTitle => l10n.badgeElementJob,
      BadgeElementKind.company => l10n.badgeElementCompany,
      BadgeElementKind.category => l10n.badgeElementCategory,
      BadgeElementKind.validity => l10n.badgeElementValidity,
      BadgeElementKind.number => l10n.badgeElementNumber,
      BadgeElementKind.event => l10n.badgeElementEvent,
      BadgeElementKind.logo => l10n.badgeElementLogo,
      BadgeElementKind.qr => l10n.badgeElementQr,
    };

/// Message d'une image refusée à l'import.
String badgeImageProblemText(
  AppLocalizations l10n,
  BadgeFormat format,
  BadgeImageProblem problem,
) => switch (problem) {
  BadgeImageProblem.format =>
    format == BadgeFormat.a6
        ? l10n.badgeCustomErrorFormatA6
        : l10n.badgeCustomErrorFormatCr80,
  BadgeImageProblem.resolution => l10n.badgeCustomErrorResolution(
    format.minImageWidth,
  ),
  BadgeImageProblem.tooLarge => l10n.badgeCustomErrorTooLarge,
  BadgeImageProblem.unreadable => l10n.badgeCustomErrorUnreadable,
};

/// B12 · Mon design de badge (ADR 0070) : image importée, éléments placés
/// dessus (glisser, redimensionner), réglages des textes, bandeau
/// automatique ; image de carte CR80 facultative. Enregistre le design de
/// l'événement ([categoryId] null) ou d'une catégorie, avec les
/// informations affichées [fields], et renvoie les réglages à jour.
class BadgeCustomDesignPage extends ConsumerStatefulWidget {
  const new({
    required this.eventId,
    required this.organizationId,
    required this.fields,
    required this.sample,
    this.categoryId,
    this.initial,
    super.key,
  });

  final String eventId;
  final String organizationId;
  final String? categoryId;
  final CustomBadgeDesign? initial;
  final Map<String, bool> fields;

  /// Contenu d'exemple de l'aperçu (catégorie, événement, logo).
  final BadgeArtData sample;

  @override
  ConsumerState<BadgeCustomDesignPage> createState() =>
      _BadgeCustomDesignPageState();
}

class _BadgeCustomDesignPageState extends ConsumerState<BadgeCustomDesignPage> {
  late BadgeLayout? _a6 = widget.initial?.a6;
  late BadgeLayout? _cr80 = widget.initial?.cr80;
  late bool _autoBand = widget.initial?.autoBand ?? true;
  BadgeFormat _format = BadgeFormat.a6;
  BadgeElementKind? _selected;
  bool _picking = false;
  bool _busy = false;
  bool _dirty = false;

  BadgeLayout? get _layout => _format == BadgeFormat.a6 ? _a6 : _cr80;

  void _setLayout(BadgeLayout? layout, {BadgeFormat? format}) => setState(() {
    if ((format ?? _format) == BadgeFormat.a6) {
      _a6 = layout;
    } else {
      _cr80 = layout;
    }
    _dirty = true;
  });

  Future<void> _pick(BadgeFormat format) async {
    final l10n = context.l10n;
    final toaster = Toaster.of(context);
    final picked = await ref.read(badgeDesignPickerProvider)();
    if (picked == null || !mounted) return;
    setState(() => _picking = true);
    BadgeDesignImage image;
    try {
      image = await ref.read(badgeDesignAnalyzerProvider)(
        picked.bytes,
        picked.mimeType,
      );
    } on Object {
      toaster.error(
        badgeImageProblemText(l10n, format, BadgeImageProblem.unreadable),
        key: const Key('badge-custom-error'),
      );
      return;
    } finally {
      if (mounted) setState(() => _picking = false);
    }
    if (!mounted) return;
    final problem = image.bytes.length > 5 * 1024 * 1024
        ? BadgeImageProblem.tooLarge
        : badgeImageProblem(format, image.width, image.height);
    if (problem != null) {
      toaster.error(
        badgeImageProblemText(l10n, format, problem),
        key: const Key('badge-custom-error'),
      );
      return;
    }
    final aspect = image.width / image.height;
    final previous = format == BadgeFormat.a6 ? _a6 : _cr80;
    final elements = switch (previous) {
      // Nouvelle image : mêmes éléments, aux mêmes proportions.
      final layout? => {
        for (final MapEntry(:key, :value) in layout.elements.entries)
          key: clampBadgeElement(format, key, value, aspect),
      },
      null => badgeDefaultLayout(
        format,
        aspect,
        lightSquare: image.lightSquare,
        kinds: format == BadgeFormat.cr80 && _a6 != null
            ? _a6!.elements.keys.toSet()
            : badgeDefaultElements,
      ),
    };
    rememberBadgeLuminance(MemoryImage(image.bytes), image.luminance);
    _setLayout(
      BadgeLayout(
        localBytes: image.bytes,
        mimeType: image.mimeType,
        imageWidth: image.width,
        imageHeight: image.height,
        elements: elements,
      ),
      format: format,
    );
    setState(() {
      _format = format;
      _selected = null;
    });
    if (previous == null) {
      // QR déplacé vers une zone claire libre, ou à sa place type.
      final placedQr =
          elements[BadgeElementKind.qr] !=
          badgeDefaultSlot(format, BadgeElementKind.qr, aspect);
      toaster.info(
        placedQr ? l10n.badgeCustomPlacedQr : l10n.badgeCustomPlaced,
        key: const Key('badge-custom-placed'),
      );
    }
  }

  void _toggle(BadgeElementKind kind, bool on) {
    final layout = _layout!;
    final elements = {...layout.elements};
    if (on) {
      elements[kind] = badgeDefaultSlot(_format, kind, layout.imageAspect);
    } else {
      elements.remove(kind);
    }
    _setLayout(layout.withElements(elements));
    setState(
      () => _selected = on ? kind : (_selected == kind ? null : _selected),
    );
  }

  void _update(BadgeElementKind kind, BadgeElement element) {
    final layout = _layout!;
    _setLayout(
      layout.withElements({
        ...layout.elements,
        kind: clampBadgeElement(_format, kind, element, layout.imageAspect),
      }),
    );
  }

  Future<void> _save() async {
    final l10n = context.l10n;
    final toaster = Toaster.of(context);
    final navigator = Navigator.of(context);
    final repository = ref.read(badgeRepositoryProvider);
    setState(() => _busy = true);
    try {
      Future<BadgeLayout> upload(BadgeLayout layout) async {
        if (!layout.needsUpload) return layout;
        final path = await repository.uploadDesignImage(
          organizationId: widget.organizationId,
          bytes: layout.localBytes!,
          mimeType: layout.mimeType ?? 'image/jpeg',
        );
        final url = repository.designImageUrl(path);
        // La luminance mesurée à l'import sert aussi à l'image enregistrée.
        if (cachedBadgeLuminance(MemoryImage(layout.localBytes!))
            case final luminance?) {
          rememberBadgeLuminance(NetworkImage(url), luminance);
        }
        return layout.uploaded(path, url);
      }

      // Une seule image envoyée, même en cas de nouvel essai.
      final a6 = await upload(_a6!);
      _a6 = a6;
      BadgeLayout? cr80;
      if (_cr80 case final card?) {
        cr80 = await upload(card);
        _cr80 = cr80;
      }
      final design = CustomBadgeDesign(a6: a6, cr80: cr80, autoBand: _autoBand);
      final setup = await repository.saveDesign(
        widget.eventId,
        categoryId: widget.categoryId,
        design: design.toJson(),
        fields: widget.fields,
      );
      _dirty = false;
      navigator.pop(setup);
    } on BadgeFailure catch (failure) {
      toaster.error(
        badgeFailureMessage(l10n, failure),
        key: const Key('badge-custom-save-error'),
      );
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _leave() async {
    final l10n = context.l10n;
    final navigator = Navigator.of(context);
    final leave = await confirmAction(
      context,
      title: l10n.badgeCustomLeaveTitle,
      body: l10n.badgeCustomLeaveBody,
      confirmLabel: l10n.badgeCustomLeave,
      danger: true,
      confirmKey: const Key('badge-custom-leave'),
    );
    if (leave && mounted) navigator.pop();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final layout = _layout;
    return PopScope(
      canPop: !_dirty,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) unawaited(_leave());
      },
      child: Scaffold(
        key: const Key('badge-custom'),
        appBar: TikeoAppBar(title: Text(l10n.badgeCustomTitle)),
        body: _a6 == null
            ? _Empty(
                busy: _picking,
                onPick: () => unawaited(_pick(BadgeFormat.a6)),
              )
            : Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(
                      TicketSurSpacing.md,
                      8,
                      TicketSurSpacing.md,
                      0,
                    ),
                    child: Wrap(
                      spacing: 8,
                      alignment: WrapAlignment.center,
                      children: [
                        for (final (format, label) in [
                          (BadgeFormat.a6, l10n.badgePrintFormatA6),
                          (BadgeFormat.cr80, l10n.badgePrintFormatCr80),
                        ])
                          ChoiceChip(
                            key: Key('badge-custom-format-${format.name}'),
                            label: Text(label),
                            selected: _format == format,
                            onSelected: (_) => setState(() {
                              _format = format;
                              _selected = null;
                            }),
                          ),
                      ],
                    ),
                  ),
                  Expanded(
                    flex: 11,
                    child: Padding(
                      padding: const EdgeInsets.all(TicketSurSpacing.sm),
                      child: _Canvas(
                        format: _format,
                        art: layout == null
                            ? badgeCustomArtOf(
                                CustomBadgeDesign(
                                  a6: _a6!,
                                  autoBand: _autoBand,
                                ),
                                _format,
                              )
                            : BadgeCustomArt(
                                layout: layout,
                                autoBand: _autoBand,
                                image: badgeLayoutImage(layout),
                              ),
                        editable: layout != null,
                        fields: widget.fields,
                        sample: widget.sample,
                        selected: _selected,
                        onSelect: (kind) => setState(() => _selected = kind),
                        onChanged: _update,
                      ),
                    ),
                  ),
                  const Divider(height: 1),
                  Expanded(
                    flex: 9,
                    child: _Panel(
                      format: _format,
                      layout: layout,
                      selected: _selected,
                      fields: widget.fields,
                      autoBand: _autoBand,
                      busy: _picking || _busy,
                      onToggle: _toggle,
                      onUpdate: _update,
                      onAutoBand: (value) => setState(() {
                        _autoBand = value;
                        _dirty = true;
                      }),
                      onPick: () => unawaited(_pick(_format)),
                      onCardReset: () => setState(() {
                        _cr80 = null;
                        _selected = null;
                        _dirty = true;
                      }),
                    ),
                  ),
                ],
              ),
        bottomNavigationBar: _a6 == null
            ? null
            : SafeArea(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(
                    TicketSurSpacing.md,
                    8,
                    TicketSurSpacing.md,
                    TicketSurSpacing.sm,
                  ),
                  child: TikeoPrimaryButton(
                    key: const Key('badge-custom-save'),
                    label: l10n.badgeCustomSave,
                    icon: Icons.check_rounded,
                    busy: _busy,
                    onPressed: _busy || _picking
                        ? null
                        : () => unawaited(_save()),
                  ),
                ),
              ),
      ),
    );
  }
}

/// Avant l'import : explication et choix de l'image.
class _Empty extends StatelessWidget {
  const new({required this.busy, required this.onPick});

  final bool busy;
  final VoidCallback onPick;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    return SingleChildScrollView(
      padding: const EdgeInsets.all(TicketSurSpacing.lg),
      child: Column(
        children: [
          const SizedBox(height: TicketSurSpacing.lg),
          Icon(
            Icons.add_photo_alternate_rounded,
            size: 72,
            color: context.palette.accentText,
          ),
          const SizedBox(height: TicketSurSpacing.md),
          Text(
            l10n.badgeCustomEmptyTitle,
            textAlign: TextAlign.center,
            style: theme.textTheme.titleLarge,
          ),
          const SizedBox(height: 8),
          Text(
            l10n.badgeCustomEmptyBody,
            key: const Key('badge-custom-empty'),
            textAlign: TextAlign.center,
            style: theme.textTheme.bodyMedium,
          ),
          const SizedBox(height: TicketSurSpacing.lg),
          TikeoPrimaryButton(
            key: const Key('badge-custom-pick'),
            label: l10n.badgeCustomPick,
            icon: Icons.photo_library_rounded,
            busy: busy,
            onPressed: busy ? null : onPick,
          ),
        ],
      ),
    );
  }
}

/// Badge à l'échelle de l'écran, avec les cadres des éléments par-dessus :
/// toucher pour choisir, glisser pour déplacer, poignée pour redimensionner.
class _Canvas extends StatelessWidget {
  const new({
    required this.format,
    required this.art,
    required this.editable,
    required this.fields,
    required this.sample,
    required this.selected,
    required this.onSelect,
    required this.onChanged,
  });

  final BadgeFormat format;
  final BadgeCustomArt art;
  final bool editable;
  final Map<String, bool> fields;
  final BadgeArtData sample;
  final BadgeElementKind? selected;
  final ValueChanged<BadgeElementKind?> onSelect;
  final void Function(BadgeElementKind kind, BadgeElement element) onChanged;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final width = math.min(
        constraints.maxWidth,
        constraints.maxHeight / format.ratio,
      );
      final height = width * format.ratio;
      final elements = editable
          ? art.layout.elements
          : const <BadgeElementKind, BadgeElement>{};
      return Center(
        child: SizedBox(
          key: const Key('badge-custom-canvas'),
          width: width,
          height: height,
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              Positioned.fill(
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () => onSelect(null),
                  child: ExcludeSemantics(
                    child: FittedBox(
                      key: const Key('badge-custom-preview'),
                      child: BadgeArtwork(
                        design: 1,
                        custom: art,
                        format: format,
                        fields: fields,
                        data: sample,
                      ),
                    ),
                  ),
                ),
              ),
              for (final MapEntry(:key, :value) in elements.entries)
                _Frame(
                  key: Key('badge-custom-element-${key.wireName}'),
                  kind: key,
                  element: value,
                  canvas: Size(width, height),
                  selected: key == selected,
                  hidden: key.field != null && !(fields[key.field] ?? true),
                  onTap: () => onSelect(key),
                  onChanged: (element) => onChanged(key, element),
                ),
              if (selected case final kind? when elements[kind] != null)
                _Handle(
                  kind: kind,
                  element: elements[kind]!,
                  canvas: Size(width, height),
                  onChanged: (element) => onChanged(kind, element),
                ),
            ],
          ),
        ),
      );
    },
  );
}

/// Cadre pointillé menthe d'un élément, avec son nom.
class _Frame extends StatelessWidget {
  const new({
    required this.kind,
    required this.element,
    required this.canvas,
    required this.selected,
    required this.hidden,
    required this.onTap,
    required this.onChanged,
    super.key,
  });

  final BadgeElementKind kind;
  final BadgeElement element;
  final Size canvas;
  final bool selected;

  /// Masqué par « Informations affichées » : cadre vide, nom toujours
  /// visible pour le reconnaître.
  final bool hidden;
  final VoidCallback onTap;
  final ValueChanged<BadgeElement> onChanged;

  static const Color _mint = Color(0xFF00C9A7);

  @override
  Widget build(BuildContext context) {
    final width = element.w * canvas.width;
    final height = kind == BadgeElementKind.qr
        ? width
        : element.h * canvas.height;
    return Positioned(
      left: element.x * canvas.width,
      top: element.y * canvas.height,
      width: width,
      height: height,
      child: Semantics(
        button: true,
        selected: selected,
        label: badgeElementLabel(context.l10n, kind),
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: onTap,
          onPanStart: (_) => onTap(),
          onPanUpdate: (details) => onChanged(
            element.copyWith(
              x: element.x + details.delta.dx / canvas.width,
              y: element.y + details.delta.dy / canvas.height,
            ),
          ),
          child: CustomPaint(
            painter: _DashedBorder(color: _mint, solid: selected),
            // Nom de l'élément choisi (ou masqué) seulement : il ne cache
            // pas le contenu des autres.
            child: Align(
              alignment: Alignment.topLeft,
              child: !selected && !hidden
                  ? null
                  : ExcludeSemantics(
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 3),
                        color: selected ? _mint : const Color(0xCC022445),
                        child: Text(
                          badgeElementLabel(context.l10n, kind),
                          maxLines: 1,
                          style: TextStyle(
                            fontSize: 9,
                            height: 1.3,
                            fontWeight: FontWeight.w700,
                            color: selected
                                ? const Color(0xFF022445)
                                : const Color(0xFFFFFFFF),
                          ),
                        ),
                      ),
                    ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Poignée du coin bas droit de l'élément choisi.
class _Handle extends StatelessWidget {
  const new({
    required this.kind,
    required this.element,
    required this.canvas,
    required this.onChanged,
  });

  final BadgeElementKind kind;
  final BadgeElement element;
  final Size canvas;
  final ValueChanged<BadgeElement> onChanged;

  static const double _size = 28;

  @override
  Widget build(BuildContext context) {
    final right = (element.x + element.w) * canvas.width;
    final bottom = kind == BadgeElementKind.qr
        ? element.y * canvas.height + element.w * canvas.width
        : (element.y + element.h) * canvas.height;
    return Positioned(
      left: right - _size / 2,
      top: bottom - _size / 2,
      width: _size,
      height: _size,
      child: Semantics(
        label: context.l10n.badgeCustomResizeHandle,
        child: GestureDetector(
          key: const Key('badge-custom-handle'),
          behavior: HitTestBehavior.opaque,
          onPanUpdate: (details) => onChanged(
            kind == BadgeElementKind.qr
                ? element.copyWith(
                    w:
                        element.w +
                        math.max(details.delta.dx, details.delta.dy) /
                            canvas.width,
                  )
                : element.copyWith(
                    w: element.w + details.delta.dx / canvas.width,
                    h: element.h + details.delta.dy / canvas.height,
                  ),
          ),
          child: Center(
            child: Container(
              width: 16,
              height: 16,
              decoration: BoxDecoration(
                color: const Color(0xFF00C9A7),
                shape: BoxShape.circle,
                border: Border.all(color: const Color(0xFF022445), width: 2),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _DashedBorder extends CustomPainter {
  const new({required this.color, required this.solid});

  final Color color;
  final bool solid;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = solid ? 2 : 1.4;
    final rect = Offset.zero & size;
    if (solid) {
      canvas.drawRect(rect, paint);
      return;
    }
    const dash = 5.0;
    const gap = 3.0;
    void line(Offset a, Offset b) {
      final length = (b - a).distance;
      final direction = (b - a) / length;
      for (var d = 0.0; d < length; d += dash + gap) {
        canvas.drawLine(
          a + direction * d,
          a + direction * math.min(d + dash, length),
          paint,
        );
      }
    }

    line(rect.topLeft, rect.topRight);
    line(rect.topRight, rect.bottomRight);
    line(rect.bottomRight, rect.bottomLeft);
    line(rect.bottomLeft, rect.topLeft);
  }

  @override
  bool shouldRepaint(_DashedBorder oldDelegate) =>
      oldDelegate.color != color || oldDelegate.solid != solid;
}

/// Réglages sous le badge : éléments affichés, élément choisi, bandeau,
/// image.
class _Panel extends StatelessWidget {
  const new({
    required this.format,
    required this.layout,
    required this.selected,
    required this.fields,
    required this.autoBand,
    required this.busy,
    required this.onToggle,
    required this.onUpdate,
    required this.onAutoBand,
    required this.onPick,
    required this.onCardReset,
  });

  final BadgeFormat format;

  /// Mise en page du format ; `null` : carte automatique.
  final BadgeLayout? layout;
  final BadgeElementKind? selected;
  final Map<String, bool> fields;
  final bool autoBand;
  final bool busy;
  final void Function(BadgeElementKind kind, bool on) onToggle;
  final void Function(BadgeElementKind kind, BadgeElement element) onUpdate;
  final ValueChanged<bool> onAutoBand;
  final VoidCallback onPick;
  final VoidCallback onCardReset;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final tints = context.tints;
    final layout = this.layout;
    final element = selected == null ? null : layout?.elements[selected];
    // Réglages de taille raisonnable : tout est construit.
    return SingleChildScrollView(
      key: const Key('badge-custom-panel'),
      padding: const EdgeInsets.all(TicketSurSpacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (layout == null) ...[
            TintedBanner(
              key: const Key('badge-custom-cr80-auto'),
              tint: tints.blue,
              icon: Icons.auto_awesome_rounded,
              title: l10n.badgeCustomCr80Auto,
            ),
            const SizedBox(height: 8),
            OutlinedButton.icon(
              key: const Key('badge-custom-pick-cr80'),
              onPressed: busy ? null : onPick,
              icon: const Icon(Icons.add_photo_alternate_rounded),
              label: Text(l10n.badgeCustomPickCr80),
            ),
          ] else ...[
            // L'élément choisi d'abord : ses réglages restent à portée.
            if (selected case final kind? when element != null)
              _ElementSettings(
                kind: kind,
                element: element,
                hidden: kind.field != null && !(fields[kind.field] ?? true),
                onChanged: (value) => onUpdate(kind, value),
              )
            else
              Text(
                l10n.badgeCustomSelectHint,
                key: const Key('badge-custom-select-hint'),
                style: theme.textTheme.bodyMedium,
              ),
            const SizedBox(height: TicketSurSpacing.sm),
            SectionHeader(
              title: l10n.badgeCustomElements,
              icon: Icons.layers_rounded,
            ),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: [
                for (final kind in BadgeElementKind.values)
                  FilterChip(
                    key: Key('badge-custom-chip-${kind.wireName}'),
                    label: Text(badgeElementLabel(l10n, kind)),
                    selected: layout.elements.containsKey(kind),
                    onSelected: kind.required
                        ? null
                        : (value) => onToggle(kind, value),
                  ),
              ],
            ),
          ],
          const SizedBox(height: TicketSurSpacing.sm),
          SwitchListTile(
            key: const Key('badge-custom-band'),
            contentPadding: EdgeInsets.zero,
            value: autoBand,
            title: Text(l10n.badgeCustomBand),
            subtitle: Text(l10n.badgeCustomBandHint),
            onChanged: onAutoBand,
          ),
          if (layout != null) ...[
            OutlinedButton.icon(
              key: const Key('badge-custom-change'),
              onPressed: busy ? null : onPick,
              icon: const Icon(Icons.image_rounded),
              label: Text(l10n.badgeCustomChange),
            ),
            if (format == BadgeFormat.cr80)
              TextButton.icon(
                key: const Key('badge-custom-cr80-reset'),
                onPressed: busy ? null : onCardReset,
                icon: const Icon(Icons.auto_awesome_rounded),
                label: Text(l10n.badgeCustomCr80Reset),
              ),
            const SizedBox(height: TicketSurSpacing.sm),
            Text(
              l10n.badgeCustomTips,
              key: const Key('badge-custom-tips'),
              style: theme.textTheme.bodySmall,
            ),
          ],
        ],
      ),
    );
  }
}

/// Réglages de l'élément choisi.
class _ElementSettings extends StatelessWidget {
  const new({
    required this.kind,
    required this.element,
    required this.hidden,
    required this.onChanged,
  });

  final BadgeElementKind kind;
  final BadgeElement element;

  /// Masqué par « Informations affichées » (B11).
  final bool hidden;
  final ValueChanged<BadgeElement> onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final tints = context.tints;
    Widget chips<T>(
      String prefix,
      List<(T, String, String)> options,
      T value,
      ValueChanged<T> onSelected,
    ) => Wrap(
      spacing: 6,
      runSpacing: 6,
      children: [
        for (final (option, name, label) in options)
          ChoiceChip(
            key: Key('$prefix-$name'),
            label: Text(label),
            selected: option == value,
            onSelected: (_) => onSelected(option),
          ),
      ],
    );
    final size = element.size;
    return TikeoCard(
      key: const Key('badge-custom-settings'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            l10n.badgeCustomSettingsOf(badgeElementLabel(l10n, kind)),
            style: theme.textTheme.titleMedium,
          ),
          if (hidden) ...[
            const SizedBox(height: 6),
            TintedBanner(
              key: const Key('badge-custom-hidden'),
              tint: tints.amber,
              icon: Icons.visibility_off_rounded,
              title: l10n.badgeCustomHiddenField,
            ),
          ],
          const SizedBox(height: 8),
          if (kind == BadgeElementKind.qr)
            Text(
              l10n.badgeCustomQrHint,
              key: const Key('badge-custom-qr-hint'),
              style: theme.textTheme.bodySmall,
            )
          else if (kind == BadgeElementKind.photo) ...[
            Text(l10n.badgeCustomShape, style: theme.textTheme.labelMedium),
            const SizedBox(height: 6),
            chips(
              'badge-custom-shape',
              [
                (
                  BadgePhotoShape.rounded,
                  'rounded',
                  l10n.badgeCustomShapeRounded,
                ),
                (BadgePhotoShape.round, 'round', l10n.badgeCustomShapeRound),
              ],
              element.shape,
              (shape) => onChanged(element.copyWith(shape: shape)),
            ),
          ] else if (kind.isText) ...[
            Text(l10n.badgeCustomColor, style: theme.textTheme.labelMedium),
            const SizedBox(height: 6),
            chips(
              'badge-custom-color',
              [
                (BadgeTextColor.auto, 'auto', l10n.badgeCustomColorAuto),
                (BadgeTextColor.night, 'night', l10n.badgeCustomColorNight),
                (BadgeTextColor.white, 'white', l10n.badgeCustomColorWhite),
                (
                  BadgeTextColor.category,
                  'category',
                  l10n.badgeCustomColorCategory,
                ),
              ],
              element.color,
              (color) => onChanged(element.copyWith(color: color)),
            ),
            if (element.color == BadgeTextColor.auto)
              Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Text(
                  l10n.badgeCustomColorAutoHint,
                  style: theme.textTheme.bodySmall,
                ),
              ),
            const SizedBox(height: 8),
            Text(l10n.badgeCustomAlign, style: theme.textTheme.labelMedium),
            const SizedBox(height: 6),
            chips(
              'badge-custom-align',
              [
                (BadgeTextAlign.start, 'start', l10n.badgeCustomAlignStart),
                (BadgeTextAlign.center, 'center', l10n.badgeCustomAlignCenter),
                (BadgeTextAlign.end, 'end', l10n.badgeCustomAlignEnd),
              ],
              element.align,
              (align) => onChanged(element.copyWith(align: align)),
            ),
            SwitchListTile(
              key: const Key('badge-custom-size-auto'),
              contentPadding: EdgeInsets.zero,
              value: size == null,
              title: Text(l10n.badgeCustomSizeAuto),
              subtitle: Text(l10n.badgeCustomSizeAutoHint),
              onChanged: (auto) => onChanged(
                element.copyWith(
                  size: () => auto ? null : (element.h * 0.7).clamp(0.015, 0.1),
                ),
              ),
            ),
            if (size != null)
              Slider(
                key: const Key('badge-custom-size'),
                value: size.clamp(0.015, 0.1),
                min: 0.015,
                max: 0.1,
                label: l10n.badgeCustomSize,
                semanticFormatterCallback: (value) =>
                    '${l10n.badgeCustomSize} ${(value * 1000).round()}',
                onChanged: (value) =>
                    onChanged(element.copyWith(size: () => value)),
              ),
          ],
        ],
      ),
    );
  }
}
