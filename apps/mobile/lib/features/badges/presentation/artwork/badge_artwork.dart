import 'dart:async';
import 'dart:math' as math;

import 'package:barcode_widget/barcode_widget.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ticketsur/features/badges/domain/badge.dart';
import 'package:ticketsur/features/badges/domain/badge_custom_design.dart';
import 'package:ticketsur/features/badges/presentation/artwork/badge_background.dart';
import 'package:ticketsur/features/ticket_templates/domain/ticket_template.dart'
    show TicketGeometry;
import 'package:ticketsur/l10n/l10n.dart';

export 'package:ticketsur/features/badges/domain/badge_custom_design.dart'
    show BadgeFormat, badgeUnitsPerMm;
export 'package:ticketsur/features/badges/presentation/artwork/badge_background.dart';

part 'badge_art_custom.dart';
part 'badge_art_designs.dart';
part 'badge_art_painters.dart';

/// Ce qu'un badge affiche (textes déjà mis en forme par l'appelant).
final class BadgeArtData {
  const new({
    required this.name,
    required this.category,
    required this.color,
    required this.validity,
    required this.number,
    required this.eventTitle,
    this.named = true,
    this.job,
    this.company,
    this.eventLine,
    this.photo,
    this.logo,
    this.qr,
    this.photoPlaceholder = false,
  });

  /// Nom du titulaire, ou « N° 12 » pour un badge sans nom (ADR 0065).
  final String name;
  final bool named;
  final String? job;
  final String? company;

  /// Catégorie et sa couleur (`#RRGGBB` lue par [badgeColor]).
  final String category;
  final Color color;

  /// « Du 12 au 14 déc. ».
  final String validity;
  final int number;
  final String eventTitle;

  /// Dates et ville de l'événement.
  final String? eventLine;

  /// Photo du titulaire et logo de la structure.
  final ImageProvider? photo;
  final ImageProvider? logo;

  /// Contenu du QR (`TB1.…`) ; `null` : QR d'exemple (aperçu).
  final String? qr;

  /// Aperçu : silhouette à la place d'une photo absente.
  final bool photoPlaceholder;
}

/// Badge complet dans l'un des 13 designs Tikéo (section 5 de la
/// spécification) ou dans le design importé [custom] (B12), au format
/// [format] : la même mise en page sert à l'aperçu, au PDF (rendu en image,
/// QR redessiné en vecteur par-dessus) et à l'image envoyée sur un
/// téléphone.
///
/// Les informations désactivées ([fields], section 7) disparaissent sans
/// laisser de trou ; le nom et le QR restent toujours.
class BadgeArtwork extends StatelessWidget {
  const new({
    required this.design,
    required this.format,
    required this.data,
    this.fields = badgeDefaultFields,
    this.qrKey,
    this.custom,
    super.key,
  });

  /// Numéro du design (1 à 13) ; ignoré pour un design importé.
  final int design;

  /// Design importé, dans ce format (voir [badgeCustomArtOf]).
  final BadgeCustomArt? custom;
  final BadgeFormat format;
  final BadgeArtData data;
  final Map<String, bool> fields;

  /// Clé posée sur le carré du QR (position relevée pour le PDF).
  final Key? qrKey;

  @override
  Widget build(BuildContext context) {
    final size = format.size;
    final c = _Ctx(
      l10n: context.l10n,
      format: format,
      data: data,
      fields: fields,
      design: design.clamp(1, 13),
      qrKey: qrKey,
      custom: custom != null,
    );
    return MediaQuery.withNoTextScaling(
      child: SizedBox.fromSize(
        size: size,
        child: ClipRRect(
          borderRadius: BorderRadius.circular(
            c.mm(format == BadgeFormat.a6 ? 4 : 3),
          ),
          child: DefaultTextStyle(
            style: const TextStyle(
              fontFamily: 'Inter',
              color: _night,
              height: 1.15,
              decoration: TextDecoration.none,
            ),
            child: switch (custom) {
              final art? => _CustomBadge(c: c, art: art),
              null => format == BadgeFormat.a6 ? _a6(c) : _card(c),
            },
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Couleurs communes
// ---------------------------------------------------------------------------

const Color _night = Color(0xFF022445);
const Color _white = Color(0xFFFFFFFF);
const Color _muted = Color(0xFF465870);
const Color _cream = Color(0xFFFBF5E9);
const Color _black = Color(0xFF111111);
const Color _gold = Color(0xFFE6C463);
const Color _violetNight = Color(0xFF1E1036);
const Color _mint = Color(0xFF00C9A7);
const Color _spark = Color(0xFFFF6B3D);
const Color _neutral = Color(0xFF374151);

double _contrast(Color a, Color b) {
  final la = a.computeLuminance();
  final lb = b.computeLuminance();
  final (hi, lo) = la > lb ? (la, lb) : (lb, la);
  return (hi + 0.05) / (lo + 0.05);
}

/// Texte lisible sur [background] : blanc si possible, sinon Nuit.
Color _onColor(Color background) =>
    _contrast(_white, background) >= 4.5 ? _white : _night;

/// Icône d'une catégorie d'après son nom (Staff, Presse, Artiste…).
IconData badgeCategoryIcon(String name) {
  final n = name.toLowerCase();
  bool has(List<String> words) => words.any(n.contains);
  if (has(['press', 'média', 'media', 'journal'])) {
    return Icons.photo_camera_rounded;
  }
  if (has(['artist', 'musici', 'danse'])) return Icons.mic_rounded;
  if (has(['sécu', 'secu', 'garde', 'police'])) return Icons.shield_rounded;
  if (has(['prestat', 'technic', 'fournis'])) return Icons.build_rounded;
  if (has(['vip', 'invit', 'protocol'])) return Icons.star_rounded;
  if (has(['méd', 'med', 'secour', 'santé'])) {
    return Icons.medical_services_rounded;
  }
  return Icons.badge_rounded;
}

// ---------------------------------------------------------------------------
// Contexte de rendu et éléments communs
// ---------------------------------------------------------------------------

final class _Ctx {
  const new({
    required this.l10n,
    required this.format,
    required this.data,
    required this.fields,
    required this.design,
    required this.qrKey,
    this.custom = false,
  });

  final AppLocalizations l10n;
  final BadgeFormat format;
  final BadgeArtData data;
  final Map<String, bool> fields;
  final int design;
  final Key? qrKey;

  /// Design importé : pas de sceau (réservé aux designs Tikéo qui l'ont).
  final bool custom;

  double mm(double value) => value * badgeUnitsPerMm;
  double get w => format.size.width;
  double get h => format.size.height;
  bool get card => format == BadgeFormat.cr80;

  bool show(String field) => fields[field] ?? badgeDefaultFields[field] ?? true;

  /// Couleur de la catégorie, ou la couleur neutre si elle est masquée.
  Color get color => show('category_color') ? data.color : _neutral;
  Color get onColor => _onColor(color);

  bool get hasPhoto =>
      show('photo') && (data.photo != null || data.photoPlaceholder);
  bool get hasSeal =>
      !custom && show('seal') && badgeSealDesigns.contains(design);
  bool get hasLogo => show('logo') && data.logo != null;
  String? get job => show('job_title') ? data.job : null;
  String? get company => show('company') ? data.company : null;
  String? get categoryName =>
      show('category_name') ? data.category.toUpperCase() : null;

  /// Lignes d'information du bas : validité, numéro, mention personnelle.
  List<String> get infoLines => [
    if (show('validity')) data.validity,
    if (show('number')) l10n.badgeArtNumber(data.number),
    if (show('personal_notice')) l10n.badgeArtPersonal,
  ];

  /// Taille du nom réduite pour les noms longs (2 lignes au plus).
  double nameSize(double base) {
    final length = data.name.length;
    if (length <= 16) return base;
    return base * math.max(0.62, 16 / length + 0.12);
  }

  Widget qr(double side) {
    final token = data.qr ?? 'TB1.${'A' * 43}';
    return Container(
      key: qrKey,
      width: side,
      height: side,
      color: _white,
      child: BarcodeWidget(
        barcode: Barcode.qrCode(
          errorCorrectLevel: BarcodeQRCorrectionLevel.medium,
        ),
        data: token,
        color: _black,
        backgroundColor: _white,
        padding: EdgeInsets.all(TicketGeometry.quietZone(side)),
      ),
    );
  }

  Widget photo(
    double width,
    double height, {
    _PhotoShape shape = _PhotoShape.rounded,
    Color? border,
    double borderMm = 0.8,
  }) {
    final radius = switch (shape) {
      _PhotoShape.circle => BorderRadius.circular(width),
      _PhotoShape.rounded => BorderRadius.circular(mm(2.5)),
      _PhotoShape.square => BorderRadius.zero,
    };
    final image = data.photo;
    return Container(
      key: const Key('badge-art-photo'),
      width: width,
      height: height,
      decoration: BoxDecoration(
        borderRadius: radius,
        color: const Color(0xFFE7ECF2),
        border: border == null
            ? null
            : Border.all(color: border, width: mm(borderMm)),
      ),
      child: ClipRRect(
        borderRadius: radius,
        child: image == null
            ? FittedBox(
                child: Icon(
                  Icons.person_rounded,
                  color: const Color(0xFFA9B6C6),
                  size: width,
                ),
              )
            : Image(
                image: image,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stack) =>
                    const SizedBox.expand(),
              ),
      ),
    );
  }

  Widget logo(double side) => SizedBox.square(
    dimension: side,
    child: data.logo == null
        ? null
        : ClipRRect(
            borderRadius: BorderRadius.circular(side / 5),
            child: Image(
              image: data.logo!,
              fit: BoxFit.cover,
              errorBuilder: (context, error, stack) => const SizedBox.shrink(),
            ),
          ),
  );

  Widget name(
    double base, {
    Color color = _night,
    String family = 'Nunito',
    FontWeight weight = FontWeight.w900,
    TextAlign align = TextAlign.center,
    bool upper = false,
    double letterSpacing = 0,
    int maxLines = 2,
  }) => Text(
    upper ? data.name.toUpperCase() : data.name,
    key: const Key('badge-art-name'),
    maxLines: maxLines,
    overflow: TextOverflow.ellipsis,
    textAlign: align,
    style: TextStyle(
      fontFamily: family,
      fontWeight: weight,
      fontSize: nameSize(base),
      color: color,
      height: 1.05,
      letterSpacing: letterSpacing,
    ),
  );

  /// Fonction puis société (chacune masquable).
  List<Widget> jobLines(
    double size, {
    Color color = _muted,
    TextAlign align = TextAlign.center,
  }) => [
    for (final line in [?job, ?company])
      Text(
        line,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        textAlign: align,
        style: TextStyle(
          fontSize: size,
          fontWeight: FontWeight.w600,
          color: color,
        ),
      ),
  ];

  List<Widget> infoTexts(
    double size, {
    Color color = _muted,
    TextAlign align = TextAlign.start,
  }) => [
    for (final line in infoLines)
      Text(
        line,
        maxLines: 2,
        textAlign: align,
        style: TextStyle(
          fontSize: size,
          fontWeight: FontWeight.w700,
          color: color,
        ),
      ),
  ];

  Widget eventBlock({
    required Color color,
    required double titleSize,
    TextAlign align = TextAlign.center,
    CrossAxisAlignment cross = CrossAxisAlignment.center,
    Color? lineColor,
    String family = 'Nunito',
    bool upper = false,
    double letterSpacing = 0,
  }) {
    if (!show('event')) return const SizedBox.shrink();
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: cross,
      children: [
        Text(
          upper ? data.eventTitle.toUpperCase() : data.eventTitle,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          textAlign: align,
          style: TextStyle(
            fontFamily: family,
            fontWeight: FontWeight.w800,
            fontSize: titleSize,
            color: color,
            letterSpacing: letterSpacing,
          ),
        ),
        if (data.eventLine case final line?)
          Text(
            line,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textAlign: align,
            style: TextStyle(
              fontSize: titleSize * 0.7,
              fontWeight: FontWeight.w600,
              color: lineColor ?? color,
            ),
          ),
      ],
    );
  }

  /// Bandeau de la catégorie : sa couleur, son icône, son nom.
  Widget band(double height, {double size = 22, bool icon = true}) {
    final text = categoryName;
    return Container(
      key: const Key('badge-art-band'),
      height: height,
      color: color,
      alignment: Alignment.center,
      padding: EdgeInsets.symmetric(horizontal: mm(3)),
      child: text == null
          ? null
          : Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (icon) ...[
                  Icon(
                    badgeCategoryIcon(data.category),
                    color: onColor,
                    size: size * 1.05,
                  ),
                  SizedBox(width: mm(2)),
                ],
                Flexible(
                  child: Text(
                    text,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontFamily: 'Nunito',
                      fontWeight: FontWeight.w900,
                      fontSize: size,
                      color: onColor,
                      letterSpacing: size * 0.08,
                    ),
                  ),
                ),
              ],
            ),
    );
  }

  /// Pastille de la catégorie (designs sans bandeau).
  Widget pill(double size, {Color? background, Color? foreground}) {
    final text = categoryName;
    if (text == null) return const SizedBox.shrink();
    final bg = background ?? color;
    return Container(
      padding: EdgeInsets.symmetric(horizontal: mm(3), vertical: mm(1)),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(mm(10)),
      ),
      child: Text(
        text,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: TextStyle(
          fontFamily: 'Nunito',
          fontWeight: FontWeight.w900,
          fontSize: size,
          color: foreground ?? _onColor(bg),
          letterSpacing: size * 0.06,
        ),
      ),
    );
  }

  /// Fente pour le cordon (repère d'impression), centrée en haut.
  Widget slot({Color color = const Color(0x55022445)}) => Positioned(
    top: mm(card ? 2.5 : 4),
    left: (w - mm(card ? 11 : 14)) / 2,
    child: Container(
      width: mm(card ? 11 : 14),
      height: mm(card ? 2.6 : 3.4),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(mm(2)),
        border: Border.all(color: color, width: mm(0.35)),
      ),
    ),
  );

  /// Sceau d'authenticité holographique (désactivable).
  Widget seal(double side) => Container(
    key: const Key('badge-art-seal'),
    width: side,
    height: side,
    decoration: const BoxDecoration(
      shape: BoxShape.circle,
      gradient: SweepGradient(
        colors: [
          Color(0xFF6EE7D2),
          Color(0xFF7AA7FF),
          Color(0xFFF59AD8),
          Color(0xFFF7D774),
          Color(0xFF6EE7D2),
        ],
      ),
      boxShadow: [BoxShadow(color: Color(0x33000000), blurRadius: 3)],
    ),
    child: Container(
      margin: EdgeInsets.all(side * 0.14),
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: const Color(0xCCFFFFFF), width: side * 0.05),
      ),
      child: Icon(Icons.check_rounded, color: _white, size: side * 0.5),
    ),
  );

  /// Photo avec le sceau posé sur son coin bas droit.
  Widget photoWithSeal(
    double width,
    double height, {
    _PhotoShape shape = _PhotoShape.rounded,
    Color? border,
    double borderMm = 0.8,
  }) {
    final picture = photo(
      width,
      height,
      shape: shape,
      border: border,
      borderMm: borderMm,
    );
    if (!hasSeal) return picture;
    final side = mm(card ? 8 : 12);
    return Stack(
      clipBehavior: Clip.none,
      children: [
        picture,
        Positioned(right: -side * 0.45, bottom: -side * 0.2, child: seal(side)),
      ],
    );
  }
}

enum _PhotoShape { rounded, circle, square }
