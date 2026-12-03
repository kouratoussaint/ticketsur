part of 'badge_artwork.dart';

/// Design importé prêt à dessiner dans un format.
final class BadgeCustomArt {
  const new({
    required this.layout,
    required this.autoBand,
    this.image,
    this.cropped = false,
  });

  /// Image et éléments (proportions du badge).
  final BadgeLayout layout;

  /// Filet de la couleur de catégorie en haut.
  final bool autoBand;

  /// Image de fond (voir [badgeLayoutImage]) ; `null` : fond neutre.
  final ImageProvider? image;

  /// Carte CR80 sans image propre : l'image A6 recadrée (mise en page
  /// automatique).
  final bool cropped;
}

/// Design importé [design] au format [format] : sa propre image, ou pour
/// une carte sans image propre, l'image A6 recadrée avec les éléments à
/// leur place type.
BadgeCustomArt badgeCustomArtOf(CustomBadgeDesign design, BadgeFormat format) {
  if (design.layoutFor(format) case final own?) {
    return BadgeCustomArt(
      layout: own,
      autoBand: design.autoBand,
      image: badgeLayoutImage(own),
    );
  }
  return BadgeCustomArt(
    layout: automaticCardLayout(design.a6),
    autoBand: design.autoBand,
    image: badgeLayoutImage(design.a6),
    cropped: true,
  );
}

/// Liseré blanc d'un texte « Auto » quand l'image n'a pas pu être mesurée.
const List<Shadow> _halo = [
  Shadow(color: Color(0xE6FFFFFF), blurRadius: 3),
  Shadow(color: Color(0xE6FFFFFF), blurRadius: 7),
];

class _CustomBadge extends StatefulWidget {
  const new({required this.c, required this.art});

  final _Ctx c;
  final BadgeCustomArt art;

  @override
  State<_CustomBadge> createState() => _CustomBadgeState();
}

class _CustomBadgeState extends State<_CustomBadge> {
  BadgeLuminance? _luminance;

  @override
  void initState() {
    super.initState();
    _measure();
  }

  @override
  void didUpdateWidget(_CustomBadge oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.art.image != widget.art.image) _measure();
  }

  /// Luminance de l'image : déjà connue (impression, import) ou mesurée
  /// en arrière-plan (aperçu).
  void _measure() {
    final image = widget.art.image;
    _luminance = image == null ? null : cachedBadgeLuminance(image);
    if (image == null || _luminance != null) return;
    unawaited(
      badgeBackgroundLuminance(image).then((value) {
        if (!mounted || value == null || widget.art.image != image) return;
        setState(() => _luminance = value);
      }),
    );
  }

  _Ctx get c => widget.c;

  /// Zone de l'image sous un élément (recadrage de la carte automatique).
  ({double x, double y, double w, double h}) _imageArea(BadgeElement e) {
    if (!widget.art.cropped) return (x: e.x, y: e.y, w: e.w, h: e.h);
    final imageAspect = widget.art.layout.imageAspect;
    final badgeAspect = c.w / c.h;
    if (imageAspect > badgeAspect) {
      final f = badgeAspect / imageAspect;
      return (x: (1 - f) / 2 + e.x * f, y: e.y, w: e.w * f, h: e.h);
    }
    final f = imageAspect / badgeAspect;
    return (x: e.x, y: (1 - f) / 2 + e.y * f, w: e.w, h: e.h * f);
  }

  /// Couleur d'un texte ; vrai en second : liseré blanc (Auto sans mesure).
  (Color, bool) _colorOf(BadgeElement e) => switch (e.color) {
    BadgeTextColor.night => (_night, false),
    BadgeTextColor.white => (_white, false),
    BadgeTextColor.category => (c.color, false),
    BadgeTextColor.auto => switch (_luminance) {
      final luminance? => () {
        final area = _imageArea(e);
        final value = luminance.average(area.x, area.y, area.w, area.h);
        return (badgeWhiteReadsBetter(value) ? _white : _night, false);
      }(),
      null => (_night, true),
    },
  };

  Widget _text(
    BadgeElementKind kind,
    BadgeElement e,
    String value,
    double boxHeight,
  ) {
    final (color, halo) = _colorOf(e);
    final (textAlign, alignment) = switch (e.align) {
      BadgeTextAlign.start => (TextAlign.left, Alignment.centerLeft),
      BadgeTextAlign.center => (TextAlign.center, Alignment.center),
      BadgeTextAlign.end => (TextAlign.right, Alignment.centerRight),
    };
    final (family, weight) = switch (kind) {
      BadgeElementKind.name ||
      BadgeElementKind.category => ('Nunito', FontWeight.w900),
      BadgeElementKind.event => ('Nunito', FontWeight.w800),
      _ => ('Inter', FontWeight.w700),
    };
    final size = e.size;
    final style = TextStyle(
      fontFamily: family,
      fontWeight: weight,
      fontSize: size == null ? boxHeight * 0.72 : size * c.h,
      color: color,
      height: 1.1,
      letterSpacing: kind == BadgeElementKind.category ? 1 : 0,
      shadows: halo ? _halo : null,
    );
    final text = Text(
      value,
      key: kind == BadgeElementKind.name ? const Key('badge-art-name') : null,
      maxLines: size == null ? 1 : 3,
      overflow: size == null ? TextOverflow.visible : TextOverflow.ellipsis,
      textAlign: textAlign,
      style: style,
    );
    return Align(
      alignment: alignment,
      child: size == null
          ? FittedBox(fit: BoxFit.scaleDown, alignment: alignment, child: text)
          : text,
    );
  }

  /// Texte d'un élément, ou `null` s'il est masqué ou vide.
  String? _value(BadgeElementKind kind) => switch (kind) {
    BadgeElementKind.name => c.data.name,
    BadgeElementKind.jobTitle => c.job,
    BadgeElementKind.company => c.company,
    BadgeElementKind.category => c.categoryName,
    BadgeElementKind.validity => c.show('validity') ? c.data.validity : null,
    BadgeElementKind.number =>
      c.show('number') ? c.l10n.badgeArtNumber(c.data.number) : null,
    BadgeElementKind.event => c.show('event') ? c.data.eventTitle : null,
    _ => null,
  };

  Widget? _element(BadgeElementKind kind, BadgeElement e) {
    final width = e.w * c.w;
    final height = e.h * c.h;
    final child = switch (kind) {
      BadgeElementKind.qr => c.qr(width),
      BadgeElementKind.photo when c.hasPhoto =>
        e.shape == BadgePhotoShape.round
            ? Center(
                child: c.photo(
                  math.min(width, height),
                  math.min(width, height),
                  shape: _PhotoShape.circle,
                ),
              )
            : c.photo(width, height),
      BadgeElementKind.logo when c.hasLogo => Center(
        child: c.logo(math.min(width, height)),
      ),
      _ when kind.isText => switch (_value(kind)) {
        final value? when value.isNotEmpty => _text(kind, e, value, height),
        _ => null,
      },
      _ => null,
    };
    if (child == null) return null;
    return Positioned(
      key: Key('badge-art-slot-${kind.wireName}'),
      left: e.x * c.w,
      top: e.y * c.h,
      width: width,
      height: kind == BadgeElementKind.qr ? width : height,
      child: child,
    );
  }

  @override
  Widget build(BuildContext context) {
    final art = widget.art;
    final image = art.image;
    final elements = art.layout.elements;
    // Ordre de dessin : images, textes, QR au-dessus.
    const order = [
      BadgeElementKind.photo,
      BadgeElementKind.logo,
      BadgeElementKind.category,
      BadgeElementKind.event,
      BadgeElementKind.name,
      BadgeElementKind.jobTitle,
      BadgeElementKind.company,
      BadgeElementKind.validity,
      BadgeElementKind.number,
      BadgeElementKind.qr,
    ];
    return Stack(
      key: const Key('badge-art-custom'),
      children: [
        Positioned.fill(
          child: ColoredBox(
            color: const Color(0xFFF4F7FB),
            child: image == null
                ? null
                : Image(
                    key: const Key('badge-art-background'),
                    image: badgeBackgroundProvider(image),
                    fit: art.cropped ? BoxFit.cover : BoxFit.fill,
                    gaplessPlayback: true,
                    errorBuilder: (context, error, stack) =>
                        const SizedBox.shrink(),
                  ),
          ),
        ),
        if (art.autoBand && c.show('category_color'))
          Positioned(
            key: const Key('badge-art-band'),
            top: 0,
            left: 0,
            right: 0,
            height: c.mm(c.card ? 3 : 4),
            child: ColoredBox(color: c.color),
          ),
        for (final kind in order)
          if (elements[kind] case final e?) ?_element(kind, e),
      ],
    );
  }
}
