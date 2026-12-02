import 'dart:typed_data';

import 'package:material_ui/material_ui.dart';
import 'package:ticketsur/design_system/ticketsur_spacing.dart';
import 'package:ticketsur/features/badges/application/badge_photo.dart';
import 'package:ticketsur/l10n/l10n.dart';

/// Cadrage du visage : glisser pour placer la photo dans le cadre portrait
/// (3:4), curseur pour le zoom. Renvoie le [BadgeCrop] choisi.
class BadgePhotoCropPage extends StatefulWidget {
  const new({required this.bytes, super.key});

  final Uint8List bytes;

  @override
  State<BadgePhotoCropPage> createState() => _BadgePhotoCropPageState();
}

class _BadgePhotoCropPageState extends State<BadgePhotoCropPage> {
  BadgeCrop _crop = const BadgeCrop();

  static const double _maxZoom = 3;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.badgeCropTitle),
        actions: [
          TextButton(
            key: const Key('badge-crop-done'),
            onPressed: () => Navigator.of(context).pop(_crop),
            child: Text(l10n.badgeCropDone),
          ),
        ],
      ),
      body: ListView(
        key: const Key('badge-crop'),
        padding: const EdgeInsets.all(TicketSurSpacing.md),
        children: [
          Text(l10n.badgeCropHelp, style: theme.textTheme.bodyMedium),
          const SizedBox(height: TicketSurSpacing.md),
          Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 300),
              child: AspectRatio(
                aspectRatio: badgePhotoAspect,
                child: LayoutBuilder(
                  builder: (context, constraints) => GestureDetector(
                    key: const Key('badge-crop-area'),
                    onPanUpdate: (details) => setState(() {
                      // Le doigt tire la photo : le cadre va à l'opposé.
                      final speed = 2 / _crop.zoom;
                      _crop = _crop.copyWith(
                        x:
                            (_crop.x -
                                    details.delta.dx /
                                        constraints.maxWidth *
                                        speed)
                                .clamp(-1, 1),
                        y:
                            (_crop.y -
                                    details.delta.dy /
                                        constraints.maxHeight *
                                        speed)
                                .clamp(-1, 1),
                      );
                    }),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(20),
                      child: Stack(
                        fit: StackFit.expand,
                        children: [
                          Transform.scale(
                            scale: _crop.zoom,
                            alignment: Alignment(_crop.x, _crop.y),
                            child: Image.memory(
                              widget.bytes,
                              key: const Key('badge-crop-image'),
                              fit: BoxFit.cover,
                              alignment: Alignment(_crop.x, _crop.y),
                              gaplessPlayback: true,
                            ),
                          ),
                          // Repère du visage.
                          IgnorePointer(
                            child: CustomPaint(painter: _FaceGuide()),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: TicketSurSpacing.md),
          Text(l10n.badgeCropZoom, style: theme.textTheme.titleSmall),
          Slider(
            key: const Key('badge-crop-zoom'),
            min: 1,
            max: _maxZoom,
            value: _crop.zoom,
            label: '× ${_crop.zoom.toStringAsFixed(1)}',
            onChanged: (zoom) =>
                setState(() => _crop = _crop.copyWith(zoom: zoom)),
          ),
          OutlinedButton.icon(
            key: const Key('badge-crop-reset'),
            onPressed: () => setState(() => _crop = const BadgeCrop()),
            icon: const Icon(Icons.restart_alt_rounded),
            label: Text(l10n.badgeCropReset),
          ),
        ],
      ),
    );
  }
}

class _FaceGuide extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final oval = Rect.fromCenter(
      center: Offset(size.width / 2, size.height * 0.42),
      width: size.width * 0.62,
      height: size.height * 0.56,
    );
    canvas.drawOval(
      oval,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2
        ..color = const Color(0xCCFFFFFF),
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
