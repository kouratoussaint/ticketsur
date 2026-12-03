part of 'ticket_artwork.dart';

// ---------------------------------------------------------------------------
// Modèles d'invitation (ADR 0073)
// ---------------------------------------------------------------------------

/// Style d'un texte d'invitation : même police qu'à l'impression.
TextStyle invitationTextStyle(
  InvitationFont font,
  double size,
  Color color, {
  double letterSpacing = 0,
  double height = 1.15,
}) {
  final (family, weight, italic) = switch (font) {
    InvitationFont.serif => ('PlayfairDisplay', FontWeight.w400, false),
    InvitationFont.serifBold => ('PlayfairDisplay', FontWeight.w700, false),
    InvitationFont.serifItalic => ('PlayfairDisplay', FontWeight.w400, true),
    InvitationFont.script => ('Yellowtail', FontWeight.w400, false),
    InvitationFont.condensed => ('BebasNeue', FontWeight.w400, false),
    InvitationFont.rounded => ('Nunito', FontWeight.w900, false),
    InvitationFont.sans => ('Inter', FontWeight.w500, false),
    InvitationFont.sansBold => ('Inter', FontWeight.w700, false),
  };
  return TextStyle(
    fontFamily: family,
    fontWeight: weight,
    fontStyle: italic ? FontStyle.italic : FontStyle.normal,
    fontSize: size,
    color: color,
    letterSpacing: letterSpacing,
    height: height,
  );
}

/// Texte sombre sur le talon blanc d'un modèle à fond sombre.
const _nuitInk = Color(0xFF111827);

/// Facteur d'échelle des textes selon le format (paysage = 1).
double _formatScale(TicketFormat format) => switch (format) {
  TicketFormat.band => 0.72,
  TicketFormat.cardLandscape => 1,
  TicketFormat.cardPortrait => 1.42,
};

/// Taille du titre selon sa longueur, le format et la police.
double invitationTitleSize(
  String title,
  TicketFormat format,
  InvitationFont font,
) {
  final base = switch (title.characters.length) {
    <= 12 => 60.0,
    <= 20 => 52.0,
    <= 30 => 44.0,
    <= 44 => 38.0,
    _ => 32.0,
  };
  final fontScale = switch (font) {
    InvitationFont.condensed => 1.25,
    InvitationFont.rounded => 0.95,
    _ => 1.0,
  };
  final formatScale = switch (format) {
    TicketFormat.band => 0.72,
    TicketFormat.cardLandscape => 1.15,
    TicketFormat.cardPortrait => 1.6,
  };
  return base * formatScale * fontScale;
}

/// Texte posé ticket par ticket ([InvitationText]) : réduit s'il est trop
/// long, centré verticalement dans son cadre (comme dans le PDF).
Widget _slotText(InvitationText slot, String text, {Key? key}) =>
    Positioned.fromRect(
      rect: slot.rect,
      child: Align(
        alignment: slot.centered ? Alignment.center : Alignment.centerLeft,
        child: FittedBox(
          fit: BoxFit.scaleDown,
          alignment: slot.centered ? Alignment.center : Alignment.centerLeft,
          child: Text(
            text,
            key: key,
            maxLines: 1,
            style: invitationTextStyle(
              slot.font,
              slot.size,
              slot.color,
              letterSpacing: slot.letterSpacing,
            ),
          ),
        ),
      ),
    );

class _InvitationTicket extends StatelessWidget {
  const new({required this.widget, required this.template});

  final TicketArtwork widget;
  final InvitationTemplate template;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final layout = InvitationLayout.of(template);
    final design = template.style;
    final format = template.format;
    final art = widget.art;
    final event = art.event;
    final shown = widget.shown;
    final scale = _formatScale(format);
    final centered = format == TicketFormat.cardPortrait;
    final official = design.id == 7;
    final showGuest = shown.show(TicketField.holder);
    final start = wallTimeIn(event.timezone, event.startsAt);
    final end = wallTimeIn(event.timezone, event.endsAt);
    final place = [?event.venue, ?event.city].join(', ');
    final formula = shown.show(TicketField.formula)
        ? switch (shown.fields.formula) {
            final text? => text.replaceAll('{structure}', art.organizationName),
            null when official => l10n.invitationFormulaOfficial(
              art.organizationName,
            ),
            null => l10n.ticketFormulaDefault(art.organizationName),
          }.trim()
        : null;
    final lines = [
      if (event.tagline case final tagline?
          when shown.show(TicketField.tagline))
        (tagline, const Key('artwork-tagline')),
      if (shown.fields.freeText case final text?
          when shown.show(TicketField.freeText))
        (text, const Key('artwork-free-text')),
    ];
    final entries = shown.show(TicketField.entries)
        ? switch (shown.entryPolicy) {
            EntryPolicy.perDay => l10n.ticketEntriesPerDay,
            EntryPolicy.limited => l10n.ticketEntriesCount(
              shown.maxEntries ?? 2,
            ),
            EntryPolicy.single => l10n.ticketEntriesCount(1),
          }
        : null;
    final personal = shown.show(TicketField.personalNotice)
        ? l10n.ticketPersonalNotice.toUpperCase()
        : null;
    final category = shown.show(TicketField.categoryName)
        ? widget.categoryName.toUpperCase()
        : null;
    final mention = shown.show(TicketField.invitationMention);
    final headlineBottom = showGuest
        ? layout.headlineBottom
        : layout.headlineBottomWithoutGuest;

    final headline = SizedBox(
      width: layout.contentWidth,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: centered
            ? CrossAxisAlignment.center
            : CrossAxisAlignment.start,
        children: [
          if (mention && !official) ...[
            _InvitationMention(design: design, scale: scale),
            SizedBox(height: 10 * scale),
          ],
          if (formula != null) ...[
            Text(
              formula,
              key: const Key('artwork-formula'),
              textAlign: centered ? TextAlign.center : TextAlign.start,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: invitationTextStyle(
                InvitationFont.serifItalic,
                21 * scale,
                design.muted,
              ),
            ),
            SizedBox(height: 8 * scale),
          ],
          Text(
            design.titleCaps ? event.title.toUpperCase() : event.title,
            key: const Key('artwork-title'),
            textAlign: centered ? TextAlign.center : TextAlign.start,
            maxLines: format == TicketFormat.band ? 2 : 3,
            overflow: TextOverflow.ellipsis,
            style: invitationTextStyle(
              design.titleFont,
              invitationTitleSize(event.title, format, design.titleFont),
              design.titleColor,
              height: 1.08,
              letterSpacing: design.titleCaps ? 2 : 0,
            ),
          ),
          for (final (text, key) in lines) ...[
            SizedBox(height: 6 * scale),
            Text(
              text,
              key: key,
              textAlign: centered ? TextAlign.center : TextAlign.start,
              maxLines: format == TicketFormat.band ? 1 : 2,
              overflow: TextOverflow.ellipsis,
              style: invitationTextStyle(
                InvitationFont.sans,
                18 * scale,
                design.muted,
              ),
            ),
          ],
        ],
      ),
    );

    return ClipRRect(
      borderRadius: BorderRadius.circular(format.card ? 0 : 14),
      child: Stack(
        children: [
          Positioned.fill(
            child: _InvitationBackdrop(
              design: design,
              format: format,
              coverUrl: shown.show(TicketField.photo) ? event.coverUrl : null,
            ),
          ),
          if (official)
            _OfficialBand(
              format: format,
              mention: mention ? l10n.invitationCardMention : null,
              left: centered ? null : layout.contentLeft,
            ),
          if (official &&
              shown.show(TicketField.orgLogo) &&
              format != TicketFormat.band)
            _OfficialSeal(
              art: art,
              design: design,
              rect: format == TicketFormat.cardPortrait
                  ? Rect.fromCenter(
                      center: const Offset(540, 196),
                      width: 120,
                      height: 120,
                    )
                  : const Rect.fromLTWH(886, 154, 112, 112),
            ),
          ..._header(
            context,
            layout: layout,
            design: design,
            personal: personal,
          ),
          Positioned(
            left: layout.contentLeft,
            top: layout.headlineTop,
            width: layout.contentWidth,
            height: headlineBottom - layout.headlineTop,
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: centered ? Alignment.center : Alignment.centerLeft,
              child: headline,
            ),
          ),
          ..._info(
            context,
            layout: layout,
            design: design,
            dates: shown.show(TicketField.datetime)
                ? (
                    formatEventDay(start),
                    '${formatEventTime(start)} – ${formatEventTime(end)}',
                  )
                : null,
            place: shown.show(TicketField.venue) && place.isNotEmpty
                ? place
                : null,
            category: category,
            entries: entries,
            personal: personal,
          ),
          ..._qrZone(layout: layout, design: design, category: category),
          if (!widget.background) ..._perTicket(context, layout, design),
        ],
      ),
    );
  }

  /// Logo et nom de la structure ; « Strictement personnel » à droite
  /// (sauf en portrait, où il rejoint les pastilles).
  List<Widget> _header(
    BuildContext context, {
    required InvitationLayout layout,
    required InvitationDesign design,
    required String? personal,
  }) {
    final art = widget.art;
    final shown = widget.shown;
    final official = design.id == 7;
    final showLogo =
        shown.show(TicketField.orgLogo) &&
        !(official && layout.format != TicketFormat.band);
    final showName = shown.show(TicketField.orgName);
    final name = Text(
      art.organizationName,
      key: const Key('artwork-org-name'),
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      textAlign: layout.format == TicketFormat.cardPortrait
          ? TextAlign.center
          : TextAlign.start,
      style: invitationTextStyle(
        InvitationFont.sansBold,
        switch (layout.format) {
          TicketFormat.band => 15,
          TicketFormat.cardLandscape => 19,
          TicketFormat.cardPortrait => 28,
        },
        design.ink,
      ),
    );
    final logo = _OrganizationMark(
      name: art.organizationName,
      logoUrl: art.organizationLogoUrl,
      accent: design.accent,
    );
    switch (layout.format) {
      case TicketFormat.cardPortrait:
        final nameTop = official ? 268.0 : (showLogo ? 188.0 : 120.0);
        return [
          if (showLogo)
            Positioned(
              left: 500,
              top: 96,
              width: 80,
              height: 80,
              child: FittedBox(child: logo),
            ),
          if (showName)
            Positioned(
              left: layout.contentLeft,
              top: nameTop,
              width: layout.contentWidth,
              child: name,
            ),
        ];
      case TicketFormat.band || TicketFormat.cardLandscape:
        final band = layout.format == TicketFormat.band;
        final top = switch ((band, official)) {
          (true, false) => 30.0,
          (true, true) => 48.0,
          (false, false) => 62.0,
          (false, true) => 96.0,
        };
        final height = band ? 34.0 : 44.0;
        return [
          Positioned(
            left: layout.contentLeft,
            top: top,
            width:
                (band ? layout.contentRight : TicketGeometry.width - 72) -
                layout.contentLeft,
            height: height,
            child: Row(
              children: [
                if (showLogo) ...[
                  SizedBox.square(
                    dimension: height,
                    child: FittedBox(child: logo),
                  ),
                  SizedBox(width: band ? 10 : 14),
                ],
                Expanded(child: showName ? name : const SizedBox.shrink()),
                if (personal != null)
                  _InvitePill(
                    key: const Key('artwork-personal'),
                    text: personal,
                    design: design,
                    scale: band ? 0.85 : 1,
                    spaced: true,
                  ),
              ],
            ),
          ),
        ];
    }
  }

  /// Date et heure, lieu, puis pastilles.
  List<Widget> _info(
    BuildContext context, {
    required InvitationLayout layout,
    required InvitationDesign design,
    required (String, String)? dates,
    required String? place,
    required String? category,
    required String? entries,
    required String? personal,
  }) {
    final l10n = context.l10n;
    final official = design.id == 7;
    final format = layout.format;
    final scale = _formatScale(format);
    final centered = format == TicketFormat.cardPortrait;
    if (format == TicketFormat.band) {
      if (dates == null && place == null && entries == null) return const [];
      return [
        Positioned(
          left: layout.contentLeft,
          top: layout.infoTop - 10,
          width: layout.contentWidth,
          height: 1.5,
          child: ColoredBox(color: design.muted.withValues(alpha: 0.35)),
        ),
        Positioned(
          left: layout.contentLeft,
          top: layout.infoTop,
          width: layout.contentWidth,
          height: 40,
          child: Row(
            children: [
              if (dates != null) ...[
                Flexible(
                  child: _InviteInfo(
                    key: const Key('artwork-date'),
                    icon: Icons.calendar_today_rounded,
                    text: '${dates.$1}, ${dates.$2}',
                    design: design,
                    size: 15,
                  ),
                ),
                const SizedBox(width: 22),
              ],
              if (place != null)
                Expanded(
                  child: _InviteInfo(
                    key: const Key('artwork-place'),
                    icon: Icons.place_rounded,
                    text: place,
                    design: design,
                    size: 15,
                  ),
                )
              else
                const Spacer(),
              if (entries != null)
                _InvitePill(
                  key: const Key('artwork-entries'),
                  text: entries,
                  design: design,
                  scale: 0.85,
                ),
            ],
          ),
        ),
      ];
    }
    final textSize = 19 * scale;
    Widget line(Key key, IconData icon, String label, String text) => official
        ? Text.rich(
            TextSpan(
              children: [
                TextSpan(
                  text: '$label ',
                  style: invitationTextStyle(
                    InvitationFont.sansBold,
                    textSize,
                    design.accent,
                  ),
                ),
                TextSpan(text: text),
              ],
            ),
            key: key,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textAlign: centered ? TextAlign.center : TextAlign.start,
            style: invitationTextStyle(
              InvitationFont.sans,
              textSize,
              design.ink,
            ),
          )
        : _InviteInfo(
            key: key,
            icon: icon,
            text: text,
            design: design,
            size: textSize,
          );
    final pills = [
      if (category != null && !centered)
        _InvitePill(
          key: const Key('artwork-category'),
          text: category,
          design: design,
          scale: scale,
          strong: true,
        ),
      if (entries != null)
        _InvitePill(
          key: const Key('artwork-entries'),
          text: entries,
          design: design,
          scale: scale,
        ),
      if (personal != null && centered)
        _InvitePill(
          key: const Key('artwork-personal'),
          text: personal,
          design: design,
          scale: scale,
          spaced: true,
        ),
    ];
    return [
      Positioned(
        left: layout.contentLeft,
        top: layout.infoTop,
        width: layout.contentWidth,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: centered
              ? CrossAxisAlignment.center
              : CrossAxisAlignment.start,
          children: [
            if (dates != null) ...[
              line(
                const Key('artwork-date'),
                Icons.calendar_today_rounded,
                l10n.invitationDateLabel,
                '${dates.$1}, ${dates.$2}',
              ),
              SizedBox(height: 8 * scale),
            ],
            if (place != null) ...[
              line(
                const Key('artwork-place'),
                Icons.place_rounded,
                l10n.invitationPlaceLabel,
                place,
              ),
              SizedBox(height: 8 * scale),
            ],
            if (pills.isNotEmpty) ...[
              SizedBox(height: 4 * scale),
              Wrap(
                alignment: centered
                    ? WrapAlignment.center
                    : WrapAlignment.start,
                spacing: 10 * scale,
                runSpacing: 8 * scale,
                children: pills,
              ),
            ],
          ],
        ),
      ),
    ];
  }

  /// Carte blanche du QR (cartes) ou talon (bande), catégorie et logo Tikéo.
  List<Widget> _qrZone({
    required InvitationLayout layout,
    required InvitationDesign design,
    required String? category,
  }) {
    final card = layout.qrCard;
    final frame = design.id == 3 ? design.accent : null;
    switch (layout.format) {
      case TicketFormat.band:
        return [
          Positioned(
            left: TicketGeometry.stubLeft,
            top: 0,
            width: TicketGeometry.stubWidth,
            height: TicketGeometry.builtinHeight,
            child: _InvitationStub(
              widget: widget,
              design: design,
              layout: layout,
              category: category,
            ),
          ),
        ];
      case TicketFormat.cardLandscape:
        return [
          Positioned.fromRect(
            rect: card,
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: _white,
                borderRadius: BorderRadius.circular(18),
                border: frame == null
                    ? null
                    : Border.all(color: frame, width: 3),
              ),
            ),
          ),
          Positioned(
            left: card.center.dx - 32,
            top: card.bottom - 36,
            width: 64,
            height: 26,
            child: const Image(image: ticketStubLogo, fit: BoxFit.contain),
          ),
        ];
      case TicketFormat.cardPortrait:
        final infoLeft = layout.number.rect.left;
        return [
          Positioned.fromRect(
            rect: card,
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: _white,
                borderRadius: BorderRadius.circular(22),
                border: frame == null
                    ? null
                    : Border.all(color: frame, width: 4),
              ),
            ),
          ),
          if (category != null)
            Positioned(
              left: infoLeft,
              top: 1262,
              width: layout.number.rect.width,
              child: Align(
                alignment: Alignment.centerLeft,
                child: _InvitePill(
                  key: const Key('artwork-category'),
                  text: category,
                  design: design,
                  scale: 1.4,
                  strong: true,
                ),
              ),
            ),
          Positioned(
            left: infoLeft,
            top: 1350,
            width: 132,
            height: 52,
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: _white,
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Padding(
                padding: EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                child: Image(image: ticketStubLogo, fit: BoxFit.contain),
              ),
            ),
          ),
        ];
    }
  }

  /// QR, numéro, référence et invité : propres à chaque invitation.
  List<Widget> _perTicket(
    BuildContext context,
    InvitationLayout layout,
    InvitationDesign design,
  ) {
    final l10n = context.l10n;
    final shown = widget.shown;
    final name = shown.show(TicketField.holder) ? widget.holderName : null;
    return [
      if (widget.token case final token?)
        Positioned(
          left: layout.qr.left,
          top: layout.qr.top,
          child: _Qr(token: token, side: layout.qr.width),
        ),
      if (widget.number case final number? when shown.show(TicketField.number))
        _slotText(
          layout.number,
          l10n.ticketNumber(formatTicketNumber(number)),
          key: const Key('artwork-number'),
        ),
      if (widget.reference case final reference?
          when shown.show(TicketField.reference))
        _slotText(
          layout.reference,
          reference,
          key: const Key('artwork-reference'),
        ),
      if (name != null && name.trim().isNotEmpty) ...[
        if (layout.guestPanel case final panel?)
          Positioned.fromRect(
            rect: panel,
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: _white.withValues(alpha: 0.10),
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: _white.withValues(alpha: 0.22)),
              ),
            ),
          ),
        _slotText(layout.guestLabel, l10n.invitationGuestLabel),
        _slotText(
          layout.guestName,
          name.trim(),
          key: const Key('artwork-holder'),
        ),
        if (layout.guestUnderline case final line?)
          Positioned.fromRect(
            rect: line,
            child: ColoredBox(color: design.guestUnderline!),
          ),
      ],
    ];
  }
}

/// Talon d'une invitation en bande : comme celui d'un ticket.
class _InvitationStub extends StatelessWidget {
  const new({
    required this.widget,
    required this.design,
    required this.layout,
    required this.category,
  });

  final TicketArtwork widget;
  final InvitationDesign design;
  final InvitationLayout layout;
  final String? category;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    const width = TicketGeometry.stubWidth;
    final dark = design.darkStub;
    final background = switch (design.id) {
      3 => const Color(0xFF17171A),
      _ when dark => const Color(0xFF022445),
      _ => _white,
    };
    final ink = dark ? _white : (design.dark ? _nuitInk : design.ink);
    final frame = layout.qrCard;
    return Stack(
      children: [
        Positioned.fill(child: ColoredBox(color: background)),
        Positioned.fill(child: CustomPaint(painter: _DashedEdgePainter())),
        if (widget.shown.show(TicketField.scanHere))
          Positioned(
            left: 0,
            top: 18,
            width: width,
            child: Column(
              key: const Key('artwork-scan-here'),
              children: [
                Text(
                  l10n.ticketScanHere,
                  style: TextStyle(
                    fontWeight: FontWeight.w800,
                    fontSize: 14,
                    color: ink,
                  ),
                ),
                Icon(
                  Icons.keyboard_double_arrow_down_rounded,
                  size: 26,
                  color: ink,
                ),
              ],
            ),
          ),
        Positioned(
          left: frame.left - TicketGeometry.stubLeft - 4,
          top: frame.top - 4,
          width: frame.width + 8,
          height: frame.height + 8,
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: _white,
              border: Border.all(color: design.accent, width: 4),
              borderRadius: BorderRadius.circular(16),
            ),
          ),
        ),
        if (category != null)
          Positioned(
            left: 20,
            top: 342,
            width: width - 40,
            child: Center(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: design.accent,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 5,
                  ),
                  child: Text(
                    category!,
                    key: const Key('artwork-category'),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontWeight: FontWeight.w800,
                      fontSize: 14,
                      letterSpacing: 1,
                      color: design.accent.computeLuminance() > 0.45
                          ? const Color(0xFF111111)
                          : _white,
                    ),
                  ),
                ),
              ),
            ),
          ),
        Positioned(
          left: (width - 78) / 2,
          top: 394,
          width: 78,
          height: 34,
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: _white,
              borderRadius: BorderRadius.circular(8),
            ),
            child: const Padding(
              padding: EdgeInsets.symmetric(horizontal: 4, vertical: 3),
              child: Image(image: ticketStubLogo, fit: BoxFit.contain),
            ),
          ),
        ),
      ],
    );
  }
}

/// Mention « INVITATION » dans le style du modèle.
class _InvitationMention extends StatelessWidget {
  const new({required this.design, required this.scale});

  final InvitationDesign design;
  final double scale;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final caps = l10n.ticketInvitation.toUpperCase();
    const key = Key('artwork-invitation');
    TextStyle style(
      InvitationFont font,
      double size,
      Color color, [
      double spacing = 0,
    ]) => invitationTextStyle(
      font,
      size * scale,
      color,
      letterSpacing: spacing * scale,
      height: 1,
    );
    Widget tag(Color background, Color color, {double radius = 30}) =>
        DecoratedBox(
          key: key,
          decoration: BoxDecoration(
            color: background,
            borderRadius: BorderRadius.circular(radius * scale),
          ),
          child: Padding(
            padding: EdgeInsets.symmetric(
              horizontal: 14 * scale,
              vertical: 7 * scale,
            ),
            child: Text(
              caps,
              style: style(InvitationFont.sansBold, 15, color, 4),
            ),
          ),
        );
    return switch (design.id) {
      2 => tag(design.accent, const Color(0xFF022445)),
      4 => Text(
        caps,
        key: key,
        style: style(InvitationFont.condensed, 40, design.accent, 3),
      ),
      5 => Text(
        l10n.ticketInvitation,
        key: key,
        style: style(InvitationFont.script, 50, design.accent),
      ),
      6 => Text(
        caps,
        key: key,
        style: style(InvitationFont.condensed, 84, design.accent, 2),
      ),
      8 => tag(design.accent, _white, radius: 4),
      _ => Row(
        key: key,
        mainAxisSize: MainAxisSize.min,
        children: [
          _Diamond(color: design.accent, side: 7 * scale),
          SizedBox(width: 12 * scale),
          Text(caps, style: style(InvitationFont.serif, 21, design.accent, 9)),
          SizedBox(width: 3 * scale),
          _Diamond(color: design.accent, side: 7 * scale),
        ],
      ),
    };
  }
}

class _Diamond extends StatelessWidget {
  const new({required this.color, required this.side});

  final Color color;
  final double side;

  @override
  Widget build(BuildContext context) => Transform.rotate(
    angle: 0.785398,
    child: SizedBox.square(
      dimension: side,
      child: ColoredBox(color: color),
    ),
  );
}

/// Pastille d'une invitation : catégorie, nombre d'entrées, « Strictement
/// personnel ».
class _InvitePill extends StatelessWidget {
  const new({
    required this.text,
    required this.design,
    this.scale = 1,
    this.spaced = false,
    this.strong = false,
    super.key,
  });

  final String text;
  final InvitationDesign design;
  final double scale;
  final bool spaced;

  /// Fond plein (catégorie).
  final bool strong;

  @override
  Widget build(BuildContext context) {
    final dark = design.dark;
    final Color background;
    final Color color;
    final Color? border;
    if (strong) {
      background = design.accent;
      color = design.accent.computeLuminance() > 0.45
          ? const Color(0xFF111111)
          : _white;
      border = null;
    } else if (dark) {
      background = const Color(0x66000000);
      color = _white;
      border = _white.withValues(alpha: 0.35);
    } else {
      background = design.background;
      color = design.ink;
      border = design.accent.withValues(alpha: 0.7);
    }
    return DecoratedBox(
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(8 * scale),
        border: border == null
            ? null
            : Border.all(color: border, width: 1.5 * scale),
      ),
      child: Padding(
        padding: EdgeInsets.symmetric(
          horizontal: 11 * scale,
          vertical: 4 * scale,
        ),
        child: Text(
          text,
          maxLines: 1,
          style: invitationTextStyle(
            InvitationFont.sansBold,
            (spaced ? 12 : 14) * scale,
            color,
            letterSpacing: (spaced ? 1.5 : 0.5) * scale,
          ),
        ),
      ),
    );
  }
}

class _InviteInfo extends StatelessWidget {
  const new({
    required this.icon,
    required this.text,
    required this.design,
    required this.size,
    super.key,
  });

  final IconData icon;
  final String text;
  final InvitationDesign design;
  final double size;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      Icon(icon, size: size * 1.2, color: design.accent),
      SizedBox(width: size * 0.45),
      Flexible(
        child: Text(
          text,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: invitationTextStyle(
            InvitationFont.sansBold,
            size,
            design.ink,
          ).copyWith(fontFeatures: const [FontFeature.tabularFigures()]),
        ),
      ),
    ],
  );
}

/// Bandeau bleu « CARTON D'INVITATION » et filet jaune (Officiel).
class _OfficialBand extends StatelessWidget {
  const new({required this.format, required this.mention, this.left});

  final TicketFormat format;
  final String? mention;

  /// Début du texte ; `null` : centré.
  final double? left;

  static double heightOf(TicketFormat format) => switch (format) {
    TicketFormat.band => 38,
    TicketFormat.cardLandscape => 76,
    TicketFormat.cardPortrait => 112,
  };

  @override
  Widget build(BuildContext context) {
    final height = heightOf(format);
    final width = format == TicketFormat.band
        ? TicketGeometry.stubLeft
        : TicketGeometry.width;
    final scale = _formatScale(format);
    final text = mention == null
        ? null
        : Text(
            mention!,
            key: const Key('artwork-invitation'),
            maxLines: 1,
            style: invitationTextStyle(
              InvitationFont.sansBold,
              19 * scale,
              _white,
              letterSpacing: 5 * scale,
            ),
          );
    return Positioned(
      left: 0,
      top: 0,
      width: width,
      height: height + 6 * scale,
      child: Column(
        children: [
          SizedBox(
            height: height,
            child: ColoredBox(
              color: const Color(0xFF1F4FB8),
              child: text == null
                  ? const SizedBox.expand()
                  : left == null
                  ? Center(child: text)
                  : Padding(
                      padding: EdgeInsets.only(left: left!),
                      child: Align(
                        alignment: Alignment.centerLeft,
                        child: text,
                      ),
                    ),
            ),
          ),
          SizedBox(
            height: 6 * scale,
            width: width,
            child: const ColoredBox(color: Color(0xFFF2C230)),
          ),
        ],
      ),
    );
  }
}

/// Sceau rond de la structure (Officiel) : logo ou initiales dans un
/// double cercle.
class _OfficialSeal extends StatelessWidget {
  const new({required this.art, required this.design, required this.rect});

  final TicketArt art;
  final InvitationDesign design;
  final Rect rect;

  @override
  Widget build(BuildContext context) {
    final side = rect.width;
    return Positioned.fromRect(
      rect: rect,
      child: DecoratedBox(
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: _white,
          border: Border.all(color: design.accent, width: side * 0.03),
        ),
        child: Padding(
          padding: EdgeInsets.all(side * 0.07),
          child: DecoratedBox(
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(
                color: design.accent.withValues(alpha: 0.6),
                width: side * 0.012,
              ),
            ),
            child: Padding(
              padding: EdgeInsets.all(side * 0.06),
              child: FittedBox(
                child: _OrganizationMark(
                  key: const Key('artwork-seal'),
                  name: art.organizationName,
                  logoUrl: art.organizationLogoUrl,
                  accent: design.accent,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Fond d'un modèle d'invitation : couleurs, motifs et, pour « Photo »,
/// l'affiche de l'événement sous un voile Nuit.
class _InvitationBackdrop extends StatelessWidget {
  const new({
    required this.design,
    required this.format,
    required this.coverUrl,
  });

  final InvitationDesign design;
  final TicketFormat format;
  final String? coverUrl;

  @override
  Widget build(BuildContext context) {
    final painter = CustomPaint(
      painter: _InvitationDecorPainter(design: design, format: format),
    );
    if (design.id != 8) return painter;
    const nuit = Color(0xFF022445);
    final portrait = format == TicketFormat.cardPortrait;
    return Stack(
      fit: StackFit.expand,
      children: [
        painter,
        if (coverUrl case final url?)
          Image(
            key: const Key('artwork-cover'),
            image: networkImage(url),
            fit: BoxFit.cover,
            errorBuilder: (_, _, _) => const SizedBox.shrink(),
          ),
        DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: portrait ? Alignment.topCenter : Alignment.centerLeft,
              end: portrait ? Alignment.bottomCenter : Alignment.centerRight,
              colors: portrait
                  ? [
                      nuit.withValues(alpha: 0.55),
                      nuit.withValues(alpha: 0.78),
                      nuit.withValues(alpha: 0.96),
                    ]
                  : [
                      nuit.withValues(alpha: 0.95),
                      nuit.withValues(alpha: 0.82),
                      nuit.withValues(alpha: 0.35),
                      nuit.withValues(alpha: 0.15),
                    ],
              stops: portrait ? const [0, 0.5, 1] : const [0, 0.45, 0.75, 1],
            ),
          ),
        ),
      ],
    );
  }
}

/// Motifs des modèles d'invitation (cadres, étoiles, tissage, fleurs…).
class _InvitationDecorPainter extends CustomPainter {
  new({required this.design, required this.format});

  final InvitationDesign design;
  final TicketFormat format;

  bool get _band => format == TicketFormat.band;
  bool get _portrait => format == TicketFormat.cardPortrait;

  /// Partie décorée : toute la carte, ou la partie gauche d'une bande.
  Rect _area(Size size) => _band
      ? Rect.fromLTWH(0, 0, TicketGeometry.stubLeft, size.height)
      : Offset.zero & size;

  @override
  void paint(Canvas canvas, Size size) {
    final area = _area(size);
    canvas.drawRect(Offset.zero & size, Paint()..color = design.background);
    switch (design.id) {
      case 1:
        _elegance(canvas, area);
      case 2:
        _starryNight(canvas, area);
      case 3:
        _gala(canvas, area);
      case 4:
        _faso(canvas, area);
      case 5:
        _floral(canvas, area);
      case 6:
        _modern(canvas, size, area);
      case 7:
        _official(canvas, area);
      default:
        break;
    }
  }

  /// Double filet or, losanges aux coins.
  void _elegance(Canvas canvas, Rect area) {
    final inset = _band ? 12.0 : (_portrait ? 40.0 : 28.0);
    final gap = _band ? 8.0 : 12.0;
    final gold = Paint()
      ..color = design.accent
      ..style = PaintingStyle.stroke;
    canvas
      ..drawRect(area.deflate(inset), gold..strokeWidth = _band ? 2 : 3)
      ..drawRect(area.deflate(inset + gap), gold..strokeWidth = 1.2);
    final corners = area.deflate(inset + gap / 2);
    final fill = Paint()..color = design.accent;
    final side = _band ? 9.0 : 14.0;
    for (final c in [
      corners.topLeft,
      corners.topRight,
      corners.bottomLeft,
      corners.bottomRight,
    ]) {
      canvas
        ..save()
        ..translate(c.dx, c.dy)
        ..rotate(0.785398)
        ..drawRect(
          Rect.fromCenter(center: Offset.zero, width: side, height: side),
          fill,
        )
        ..restore();
    }
  }

  /// Dégradé radial Nuit, étoiles, liseré Menthe à gauche.
  void _starryNight(Canvas canvas, Rect area) {
    canvas.drawRect(
      area,
      Paint()
        ..shader = const RadialGradient(
          center: Alignment(-0.4, -0.6),
          radius: 1.2,
          colors: [Color(0xFF0E4A86), Color(0xFF022445)],
        ).createShader(area),
    );
    var seed = 7;
    double next() {
      seed = (seed * 1103515245 + 12345) & 0x7fffffff;
      return seed / 0x7fffffff;
    }

    final count = (area.width * area.height / 9000).round();
    final star = Paint();
    for (var i = 0; i < count; i++) {
      final x = area.left + next() * area.width;
      final y = area.top + next() * area.height;
      final r = 0.8 + next() * 1.8;
      star.color = _white.withValues(alpha: 0.25 + next() * 0.6);
      canvas.drawCircle(Offset(x, y), r, star);
    }
    canvas.drawRect(
      Rect.fromLTWH(area.left, area.top, _band ? 8 : 12, area.height),
      Paint()..color = design.accent,
    );
  }

  /// Éventail art déco, cadre or avec équerres.
  void _gala(Canvas canvas, Rect area) {
    final gold = design.accent;
    final center = Offset(area.center.dx, area.top);
    final radius = area.width * (_portrait ? 0.46 : 0.34);
    final fan = Paint()
      ..color = gold.withValues(alpha: 0.16)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;
    for (var a = 0; a <= 18; a++) {
      final angle = a * 3.14159 / 18;
      canvas.drawLine(
        center,
        center + Offset(radius * math.cos(angle), radius * math.sin(angle)),
        fan,
      );
    }
    for (final f in const [0.45, 0.7, 1.0]) {
      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius * f),
        0,
        3.14159,
        false,
        fan,
      );
    }
    final inset = _band ? 12.0 : (_portrait ? 36.0 : 24.0);
    final frame = area.deflate(inset);
    canvas.drawRect(
      frame,
      Paint()
        ..color = gold.withValues(alpha: 0.8)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5,
    );
    final bracket = Paint()
      ..color = gold
      ..style = PaintingStyle.stroke
      ..strokeWidth = _band ? 3 : 5;
    final arm = _band ? 26.0 : 46.0;
    final outer = area.deflate(inset - (_band ? 5 : 8));
    for (final (corner, dx, dy) in [
      (outer.topLeft, 1.0, 1.0),
      (outer.topRight, -1.0, 1.0),
      (outer.bottomLeft, 1.0, -1.0),
      (outer.bottomRight, -1.0, -1.0),
    ]) {
      canvas
        ..drawLine(corner, corner + Offset(arm * dx, 0), bracket)
        ..drawLine(corner, corner + Offset(0, arm * dy), bracket);
    }
  }

  /// Bande tissée verticale à gauche (Faso Dan Fani).
  void _faso(Canvas canvas, Rect area) {
    final width = _band ? 30.0 : (_portrait ? 76.0 : 58.0);
    final band = Rect.fromLTWH(area.left, area.top, width, area.height);
    canvas.drawRect(band, Paint()..color = const Color(0xFFEFE6D2));
    const stripes = [
      (Color(0xFF1A1A1A), 0.12),
      (Color(0xFFEFE6D2), 0.05),
      (Color(0xFFC0392B), 0.16),
      (Color(0xFFEFE6D2), 0.05),
      (Color(0xFF1E7D4F), 0.12),
      (Color(0xFFEFE6D2), 0.05),
      (Color(0xFFE8B51F), 0.16),
      (Color(0xFFEFE6D2), 0.05),
      (Color(0xFFC0392B), 0.08),
      (Color(0xFF1A1A1A), 0.16),
    ];
    var x = band.left;
    for (final (color, share) in stripes) {
      final w = share * width;
      canvas.drawRect(
        Rect.fromLTWH(x, band.top, w, band.height),
        Paint()..color = color,
      );
      x += w;
    }
    final weave = Paint()
      ..color = const Color(0x33000000)
      ..strokeWidth = 1.5;
    final step = _band ? 8.0 : 14.0;
    for (var y = band.top + step / 2; y < band.bottom; y += step) {
      canvas.drawLine(Offset(band.left, y), Offset(band.right, y), weave);
    }
    canvas.drawRect(
      Rect.fromLTWH(band.right, band.top, _band ? 2 : 4, band.height),
      Paint()..color = const Color(0xFFC0392B),
    );
  }

  /// Formes rondes rose poudré et vert d'eau, feuillages.
  void _floral(Canvas canvas, Rect area) {
    final w = area.width;
    final h = area.height;
    final rose = Paint()..color = const Color(0x8CF3C9CF);
    final water = Paint()..color = const Color(0x99C9E7DC);
    canvas
      ..drawCircle(Offset(area.right - w * 0.06, h * 0.06), w * 0.17, rose)
      ..drawCircle(Offset(area.left + w * 0.04, h * 0.96), w * 0.14, water)
      ..drawCircle(Offset(area.left + w * 0.02, h * 0.1), w * 0.06, rose)
      ..drawCircle(Offset(area.right - w * 0.2, h * 0.02), w * 0.05, water);
    final leaf = Paint()..color = const Color(0xB37FB59F);
    final stem = Paint()
      ..color = const Color(0xB37FB59F)
      ..style = PaintingStyle.stroke
      ..strokeWidth = _band ? 1.5 : 2.5;
    void branch(Offset from, double angle, double length) {
      final direction = Offset(math.cos(angle), math.sin(angle));
      canvas.drawLine(from, from + direction * length, stem);
      for (var i = 1; i <= 4; i++) {
        final at = from + direction * (length * i / 5);
        for (final side in const [-1, 1]) {
          canvas
            ..save()
            ..translate(at.dx, at.dy)
            ..rotate(angle + side * 0.7)
            ..drawOval(
              Rect.fromLTWH(0, -length * 0.035, length * 0.16, length * 0.07),
              leaf,
            )
            ..restore();
        }
      }
    }

    final unit = _band ? 0.55 : (_portrait ? 1.4 : 1.0);
    branch(Offset(area.right - 20 * unit, 120 * unit), 2.5, 180 * unit);
    branch(Offset(area.left + 14 * unit, h - 22 * unit), -0.12, 200 * unit);
  }

  /// Colonne Nuit (QR), filet et cercle Menthe.
  void _modern(Canvas canvas, Size size, Rect area) {
    final nuit = Paint()..color = const Color(0xFF022445);
    final menthe = Paint()
      ..color = design.accent
      ..style = PaintingStyle.stroke
      ..strokeWidth = _band ? 6 : 12;
    switch (format) {
      case TicketFormat.band:
        canvas.drawLine(
          const Offset(30, 34),
          Offset(30, size.height - 34),
          Paint()
            ..color = design.accent
            ..strokeWidth = 4,
        );
      case TicketFormat.cardLandscape:
        canvas
          ..drawRect(Rect.fromLTWH(756, 0, size.width - 756, size.height), nuit)
          ..drawLine(
            const Offset(70, 62),
            Offset(70, size.height - 140),
            Paint()
              ..color = design.accent
              ..strokeWidth = 5,
          )
          ..drawCircle(Offset(0, size.height), 92, menthe);
      case TicketFormat.cardPortrait:
        canvas
          ..drawRect(
            Rect.fromLTWH(0, 1084, size.width, size.height - 1084),
            nuit,
          )
          ..drawLine(
            const Offset(380, 236),
            const Offset(700, 236),
            Paint()
              ..color = design.accent
              ..strokeWidth = 6,
          )
          ..drawCircle(Offset.zero, 150, menthe);
    }
  }

  /// Guilloches légères.
  void _official(Canvas canvas, Rect area) {
    final line = Paint()
      ..color = design.accent.withValues(alpha: 0.07)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2;
    final amplitude = _band ? 10.0 : 18.0;
    final wave = _band ? 34.0 : 60.0;
    final step = _band ? 14.0 : 22.0;
    for (var y0 = area.top; y0 < area.bottom + amplitude; y0 += step) {
      final path = Path()..moveTo(area.left, y0);
      for (var x = area.left; x <= area.right; x += 6) {
        path.lineTo(x, y0 + amplitude * math.sin(x / wave + y0 / 40));
      }
      canvas.drawPath(path, line);
    }
  }

  @override
  bool shouldRepaint(covariant _InvitationDecorPainter old) =>
      old.design.id != design.id || old.format != format;
}
