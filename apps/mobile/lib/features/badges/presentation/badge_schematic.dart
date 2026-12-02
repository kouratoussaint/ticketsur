import 'package:material_ui/material_ui.dart';
import 'package:ticketsur/features/badges/domain/badge.dart';

/// Couleurs d'un design (aperçu simplifié ; le rendu final des 13 designs
/// arrive avec l'impression, PR 3).
typedef _Look = ({
  Color background,
  Color header,
  Color text,
  Color headerText,
  bool sideBand,
  bool colorHeader,
});

const Color _night = Color(0xFF022445);
const Color _white = Color(0xFFFFFFFF);
const Color _cream = Color(0xFFFBF5E9);
const Color _black = Color(0xFF111111);
const Color _gold = Color(0xFFE6C463);
const Color _violetNight = Color(0xFF1E1036);

_Look _look(int design) => switch (design) {
  1 => (
    background: _white,
    header: _night,
    text: _night,
    headerText: _white,
    sideBand: false,
    colorHeader: false,
  ),
  2 => (
    background: _white,
    header: _white,
    text: _night,
    headerText: _night,
    sideBand: true,
    colorHeader: false,
  ),
  3 || 11 => (
    background: _white,
    header: _night,
    text: _night,
    headerText: _white,
    sideBand: false,
    colorHeader: true,
  ),
  8 => (
    background: _black,
    header: _black,
    text: _gold,
    headerText: _gold,
    sideBand: false,
    colorHeader: false,
  ),
  9 => (
    background: _white,
    header: _night,
    text: _night,
    headerText: _white,
    sideBand: false,
    colorHeader: false,
  ),
  10 => (
    background: _cream,
    header: _cream,
    text: _night,
    headerText: _night,
    sideBand: false,
    colorHeader: false,
  ),
  12 => (
    background: _violetNight,
    header: _violetNight,
    text: _white,
    headerText: _white,
    sideBand: false,
    colorHeader: false,
  ),
  6 => (
    background: _white,
    header: _white,
    text: _night,
    headerText: _night,
    sideBand: false,
    colorHeader: true,
  ),
  _ => (
    background: _white,
    header: _white,
    text: _night,
    headerText: _night,
    sideBand: false,
    colorHeader: false,
  ),
};

/// Badge A6 schématique : couleurs du design, couleur de la catégorie,
/// informations affichées. [texts] null : vignette sans texte.
class BadgeSchematic extends StatelessWidget {
  const new({
    required this.design,
    required this.color,
    required this.fields,
    this.texts,
    this.width = 200,
    super.key,
  });

  /// Numéro du design (1 à 13).
  final int design;

  /// Couleur de la catégorie.
  final Color color;
  final Map<String, bool> fields;

  /// Textes de l'aperçu : nom, fonction, société, catégorie, validité,
  /// numéro, événement, mention personnelle.
  final ({
    String name,
    String job,
    String company,
    String category,
    String validity,
    String number,
    String event,
    String personal,
  })?
  texts;
  final double width;

  @override
  Widget build(BuildContext context) {
    final look = _look(design);
    final height = width * 148 / 105;
    final unit = width / 105;
    final showColor = fields['category_color'] ?? true;
    final accent = showColor ? color : const Color(0xFF6B7280);
    final headerColor = look.colorHeader ? accent : look.header;
    final headerText = look.colorHeader ? _white : look.headerText;
    final t = texts;
    TextStyle style(double size, Color color, {FontWeight? weight}) =>
        TextStyle(
          fontSize: size * unit,
          height: 1.15,
          color: color,
          fontWeight: weight ?? FontWeight.w600,
        );
    Widget bar(double w, double h, Color c) => Container(
      width: w * unit,
      height: h * unit,
      margin: EdgeInsets.only(top: 2 * unit),
      decoration: BoxDecoration(
        color: c,
        borderRadius: BorderRadius.circular(1.5 * unit),
      ),
    );

    // Texte de l'aperçu, ou trait gris dans une vignette.
    Widget line(String? text, double size, double barWidth, double barHeight) =>
        text != null
        ? Text(
            text,
            style: style(size, look.text),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          )
        : bar(barWidth, barHeight, look.text.withValues(alpha: 0.6));

    final body = <Widget>[
      if (fields['photo'] ?? true)
        Container(
          width: 30 * unit,
          height: 36 * unit,
          margin: EdgeInsets.only(top: 4 * unit),
          decoration: BoxDecoration(
            color: look.text.withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(5 * unit),
            border: Border.all(color: accent, width: 1.2 * unit),
          ),
          child: Icon(
            Icons.person_rounded,
            size: 22 * unit,
            color: look.text.withValues(alpha: 0.5),
          ),
        ),
      SizedBox(height: 4 * unit),
      if (t != null)
        Text(
          t.name,
          textAlign: TextAlign.center,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: style(8, look.text, weight: FontWeight.w800),
        )
      else
        bar(50, 5, look.text),
      if (fields['job_title'] ?? true) line(t?.job, 5.5, 34, 3),
      if (fields['company'] ?? true) line(t?.company, 5, 28, 3),
      const Spacer(),
      Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                if (fields['validity'] ?? true) line(t?.validity, 4.5, 24, 2.5),
                if (fields['number'] ?? true) line(t?.number, 4.5, 12, 2.5),
                if (t != null && (fields['personal_notice'] ?? false))
                  Text(
                    t.personal,
                    style: style(4, look.text),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
              ],
            ),
          ),
          // QR : toujours, sur fond blanc.
          Container(
            width: 26 * unit,
            height: 26 * unit,
            padding: EdgeInsets.all(2.5 * unit),
            color: _white,
            child: const ColoredBox(
              color: _black,
              child: Icon(Icons.qr_code_2_rounded, color: _white),
            ),
          ),
        ],
      ),
      SizedBox(height: 4 * unit),
    ];

    // Dessin d'un badge imprimé : la taille du texte du téléphone ne s'y
    // applique pas.
    return MediaQuery.withNoTextScaling(
      child: SizedBox(
        width: width,
        height: height,
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: look.background,
            borderRadius: BorderRadius.circular(6 * unit),
            border: Border.all(
              color: design == 8 ? _gold : const Color(0xFFDCE3EA),
              width: (design == 8 ? 1.5 : 1) * unit,
            ),
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(6 * unit),
            child: Stack(
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (look.sideBand)
                      Container(width: 18 * unit, color: accent),
                    Expanded(
                      child: Column(
                        children: [
                          // En-tête : fente du cordon, logo, événement.
                          Container(
                            height: (look.colorHeader ? 32 : 26) * unit,
                            color: headerColor,
                            padding: EdgeInsets.symmetric(horizontal: 6 * unit),
                            child: Column(
                              children: [
                                SizedBox(height: 3 * unit),
                                Container(
                                  width: 16 * unit,
                                  height: 2.5 * unit,
                                  decoration: BoxDecoration(
                                    color: headerText.withValues(alpha: 0.5),
                                    borderRadius: BorderRadius.circular(2),
                                  ),
                                ),
                                SizedBox(height: 3 * unit),
                                Row(
                                  children: [
                                    if (fields['logo'] ?? true)
                                      Container(
                                        width: 8 * unit,
                                        height: 8 * unit,
                                        margin: EdgeInsets.only(
                                          right: 3 * unit,
                                        ),
                                        decoration: BoxDecoration(
                                          color: headerText,
                                          shape: BoxShape.circle,
                                        ),
                                      ),
                                    if (fields['event'] ?? true)
                                      Expanded(
                                        child: t != null
                                            ? Text(
                                                t.event,
                                                maxLines: 1,
                                                overflow: TextOverflow.ellipsis,
                                                style: style(5, headerText),
                                              )
                                            : Align(
                                                alignment: Alignment.centerLeft,
                                                child: bar(36, 3, headerText),
                                              ),
                                      ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                          Expanded(
                            child: Padding(
                              padding: EdgeInsets.symmetric(
                                horizontal: 6 * unit,
                              ),
                              child: Column(children: body),
                            ),
                          ),
                          // Bandeau de la catégorie.
                          if ((fields['category_name'] ?? true) ||
                              (fields['category_color'] ?? true))
                            Container(
                              height: 14 * unit,
                              color: accent,
                              alignment: Alignment.center,
                              child:
                                  t != null && (fields['category_name'] ?? true)
                                  ? Text(
                                      t.category.toUpperCase(),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: style(
                                        6.5,
                                        _white,
                                        weight: FontWeight.w800,
                                      ),
                                    )
                                  : null,
                            ),
                        ],
                      ),
                    ),
                  ],
                ),
                if ((fields['seal'] ?? true) &&
                    badgeSealDesigns.contains(design))
                  Positioned(
                    right: 6 * unit,
                    top: (look.colorHeader ? 26 : 20) * unit,
                    child: Container(
                      width: 14 * unit,
                      height: 14 * unit,
                      decoration: const BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: SweepGradient(
                          colors: [
                            Color(0xFF00C9A7),
                            Color(0xFF3B82F6),
                            Color(0xFFEC4899),
                            Color(0xFFE6C463),
                            Color(0xFF00C9A7),
                          ],
                        ),
                      ),
                      child: Icon(
                        Icons.check_rounded,
                        size: 9 * unit,
                        color: _white,
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
