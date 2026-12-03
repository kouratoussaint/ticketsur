part of 'badge_artwork.dart';

// ---------------------------------------------------------------------------
// A6 vertical : un gabarit par design (section 5 de la spécification).
// ---------------------------------------------------------------------------

Widget _a6(_Ctx c) => switch (c.design) {
  2 => _d2(c),
  3 => _d3(c),
  4 => _d4(c),
  5 => _d5(c),
  6 => _d6(c),
  7 => _d7(c),
  8 => _d8(c),
  9 => _d9(c),
  10 => _d10(c),
  11 => _d11(c),
  12 => _d12(c),
  13 => _d13(c),
  _ => _d1(c),
};

/// Bloc central qui rétrécit au besoin (nom très long, toutes les
/// informations affichées) : jamais de débordement, jamais de trou.
Widget _fit(
  double width,
  List<Widget> children, {
  CrossAxisAlignment cross = CrossAxisAlignment.center,
  Alignment alignment = Alignment.center,
}) => Expanded(
  child: FittedBox(
    fit: BoxFit.scaleDown,
    alignment: alignment,
    child: SizedBox(
      width: width,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: cross,
        children: children,
      ),
    ),
  ),
);

/// Ligne du bas : validité, numéro, mention à gauche ; QR à droite.
Widget _bottomRow(
  _Ctx c,
  double qr, {
  Color info = _muted,
  List<Widget> leading = const [],
}) => Row(
  crossAxisAlignment: CrossAxisAlignment.end,
  children: [
    Expanded(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ...leading,
          if (leading.isNotEmpty) SizedBox(height: c.mm(2)),
          ...c.infoTexts(13, color: info),
        ],
      ),
    ),
    SizedBox(width: c.mm(3)),
    c.qr(qr),
  ],
);

Widget _sealFallback(_Ctx c, {required double top, double right = 6}) =>
    !c.hasPhoto && c.hasSeal
    ? Positioned(top: c.mm(top), right: c.mm(right), child: c.seal(c.mm(12)))
    : const SizedBox.shrink();

double _qrA6(_Ctx c) => c.mm(36);

// 01 — Classique Nuit -----------------------------------------------------
Widget _d1(_Ctx c) {
  final inner = c.w - c.mm(12);
  return ColoredBox(
    color: _white,
    child: Stack(
      children: [
        Column(
          children: [
            SizedBox(
              height: c.mm(28),
              child: ColoredBox(
                color: _night,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    const CustomPaint(
                      painter: _GuillochePainter(color: Color(0x30FFFFFF)),
                    ),
                    Padding(
                      padding: EdgeInsets.fromLTRB(
                        c.mm(6),
                        c.mm(9),
                        c.mm(6),
                        c.mm(2),
                      ),
                      child: _headerRow(
                        c,
                        color: _white,
                        line: const Color(0xD9FFFFFF),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            SizedBox(height: c.mm(5)),
            _fit(inner, [
              if (c.hasPhoto) ...[
                c.photoWithSeal(c.mm(30), c.mm(40), border: c.color),
                SizedBox(height: c.mm(3.5)),
              ],
              c.name(30),
              SizedBox(height: c.mm(1)),
              ...c.jobLines(15),
            ]),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: c.mm(6)),
              child: _bottomRow(c, _qrA6(c)),
            ),
            SizedBox(height: c.mm(3)),
            c.band(c.mm(11)),
          ],
        ),
        c.slot(color: const Color(0x99FFFFFF)),
        _sealFallback(c, top: 31),
      ],
    ),
  );
}

/// Logo de la structure et événement, côte à côte.
Widget _headerRow(
  _Ctx c, {
  required Color color,
  Color? line,
  double size = 17,
  String family = 'Nunito',
  bool upper = false,
}) => Row(
  children: [
    if (c.hasLogo) ...[c.logo(c.mm(12)), SizedBox(width: c.mm(3))],
    Expanded(
      child: c.eventBlock(
        color: color,
        lineColor: line,
        titleSize: size,
        family: family,
        upper: upper,
        align: c.hasLogo ? TextAlign.start : TextAlign.center,
        cross: c.hasLogo ? CrossAxisAlignment.start : CrossAxisAlignment.center,
      ),
    ),
  ],
);

// 02 — Bandeau latéral ----------------------------------------------------
Widget _d2(_Ctx c) {
  final side = c.mm(22);
  final inner = c.w - side - c.mm(10);
  return ColoredBox(
    color: _white,
    child: Stack(
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SizedBox(
              width: side,
              child: ColoredBox(
                color: c.color,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    CustomPaint(
                      painter: _StripesPainter(
                        color: c.onColor.withValues(alpha: 0.14),
                        spacing: c.mm(3.5),
                      ),
                    ),
                    Column(
                      children: [
                        SizedBox(height: c.mm(12)),
                        Icon(
                          badgeCategoryIcon(c.data.category),
                          color: c.onColor,
                          size: c.mm(9),
                        ),
                        Expanded(
                          child: RotatedBox(
                            quarterTurns: 3,
                            child: Center(
                              child: Padding(
                                padding: EdgeInsets.symmetric(
                                  horizontal: c.mm(4),
                                ),
                                child: Text(
                                  c.categoryName ?? '',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontFamily: 'Nunito',
                                    fontWeight: FontWeight.w900,
                                    fontSize: 34,
                                    letterSpacing: 4,
                                    color: c.onColor,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            Expanded(
              child: Padding(
                padding: EdgeInsets.fromLTRB(
                  c.mm(5),
                  c.mm(11),
                  c.mm(5),
                  c.mm(6),
                ),
                child: Column(
                  children: [
                    _headerRow(c, color: _night, line: _muted, size: 15),
                    SizedBox(height: c.mm(5)),
                    _fit(inner, [
                      if (c.hasPhoto) ...[
                        c.photoWithSeal(c.mm(30), c.mm(40), border: c.color),
                        SizedBox(height: c.mm(4)),
                      ],
                      c.name(27),
                      SizedBox(height: c.mm(1)),
                      ...c.jobLines(14),
                    ]),
                    _bottomRow(c, c.mm(34)),
                  ],
                ),
              ),
            ),
          ],
        ),
        c.slot(),
        _sealFallback(c, top: 28),
      ],
    ),
  );
}

// 03 — Plein cadre couleur ------------------------------------------------
Widget _d3(_Ctx c) {
  final inner = c.w - c.mm(22);
  return ColoredBox(
    color: c.color,
    child: Stack(
      children: [
        Positioned.fill(
          child: CustomPaint(
            painter: _DotsPainter(
              color: c.onColor.withValues(alpha: 0.18),
              spacing: c.mm(3),
              radius: c.mm(0.45),
            ),
          ),
        ),
        Column(
          children: [
            SizedBox(height: c.mm(11)),
            Expanded(
              child: Container(
                margin: EdgeInsets.symmetric(horizontal: c.mm(6)),
                padding: EdgeInsets.fromLTRB(
                  c.mm(5),
                  c.mm(5),
                  c.mm(5),
                  c.mm(5),
                ),
                decoration: BoxDecoration(
                  color: _white,
                  borderRadius: BorderRadius.circular(c.mm(4)),
                ),
                child: Column(
                  children: [
                    _headerRow(c, color: _night, line: _muted, size: 14),
                    SizedBox(height: c.mm(4)),
                    _fit(inner, [
                      if (c.hasPhoto) ...[
                        c.photoWithSeal(c.mm(28), c.mm(37.3), border: c.color),
                        SizedBox(height: c.mm(3)),
                      ],
                      c.name(28),
                      SizedBox(height: c.mm(1)),
                      ...c.jobLines(14),
                    ]),
                    _bottomRow(c, c.mm(34)),
                  ],
                ),
              ),
            ),
            SizedBox(
              height: c.mm(17),
              child: Center(
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      badgeCategoryIcon(c.data.category),
                      color: c.onColor,
                      size: 30,
                    ),
                    SizedBox(width: c.mm(2)),
                    Flexible(
                      child: Text(
                        c.categoryName ?? '',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontFamily: 'Nunito',
                          fontWeight: FontWeight.w900,
                          fontSize: 32,
                          letterSpacing: 3,
                          color: c.onColor,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
        c.slot(color: c.onColor.withValues(alpha: 0.6)),
        _sealFallback(c, top: 13, right: 9),
      ],
    ),
  );
}

// 04 — Photo en grand -----------------------------------------------------
Widget _d4(_Ctx c) {
  final top = c.hasPhoto ? c.mm(62) : c.mm(30);
  return ColoredBox(
    color: _white,
    child: Stack(
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SizedBox(
              height: top,
              child: ColoredBox(
                color: _night,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    CustomPaint(
                      painter: _GuillochePainter(
                        color: c.color.withValues(alpha: 0.55),
                        lines: 9,
                      ),
                    ),
                    if (c.hasPhoto && c.data.photo == null)
                      Center(child: c.photo(c.mm(38), c.mm(50.6)))
                    else if (c.hasPhoto)
                      Image(
                        key: const Key('badge-art-photo'),
                        image: c.data.photo!,
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stack) =>
                            const SizedBox.expand(),
                      )
                    else
                      Padding(
                        padding: EdgeInsets.fromLTRB(
                          c.mm(6),
                          c.mm(10),
                          c.mm(6),
                          c.mm(3),
                        ),
                        child: _headerRow(
                          c,
                          color: _white,
                          line: const Color(0xD9FFFFFF),
                        ),
                      ),
                  ],
                ),
              ),
            ),
            Container(height: c.mm(3), color: c.color),
            Expanded(
              child: Padding(
                padding: EdgeInsets.fromLTRB(
                  c.mm(6),
                  c.mm(5),
                  c.mm(6),
                  c.mm(4),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Expanded(
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: Alignment.topLeft,
                        child: SizedBox(
                          width: c.w - c.mm(12) - c.mm(37),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              c.name(28, align: TextAlign.start),
                              SizedBox(height: c.mm(1)),
                              ...c.jobLines(14, align: TextAlign.start),
                              if (c.hasPhoto) ...[
                                SizedBox(height: c.mm(3)),
                                c.eventBlock(
                                  color: _night,
                                  lineColor: _muted,
                                  titleSize: 13,
                                  align: TextAlign.start,
                                  cross: CrossAxisAlignment.start,
                                ),
                              ],
                              SizedBox(height: c.mm(2)),
                              ...c.infoTexts(12),
                            ],
                          ),
                        ),
                      ),
                    ),
                    SizedBox(width: c.mm(3)),
                    c.qr(c.mm(34)),
                  ],
                ),
              ),
            ),
            c.band(c.mm(10)),
          ],
        ),
        c.slot(color: const Color(0xB3FFFFFF)),
        if (c.hasSeal)
          Positioned(
            right: c.mm(6),
            top: top - c.mm(6),
            child: c.seal(c.mm(12)),
          ),
      ],
    ),
  );
}

// 05 — Minimal ------------------------------------------------------------
Widget _d5(_Ctx c) {
  final accent = _contrast(c.color, _white) >= 4.5 ? c.color : _night;
  return ColoredBox(
    color: _white,
    child: Stack(
      children: [
        Positioned.fill(
          child: CustomPaint(
            painter: _FramePainter(
              color: c.color,
              inset: c.mm(2.5),
              stroke: c.mm(1.2),
              corners: c.mm(5),
            ),
          ),
        ),
        Padding(
          padding: EdgeInsets.fromLTRB(c.mm(8), c.mm(12), c.mm(8), c.mm(7)),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _fit(
                c.w - c.mm(16),
                [
                  c.name(40, align: TextAlign.start),
                  SizedBox(height: c.mm(1.5)),
                  ...c.jobLines(15, align: TextAlign.start),
                  if (c.categoryName case final category?) ...[
                    SizedBox(height: c.mm(2)),
                    Text(
                      category,
                      style: TextStyle(
                        fontFamily: 'Nunito',
                        fontWeight: FontWeight.w900,
                        fontSize: 16,
                        letterSpacing: 2,
                        color: accent,
                      ),
                    ),
                  ],
                ],
                cross: CrossAxisAlignment.start,
                alignment: Alignment.topLeft,
              ),
              Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  if (c.hasPhoto) c.photo(c.mm(30), c.mm(40)),
                  const Spacer(),
                  c.qr(_qrA6(c)),
                ],
              ),
              SizedBox(height: c.mm(3)),
              ...c.infoTexts(12),
              SizedBox(height: c.mm(3)),
              Container(height: c.mm(0.4), color: const Color(0xFFD5DCE5)),
              SizedBox(height: c.mm(2.5)),
              _headerRow(c, color: _night, line: _muted, size: 13),
            ],
          ),
        ),
        c.slot(),
      ],
    ),
  );
}

// 06 — Festival -----------------------------------------------------------
Widget _d6(_Ctx c) {
  final photo = c.mm(34);
  final header = c.mm(c.hasPhoto ? 46 : 40);
  return ColoredBox(
    color: _white,
    child: Stack(
      children: [
        Positioned.fill(
          child: CustomPaint(
            painter: _ConfettiPainter(
              colors: [c.color, _mint, _spark, _gold],
              unit: c.mm(1),
              top: header,
            ),
          ),
        ),
        Column(
          children: [
            SizedBox(
              height: header + (c.hasPhoto ? photo * 0.55 : 0),
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  SizedBox(
                    height: header,
                    width: c.w,
                    child: ColoredBox(
                      color: c.color,
                      child: Stack(
                        fit: StackFit.expand,
                        children: [
                          CustomPaint(
                            painter: _FestivalPainter(
                              colors: [_mint, _spark, _gold],
                              unit: c.mm(1),
                            ),
                          ),
                          Padding(
                            padding: EdgeInsets.fromLTRB(
                              c.mm(7),
                              c.mm(9),
                              c.mm(7),
                              c.hasPhoto ? photo * 0.45 + c.mm(3) : c.mm(9),
                            ),
                            child: Align(
                              alignment: Alignment.topCenter,
                              child: _headerRow(c, color: c.onColor, size: 17),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  if (c.hasPhoto)
                    Positioned(
                      top: header - photo * 0.45,
                      left: (c.w - photo) / 2,
                      child: c.photoWithSeal(
                        photo,
                        photo,
                        shape: _PhotoShape.circle,
                        border: _white,
                        borderMm: 1.4,
                      ),
                    ),
                ],
              ),
            ),
            SizedBox(height: c.mm(4)),
            _fit(c.w - c.mm(14), [
              c.name(30),
              SizedBox(height: c.mm(1)),
              ...c.jobLines(15),
            ]),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: c.mm(7)),
              child: _bottomRow(
                c,
                c.mm(34),
                leading: [Transform.rotate(angle: -0.09, child: c.pill(17))],
              ),
            ),
            SizedBox(height: c.mm(5)),
            Container(height: c.mm(4), color: c.color),
          ],
        ),
        c.slot(color: c.onColor.withValues(alpha: 0.6)),
        _sealFallback(c, top: 48),
      ],
    ),
  );
}

// 07 — Conférence ---------------------------------------------------------
Widget _d7(_Ctx c) {
  Widget cell(String label, String? value, Color valueColor) => Expanded(
    child: Container(
      padding: EdgeInsets.all(c.mm(2)),
      decoration: BoxDecoration(
        color: _white,
        border: Border.all(color: const Color(0xFFD5DCE5), width: c.mm(0.3)),
        borderRadius: BorderRadius.circular(c.mm(1.5)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w800,
              letterSpacing: 1.5,
              color: _muted,
            ),
          ),
          Text(
            value ?? '—',
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontFamily: 'Nunito',
              fontSize: 15,
              fontWeight: FontWeight.w900,
              color: valueColor,
            ),
          ),
        ],
      ),
    ),
  );
  final accent = _contrast(c.color, _white) >= 4.5 ? c.color : _night;
  return ColoredBox(
    color: const Color(0xFFF7F9FB),
    child: Stack(
      children: [
        Positioned.fill(
          child: CustomPaint(
            painter: _FineLinesPainter(
              color: const Color(0x0F022445),
              spacing: c.mm(1.6),
            ),
          ),
        ),
        Positioned(
          right: -c.mm(8),
          top: c.mm(36),
          child: Icon(
            badgeCategoryIcon(c.data.category),
            size: c.mm(56),
            color: c.color.withValues(alpha: 0.08),
          ),
        ),
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(height: c.mm(4), color: c.color),
            Padding(
              padding: EdgeInsets.fromLTRB(c.mm(6), c.mm(9), c.mm(6), 0),
              child: _headerRow(c, color: _night, line: _muted, size: 16),
            ),
            SizedBox(height: c.mm(4)),
            _fit(c.w - c.mm(12), [
              Container(
                padding: EdgeInsets.all(c.mm(3)),
                decoration: BoxDecoration(
                  color: _white,
                  borderRadius: BorderRadius.circular(c.mm(2)),
                  border: Border(
                    left: BorderSide(color: c.color, width: c.mm(1.5)),
                  ),
                ),
                child: Row(
                  children: [
                    if (c.hasPhoto) ...[
                      c.photoWithSeal(c.mm(24), c.mm(32)),
                      SizedBox(width: c.mm(4)),
                    ],
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            c.l10n.badgeArtNameLabel,
                            style: const TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 1.5,
                              color: _muted,
                            ),
                          ),
                          c.name(26, align: TextAlign.start),
                          SizedBox(height: c.mm(1)),
                          ...c.jobLines(13, align: TextAlign.start),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(height: c.mm(3)),
              Row(
                children: [
                  if (c.show('category_name'))
                    cell(c.l10n.badgeArtAccess, c.data.category, accent),
                  if (c.show('category_name') && c.show('validity'))
                    SizedBox(width: c.mm(2)),
                  if (c.show('validity'))
                    cell(c.l10n.badgeArtValidity, c.data.validity, _night),
                ],
              ),
            ]),
            Padding(
              padding: EdgeInsets.fromLTRB(c.mm(6), 0, c.mm(6), c.mm(6)),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (c.show('number'))
                          Text(
                            c.l10n.badgeArtNumber(c.data.number),
                            style: const TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                              color: _muted,
                            ),
                          ),
                        if (c.show('personal_notice'))
                          Text(
                            c.l10n.badgeArtPersonal,
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: _muted,
                            ),
                          ),
                      ],
                    ),
                  ),
                  c.qr(_qrA6(c)),
                ],
              ),
            ),
          ],
        ),
        c.slot(),
      ],
    ),
  );
}

// 08 — Gala noir et or ----------------------------------------------------
Widget _d8(_Ctx c) {
  const soft = Color(0xFFD9C89A);
  return ColoredBox(
    color: _black,
    child: Stack(
      children: [
        Positioned(
          left: 0,
          right: 0,
          bottom: 0,
          height: c.mm(40),
          child: CustomPaint(
            painter: _GuillochePainter(
              color: _gold.withValues(alpha: 0.16),
              lines: 6,
            ),
          ),
        ),
        Positioned.fill(
          child: CustomPaint(
            painter: _GalaFramePainter(gold: _gold, unit: c.mm(1)),
          ),
        ),
        Padding(
          padding: EdgeInsets.fromLTRB(c.mm(10), c.mm(12), c.mm(10), c.mm(9)),
          child: Column(
            children: [
              _headerRow(c, color: _gold, line: soft, size: 15, upper: true),
              SizedBox(height: c.mm(4)),
              _fit(c.w - c.mm(20), [
                if (c.hasPhoto) ...[
                  c.photo(
                    c.mm(34),
                    c.mm(34),
                    shape: _PhotoShape.circle,
                    border: _gold,
                    borderMm: 1,
                  ),
                  SizedBox(height: c.mm(4)),
                ],
                c.name(30, color: _white),
                SizedBox(height: c.mm(1)),
                ...c.jobLines(14, color: soft),
                SizedBox(height: c.mm(3)),
                if (c.categoryName != null)
                  Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: c.mm(4),
                      vertical: c.mm(1),
                    ),
                    decoration: BoxDecoration(
                      border: Border.all(color: _gold, width: c.mm(0.4)),
                      borderRadius: BorderRadius.circular(c.mm(10)),
                    ),
                    child: Text(
                      c.categoryName!,
                      style: const TextStyle(
                        fontFamily: 'Nunito',
                        fontWeight: FontWeight.w900,
                        fontSize: 15,
                        letterSpacing: 3,
                        color: _gold,
                      ),
                    ),
                  ),
              ]),
              Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: c.infoTexts(12, color: soft),
                    ),
                  ),
                  Container(
                    padding: EdgeInsets.all(c.mm(1.2)),
                    decoration: BoxDecoration(
                      border: Border.all(color: _gold, width: c.mm(0.6)),
                      borderRadius: BorderRadius.circular(c.mm(2)),
                    ),
                    child: c.qr(c.mm(32)),
                  ),
                ],
              ),
              if (c.show('category_color')) ...[
                SizedBox(height: c.mm(2)),
                Container(height: c.mm(1), color: c.color),
              ],
            ],
          ),
        ),
        c.slot(color: _gold.withValues(alpha: 0.6)),
      ],
    ),
  );
}

// 09 — Sport --------------------------------------------------------------
Widget _d9(_Ctx c) {
  final header = c.mm(46);
  final photoW = c.mm(30);
  final photoH = c.mm(40);
  return ColoredBox(
    color: _white,
    child: Stack(
      children: [
        Column(
          children: [
            SizedBox(
              height: header + (c.hasPhoto ? photoH * 0.45 : 0),
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  SizedBox(
                    height: header,
                    width: c.w,
                    child: ColoredBox(
                      color: _night,
                      child: Stack(
                        fit: StackFit.expand,
                        children: [
                          CustomPaint(painter: _SlantPainter(color: c.color)),
                          CustomPaint(
                            painter: _DotsPainter(
                              color: const Color(0x26FFFFFF),
                              spacing: c.mm(2.4),
                              radius: c.mm(0.4),
                              fade: true,
                            ),
                          ),
                          Padding(
                            padding: EdgeInsets.fromLTRB(
                              c.mm(6),
                              c.mm(9),
                              c.mm(6),
                              c.mm(2),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                c.eventBlock(
                                  color: _white,
                                  titleSize: 14,
                                  align: TextAlign.start,
                                  cross: CrossAxisAlignment.start,
                                  upper: true,
                                  letterSpacing: 1,
                                ),
                                if (c.categoryName case final category?)
                                  FittedBox(
                                    fit: BoxFit.scaleDown,
                                    alignment: Alignment.centerLeft,
                                    child: Text(
                                      category,
                                      style: const TextStyle(
                                        fontFamily: 'BebasNeue',
                                        fontSize: 70,
                                        height: 1,
                                        color: _white,
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  if (c.hasPhoto)
                    Positioned(
                      top: header - photoH * 0.55,
                      right: c.mm(8),
                      child: c.photoWithSeal(
                        photoW,
                        photoH,
                        border: _white,
                        borderMm: 1.2,
                      ),
                    ),
                ],
              ),
            ),
            SizedBox(height: c.mm(3)),
            _fit(
              c.w - c.mm(12),
              [
                c.name(
                  46,
                  family: 'BebasNeue',
                  weight: FontWeight.w400,
                  upper: true,
                  align: TextAlign.start,
                  letterSpacing: 1,
                ),
                ...c.jobLines(15, align: TextAlign.start),
              ],
              cross: CrossAxisAlignment.start,
              alignment: Alignment.topLeft,
            ),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: c.mm(6)),
              child: _bottomRow(c, c.mm(34)),
            ),
            SizedBox(height: c.mm(4)),
            Container(height: c.mm(6), color: c.color),
          ],
        ),
        c.slot(color: const Color(0x99FFFFFF)),
        _sealFallback(c, top: 48),
      ],
    ),
  );
}

// 10 — Pagne rayé ---------------------------------------------------------
Widget _d10(_Ctx c) {
  final stripes = [c.color, _gold, _night, _spark, _mint];
  return ColoredBox(
    color: _cream,
    child: Stack(
      children: [
        Column(
          children: [
            SizedBox(
              height: c.mm(16),
              width: c.w,
              child: CustomPaint(painter: _PagnePainter(colors: stripes)),
            ),
            Expanded(
              child: Padding(
                padding: EdgeInsets.fromLTRB(
                  c.mm(8),
                  c.mm(5),
                  c.mm(8),
                  c.mm(5),
                ),
                child: Column(
                  children: [
                    _headerRow(c, color: _night, line: _muted, size: 16),
                    SizedBox(height: c.mm(4)),
                    _fit(c.w - c.mm(16), [
                      if (c.hasPhoto) ...[
                        c.photo(c.mm(30), c.mm(40), border: c.color),
                        SizedBox(height: c.mm(3)),
                      ],
                      c.name(30),
                      SizedBox(height: c.mm(1)),
                      ...c.jobLines(15),
                    ]),
                    _bottomRow(c, c.mm(34), leading: [c.pill(15)]),
                  ],
                ),
              ),
            ),
            SizedBox(
              height: c.mm(10),
              width: c.w,
              child: CustomPaint(
                painter: _PagnePainter(colors: stripes.reversed.toList()),
              ),
            ),
          ],
        ),
        Positioned.fill(
          child: CustomPaint(
            painter: _StitchPainter(
              color: const Color(0x8C022445),
              inset: c.mm(3),
              top: c.mm(18),
              bottom: c.mm(12),
              dash: c.mm(1.6),
            ),
          ),
        ),
        c.slot(color: const Color(0xCCFFFFFF)),
      ],
    ),
  );
}

// 11 — Grand code couleur -------------------------------------------------
Widget _d11(_Ctx c) {
  final top = c.mm(66);
  final photoW = c.mm(28);
  final photoH = c.mm(37.3);
  return ColoredBox(
    color: _white,
    child: Stack(
      children: [
        Column(
          children: [
            SizedBox(
              height: top + (c.hasPhoto ? photoH * 0.5 : 0),
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  SizedBox(
                    height: top,
                    width: c.w,
                    child: ColoredBox(
                      color: c.color,
                      child: Stack(
                        fit: StackFit.expand,
                        children: [
                          CustomPaint(
                            painter: _StripesPainter(
                              color: c.onColor.withValues(alpha: 0.10),
                              spacing: c.mm(5),
                            ),
                          ),
                          Positioned(
                            right: -c.mm(6),
                            bottom: -c.mm(4),
                            child: Icon(
                              Icons.shield_rounded,
                              size: c.mm(44),
                              color: c.onColor.withValues(alpha: 0.10),
                            ),
                          ),
                          Padding(
                            padding: EdgeInsets.fromLTRB(
                              c.mm(6),
                              c.mm(10),
                              c.mm(6),
                              c.mm(c.hasPhoto ? 20 : 6),
                            ),
                            child: Column(
                              children: [
                                c.eventBlock(color: c.onColor, titleSize: 14),
                                Expanded(
                                  child: FittedBox(
                                    fit: BoxFit.scaleDown,
                                    child: Text(
                                      c.categoryName ?? '',
                                      style: TextStyle(
                                        fontFamily: 'Nunito',
                                        fontWeight: FontWeight.w900,
                                        fontSize: 84,
                                        height: 1,
                                        color: c.onColor,
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  if (c.hasPhoto)
                    Positioned(
                      top: top - photoH * 0.5,
                      left: (c.w - photoW) / 2,
                      child: c.photoWithSeal(
                        photoW,
                        photoH,
                        border: _white,
                        borderMm: 1.2,
                      ),
                    ),
                ],
              ),
            ),
            SizedBox(height: c.mm(3)),
            _fit(c.w - c.mm(12), [
              c.name(28),
              SizedBox(height: c.mm(1)),
              ...c.jobLines(14),
            ]),
            Padding(
              padding: EdgeInsets.fromLTRB(c.mm(6), 0, c.mm(6), c.mm(6)),
              child: _bottomRow(c, c.mm(32)),
            ),
          ],
        ),
        c.slot(color: c.onColor.withValues(alpha: 0.6)),
        _sealFallback(c, top: 68),
      ],
    ),
  );
}

// 12 — Premium ------------------------------------------------------------
Widget _d12(_Ctx c) {
  const lilac = Color(0xFFC9B8F0);
  return DecoratedBox(
    decoration: const BoxDecoration(
      gradient: RadialGradient(
        center: Alignment(0, -0.75),
        radius: 1.05,
        colors: [Color(0xFF4B2A8A), _violetNight],
      ),
    ),
    child: Stack(
      children: [
        const Positioned.fill(
          child: CustomPaint(
            painter: _GuillochePainter(color: Color(0x2E9F7AEA), lines: 10),
          ),
        ),
        Positioned.fill(
          child: CustomPaint(
            painter: _StarsPainter(
              color: const Color(0xCCFFFFFF),
              unit: c.mm(1),
            ),
          ),
        ),
        Padding(
          padding: EdgeInsets.fromLTRB(c.mm(7), c.mm(11), c.mm(7), c.mm(7)),
          child: Column(
            children: [
              _headerRow(c, color: _white, line: lilac, size: 15),
              SizedBox(height: c.mm(2)),
              if (c.categoryName case final category?)
                Text(
                  c.l10n.badgeArtAllAccess(category),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontFamily: 'Nunito',
                    fontWeight: FontWeight.w900,
                    fontSize: 14,
                    letterSpacing: 2.5,
                    color: _gold,
                  ),
                ),
              SizedBox(height: c.mm(4)),
              _fit(c.w - c.mm(14), [
                if (c.hasPhoto) ...[
                  c.photoWithSeal(c.mm(32), c.mm(42.6), border: c.color),
                  SizedBox(height: c.mm(4)),
                ],
                c.name(30, color: _white),
                SizedBox(height: c.mm(1)),
                ...c.jobLines(14, color: lilac),
              ]),
              Container(
                height: c.mm(1.4),
                margin: EdgeInsets.only(bottom: c.mm(4)),
                decoration: BoxDecoration(
                  gradient: LinearGradient(colors: [c.color, _mint, _gold]),
                ),
              ),
              _bottomRow(c, c.mm(34), info: lilac),
            ],
          ),
        ),
        c.slot(color: const Color(0x80FFFFFF)),
        _sealFallback(c, top: 24, right: 8),
      ],
    ),
  );
}

// 13 — Éco noir et blanc --------------------------------------------------
Widget _d13(_Ctx c) {
  final letter = c.data.category.isEmpty
      ? '?'
      : c.data.category.characters.first.toUpperCase();
  return ColoredBox(
    color: _white,
    child: Stack(
      children: [
        Positioned.fill(
          child: CustomPaint(
            painter: _FramePainter(
              color: _black,
              inset: c.mm(2.5),
              stroke: c.mm(1.2),
              corners: 0,
            ),
          ),
        ),
        Padding(
          padding: EdgeInsets.fromLTRB(c.mm(8), c.mm(11), c.mm(8), c.mm(8)),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: c.eventBlock(
                      color: _black,
                      titleSize: 16,
                      align: TextAlign.start,
                      cross: CrossAxisAlignment.start,
                    ),
                  ),
                  if (c.show('category_name'))
                    Container(
                      width: c.mm(22),
                      height: c.mm(22),
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        border: Border.all(color: _black, width: c.mm(0.8)),
                      ),
                      child: Text(
                        letter,
                        style: const TextStyle(
                          fontFamily: 'Nunito',
                          fontWeight: FontWeight.w900,
                          fontSize: 66,
                          height: 1,
                          color: _black,
                        ),
                      ),
                    ),
                ],
              ),
              SizedBox(height: c.mm(4)),
              _fit(
                c.w - c.mm(16),
                [
                  if (c.hasPhoto) ...[
                    c.photo(
                      c.mm(30),
                      c.mm(40),
                      shape: _PhotoShape.square,
                      border: _black,
                    ),
                    SizedBox(height: c.mm(3)),
                  ],
                  c.name(30, color: _black, align: TextAlign.start),
                  ...c.jobLines(14, color: _black, align: TextAlign.start),
                  if (c.categoryName case final category?) ...[
                    SizedBox(height: c.mm(2)),
                    Text(
                      category,
                      style: const TextStyle(
                        fontFamily: 'Nunito',
                        fontWeight: FontWeight.w900,
                        fontSize: 18,
                        letterSpacing: 3,
                        color: _black,
                      ),
                    ),
                  ],
                ],
                cross: CrossAxisAlignment.start,
                alignment: Alignment.topLeft,
              ),
              _bottomRow(c, _qrA6(c), info: _black),
            ],
          ),
        ),
        c.slot(color: const Color(0x99111111)),
      ],
    ),
  );
}

// ---------------------------------------------------------------------------
// Carte CR80 verticale : même design, éléments réorganisés.
// ---------------------------------------------------------------------------

typedef _CardLook = ({
  Color background,
  Gradient? gradient,
  Color header,
  Color headerInk,
  Color ink,
  Color muted,
  CustomPainter? frame,
});

_CardLook _cardLook(_Ctx c) {
  const plain = (
    background: _white,
    gradient: null,
    header: _night,
    headerInk: _white,
    ink: _night,
    muted: _muted,
    frame: null,
  );
  return switch (c.design) {
    2 || 3 || 6 || 11 => (
      background: _white,
      gradient: null,
      header: c.color,
      headerInk: c.onColor,
      ink: _night,
      muted: _muted,
      frame: null,
    ),
    5 || 7 => (
      background: _white,
      gradient: null,
      header: _white,
      headerInk: _night,
      ink: _night,
      muted: _muted,
      frame: _FramePainter(
        color: c.color,
        inset: c.mm(1.5),
        stroke: c.mm(0.8),
        corners: c.mm(3),
      ),
    ),
    8 => (
      background: _black,
      gradient: null,
      header: _black,
      headerInk: _gold,
      ink: _white,
      muted: const Color(0xFFD9C89A),
      frame: _GalaFramePainter(gold: _gold, unit: c.mm(0.55)),
    ),
    10 => (
      background: _cream,
      gradient: null,
      header: _cream,
      headerInk: _night,
      ink: _night,
      muted: _muted,
      frame: null,
    ),
    12 => (
      background: _violetNight,
      gradient: const RadialGradient(
        center: Alignment(0, -0.8),
        colors: [Color(0xFF4B2A8A), _violetNight],
      ),
      header: _violetNight,
      headerInk: _white,
      ink: _white,
      muted: const Color(0xFFC9B8F0),
      frame: null,
    ),
    13 => (
      background: _white,
      gradient: null,
      header: _white,
      headerInk: _black,
      ink: _black,
      muted: _black,
      frame: _FramePainter(
        color: _black,
        inset: c.mm(1.5),
        stroke: c.mm(0.8),
        corners: 0,
      ),
    ),
    _ => plain,
  };
}

Widget _card(_Ctx c) {
  final look = _cardLook(c);
  final headerHeight = c.mm(13);
  final photoW = c.mm(19);
  final photoH = c.mm(25.3);
  return DecoratedBox(
    decoration: BoxDecoration(color: look.background, gradient: look.gradient),
    child: Stack(
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (c.design == 10)
              SizedBox(
                height: c.mm(3),
                child: CustomPaint(
                  painter: _PagnePainter(
                    colors: [c.color, _gold, _night, _spark],
                  ),
                ),
              ),
            Container(
              height: headerHeight - (c.design == 10 ? c.mm(3) : 0),
              color: look.header,
              padding: EdgeInsets.fromLTRB(
                c.mm(3),
                c.mm(5.5),
                c.mm(3),
                c.mm(1),
              ),
              child: Row(
                children: [
                  if (c.hasLogo) ...[
                    c.logo(c.mm(6)),
                    SizedBox(width: c.mm(1.5)),
                  ],
                  Expanded(
                    child: c.show('event')
                        ? Text(
                            c.data.eventTitle,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            textAlign: c.hasLogo
                                ? TextAlign.start
                                : TextAlign.center,
                            style: TextStyle(
                              fontFamily: 'Nunito',
                              fontWeight: FontWeight.w800,
                              fontSize: 10,
                              color: look.headerInk,
                            ),
                          )
                        : const SizedBox.shrink(),
                  ),
                ],
              ),
            ),
            SizedBox(height: c.mm(2.5)),
            SizedBox(
              height: photoH,
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: c.mm(3)),
                child: Row(
                  children: [
                    if (c.hasPhoto) ...[
                      c.photoWithSeal(
                        photoW,
                        photoH,
                        border: c.color,
                        borderMm: 0.5,
                      ),
                      SizedBox(width: c.mm(2.5)),
                    ],
                    Expanded(
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: c.hasPhoto
                            ? Alignment.centerLeft
                            : Alignment.center,
                        child: SizedBox(
                          width:
                              c.w -
                              c.mm(6) -
                              (c.hasPhoto ? photoW + c.mm(2.5) : 0),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            crossAxisAlignment: c.hasPhoto
                                ? CrossAxisAlignment.start
                                : CrossAxisAlignment.center,
                            children: [
                              c.name(
                                16,
                                maxLines: 3,
                                color: look.ink,
                                align: c.hasPhoto
                                    ? TextAlign.start
                                    : TextAlign.center,
                              ),
                              SizedBox(height: c.mm(0.8)),
                              ...c.jobLines(
                                8.5,
                                color: look.muted,
                                align: c.hasPhoto
                                    ? TextAlign.start
                                    : TextAlign.center,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const Spacer(),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: c.mm(3)),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  c.qr(c.mm(30)),
                  SizedBox(width: c.mm(2)),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: c.infoTexts(7.5, color: look.muted),
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(height: c.mm(2.5)),
            c.band(c.mm(7.5), size: 12),
          ],
        ),
        if (_cardHeaderPainter(c, look) case final painter?)
          Positioned(
            left: 0,
            right: 0,
            top: 0,
            height: headerHeight,
            child: IgnorePointer(child: CustomPaint(painter: painter)),
          ),
        if (look.frame case final frame?)
          Positioned.fill(
            child: IgnorePointer(child: CustomPaint(painter: frame)),
          ),
        c.slot(
          color: _contrast(look.header, _white) > 3
              ? const Color(0x99FFFFFF)
              : const Color(0x66022445),
        ),
      ],
    ),
  );
}

/// Motif léger de l'en-tête de la carte, rappel du design A6.
CustomPainter? _cardHeaderPainter(_Ctx c, _CardLook look) => switch (c.design) {
  1 || 4 => const _GuillochePainter(color: Color(0x30FFFFFF), lines: 4),
  2 || 11 => _StripesPainter(
    color: look.headerInk.withValues(alpha: 0.12),
    spacing: c.mm(2.5),
  ),
  3 || 6 => _DotsPainter(
    color: look.headerInk.withValues(alpha: 0.18),
    spacing: c.mm(1.8),
    radius: c.mm(0.3),
  ),
  9 => _DotsPainter(
    color: const Color(0x26FFFFFF),
    spacing: c.mm(1.6),
    radius: c.mm(0.3),
    fade: true,
  ),
  12 => _StarsPainter(color: const Color(0xCCFFFFFF), unit: c.mm(0.5)),
  _ => null,
};
