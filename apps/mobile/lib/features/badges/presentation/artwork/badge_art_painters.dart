part of 'badge_artwork.dart';

// Motifs des designs : dessinés en code (aucune image à embarquer), jamais
// sur le QR ni sur la photo (ceux-ci sont posés par-dessus).

/// Lignes guillochées : ondes sinusoïdales décalées.
class _GuillochePainter extends CustomPainter {
  const new({required this.color, this.lines = 7});

  final Color color;
  final int lines;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = math.max(0.6, size.width / 420);
    final amplitude = size.height / (lines + 1) * 0.9;
    for (var i = 0; i < lines * 2; i++) {
      final base = size.height * (i + 0.5) / (lines * 2);
      final phase = i * 0.7;
      final path = Path()..moveTo(0, base);
      for (var x = 0.0; x <= size.width; x += 4) {
        final y =
            base +
            math.sin(x / size.width * math.pi * 3 + phase) * amplitude * 0.45;
        path.lineTo(x, y);
      }
      canvas.drawPath(path, paint);
    }
  }

  @override
  bool shouldRepaint(_GuillochePainter old) =>
      old.color != color || old.lines != lines;
}

/// Rayures en biais.
class _StripesPainter extends CustomPainter {
  const new({required this.color, required this.spacing});

  final Color color;
  final double spacing;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = spacing * 0.35;
    for (var x = -size.height; x < size.width; x += spacing) {
      canvas.drawLine(
        Offset(x, size.height),
        Offset(x + size.height, 0),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(_StripesPainter old) =>
      old.color != color || old.spacing != spacing;
}

/// Trame de points, éventuellement dégradée vers le bas.
class _DotsPainter extends CustomPainter {
  const new({
    required this.color,
    required this.spacing,
    required this.radius,
    this.fade = false,
  });

  final Color color;
  final double spacing;
  final double radius;
  final bool fade;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = color;
    var row = 0;
    for (var y = spacing / 2; y < size.height; y += spacing, row++) {
      final factor = fade ? 1 - y / size.height : 1.0;
      if (factor <= 0.05) continue;
      final offset = row.isOdd ? spacing / 2 : 0.0;
      for (var x = spacing / 2 + offset; x < size.width; x += spacing) {
        canvas.drawCircle(Offset(x, y), radius * factor, paint);
      }
    }
  }

  @override
  bool shouldRepaint(_DotsPainter old) =>
      old.color != color || old.spacing != spacing || old.fade != fade;
}

/// Cadre intérieur, avec des coins en équerre si [corners] > 0.
class _FramePainter extends CustomPainter {
  const new({
    required this.color,
    required this.inset,
    required this.stroke,
    required this.corners,
  });

  final Color color;
  final double inset;
  final double stroke;
  final double corners;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke;
    final rect = Rect.fromLTWH(
      inset,
      inset,
      size.width - inset * 2,
      size.height - inset * 2,
    );
    canvas.drawRect(rect, paint);
    if (corners <= 0) return;
    final fill = Paint()..color = color;
    for (final corner in [
      rect.topLeft,
      rect.topRight,
      rect.bottomLeft,
      rect.bottomRight,
    ]) {
      canvas.drawRect(
        Rect.fromCenter(center: corner, width: corners, height: corners),
        fill,
      );
    }
  }

  @override
  bool shouldRepaint(_FramePainter old) =>
      old.color != color || old.inset != inset || old.stroke != stroke;
}

/// Confettis (positions fixes : le même badge donne toujours la même image).
class _ConfettiPainter extends CustomPainter {
  const new({required this.colors, required this.unit, required this.top});

  final List<Color> colors;
  final double unit;
  final double top;

  @override
  void paint(Canvas canvas, Size size) {
    final random = math.Random(7);
    for (var i = 0; i < 34; i++) {
      final x = random.nextDouble() * size.width;
      final y = top + random.nextDouble() * (size.height - top);
      // Pas de confetti au centre (photo, nom, QR) : seulement sur les bords.
      if (x > size.width * 0.12 && x < size.width * 0.88) continue;
      final paint = Paint()
        ..color = colors[i % colors.length].withValues(alpha: 0.75);
      canvas
        ..save()
        ..translate(x, y)
        ..rotate(random.nextDouble() * math.pi);
      if (i.isEven) {
        canvas.drawRect(
          Rect.fromCenter(center: Offset.zero, width: unit * 2.4, height: unit),
          paint,
        );
      } else {
        canvas.drawCircle(Offset.zero, unit * 0.8, paint);
      }
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(_ConfettiPainter old) => false;
}

/// Haut du design Festival : formes colorées et vague blanche.
class _FestivalPainter extends CustomPainter {
  const new({required this.colors, required this.unit});

  final List<Color> colors;
  final double unit;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    canvas
      ..drawCircle(
        Offset(w * 0.08, h * 0.22),
        unit * 13,
        Paint()..color = colors[0].withValues(alpha: 0.55),
      )
      ..drawCircle(
        Offset(w * 0.95, h * 0.62),
        unit * 16,
        Paint()..color = colors[1].withValues(alpha: 0.55),
      );
    final triangle = Path()
      ..moveTo(w * 0.72, 0)
      ..lineTo(w * 0.9, 0)
      ..lineTo(w * 0.78, h * 0.45)
      ..close();
    canvas.drawPath(
      triangle,
      Paint()..color = colors[2].withValues(alpha: 0.6),
    );
    final wave = Path()
      ..moveTo(0, h * 0.84)
      ..quadraticBezierTo(w * 0.25, h * 0.68, w * 0.5, h * 0.84)
      ..quadraticBezierTo(w * 0.75, h * 1.0, w, h * 0.8)
      ..lineTo(w, h)
      ..lineTo(0, h)
      ..close();
    canvas.drawPath(wave, Paint()..color = _white);
  }

  @override
  bool shouldRepaint(_FestivalPainter old) => false;
}

/// Fond à lignes très fines (design Conférence).
class _FineLinesPainter extends CustomPainter {
  const new({required this.color, required this.spacing});

  final Color color;
  final double spacing;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 0.6;
    for (var y = spacing; y < size.height; y += spacing) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), paint);
    }
  }

  @override
  bool shouldRepaint(_FineLinesPainter old) => old.color != color;
}

/// Double cadre doré et ornements Art déco aux quatre coins (Gala).
class _GalaFramePainter extends CustomPainter {
  const new({required this.gold, required this.unit});

  final Color gold;
  final double unit;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = gold
      ..style = PaintingStyle.stroke;
    final outer = Rect.fromLTWH(
      unit * 3,
      unit * 3,
      size.width - unit * 6,
      size.height - unit * 6,
    );
    canvas
      ..drawRect(outer, paint..strokeWidth = unit * 0.5)
      ..drawRect(outer.deflate(unit * 1.6), paint..strokeWidth = unit * 0.25);
    final ornament = unit * 9;
    for (final (corner, dx, dy) in [
      (outer.topLeft, 1.0, 1.0),
      (outer.topRight, -1.0, 1.0),
      (outer.bottomLeft, 1.0, -1.0),
      (outer.bottomRight, -1.0, -1.0),
    ]) {
      for (var i = 1; i <= 3; i++) {
        final r = ornament * i / 3;
        final path = Path()
          ..moveTo(corner.dx + dx * r, corner.dy)
          ..lineTo(corner.dx + dx * r, corner.dy + dy * r)
          ..lineTo(corner.dx, corner.dy + dy * r);
        canvas.drawPath(path, paint..strokeWidth = unit * 0.3);
      }
      canvas.drawCircle(
        Offset(corner.dx + dx * unit * 1.6, corner.dy + dy * unit * 1.6),
        unit * 0.9,
        Paint()..color = gold,
      );
    }
  }

  @override
  bool shouldRepaint(_GalaFramePainter old) => old.gold != gold;
}

/// Bloc incliné de la couleur de catégorie (design Sport).
class _SlantPainter extends CustomPainter {
  const new({required this.color});

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final path = Path()
      ..moveTo(0, size.height * 0.45)
      ..lineTo(size.width * 0.78, size.height * 0.3)
      ..lineTo(size.width * 0.66, size.height)
      ..lineTo(0, size.height)
      ..close();
    canvas.drawPath(path, Paint()..color = color);
  }

  @override
  bool shouldRepaint(_SlantPainter old) => old.color != color;
}

/// Bandes de pagne : rayures de couleurs et motifs en losange.
class _PagnePainter extends CustomPainter {
  const new({required this.colors});

  final List<Color> colors;

  @override
  void paint(Canvas canvas, Size size) {
    final band = size.height / colors.length;
    for (final (i, color) in colors.indexed) {
      canvas.drawRect(
        Rect.fromLTWH(0, band * i, size.width, band + 0.5),
        Paint()..color = color,
      );
    }
    final diamond = Paint()..color = const Color(0xCCFFFFFF);
    final step = size.height * 0.9;
    for (var x = step / 2; x < size.width; x += step) {
      final cy = size.height / 2;
      final half = size.height * 0.18;
      final path = Path()
        ..moveTo(x, cy - half)
        ..lineTo(x + half, cy)
        ..lineTo(x, cy + half)
        ..lineTo(x - half, cy)
        ..close();
      canvas.drawPath(path, diamond);
    }
  }

  @override
  bool shouldRepaint(_PagnePainter old) => false;
}

/// Surpiqûre en pointillés (design Pagne rayé).
class _StitchPainter extends CustomPainter {
  const new({
    required this.color,
    required this.inset,
    required this.top,
    required this.bottom,
    required this.dash,
  });

  final Color color;
  final double inset;
  final double top;
  final double bottom;
  final double dash;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = dash * 0.3;
    void dashed(Offset a, Offset b) {
      final length = (b - a).distance;
      final direction = (b - a) / length;
      for (var d = 0.0; d < length; d += dash * 2) {
        canvas.drawLine(
          a + direction * d,
          a + direction * math.min(d + dash, length),
          paint,
        );
      }
    }

    final left = inset;
    final right = size.width - inset;
    final bottomY = size.height - bottom;
    dashed(Offset(left, top), Offset(right, top));
    dashed(Offset(left, bottomY), Offset(right, bottomY));
    dashed(Offset(left, top), Offset(left, bottomY));
    dashed(Offset(right, top), Offset(right, bottomY));
  }

  @override
  bool shouldRepaint(_StitchPainter old) => false;
}

/// Étoiles scintillantes (design Premium).
class _StarsPainter extends CustomPainter {
  const new({required this.color, required this.unit});

  final Color color;
  final double unit;

  @override
  void paint(Canvas canvas, Size size) {
    final random = math.Random(12);
    final paint = Paint()..color = color;
    for (var i = 0; i < 16; i++) {
      final x = random.nextDouble() * size.width;
      final y = random.nextDouble() * size.height * 0.35;
      final r = unit * (0.6 + random.nextDouble() * 1.2);
      final path = Path()
        ..moveTo(x, y - r)
        ..quadraticBezierTo(x, y, x + r, y)
        ..quadraticBezierTo(x, y, x, y + r)
        ..quadraticBezierTo(x, y, x - r, y)
        ..quadraticBezierTo(x, y, x, y - r)
        ..close();
      canvas.drawPath(path, paint);
    }
  }

  @override
  bool shouldRepaint(_StarsPainter old) => false;
}
