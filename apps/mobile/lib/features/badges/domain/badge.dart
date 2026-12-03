import 'dart:typed_data';
import 'dart:ui' show Color;

import 'package:flutter/foundation.dart' show immutable;

/// Couleurs proposées pour une catégorie de badges (versions foncées, texte
/// blanc lisible dessus) : Staff, Presse, Artiste, Prestataire, Sécurité,
/// Ardoise.
const List<String> badgeCategoryColors = [
  '#006B5B',
  '#1F4FB8',
  '#5B21B6',
  '#8A5A00',
  '#B02A37',
  '#374151',
];

/// Couleur d'une catégorie (`#RRGGBB`) ; gris ardoise si illisible.
Color badgeColor(String hex) {
  final value = int.tryParse(hex.replaceFirst('#', ''), radix: 16);
  return Color(0xFF000000 | (value ?? 0x374151));
}

/// Date seule (jour), sans heure ni fuseau.
@immutable
final class BadgeDay implements Comparable<BadgeDay> {
  const new(this.year, this.month, this.day);

  /// Jour d'une date (champs locaux de [date]).
  factory of(DateTime date) => BadgeDay(date.year, date.month, date.day);

  /// Lit « AAAA-MM-JJ ».
  static BadgeDay? tryParse(Object? value) {
    if (value is! String || value.length < 10) return null;
    final parts = value.substring(0, 10).split('-');
    if (parts.length != 3) return null;
    final y = int.tryParse(parts[0]);
    final m = int.tryParse(parts[1]);
    final d = int.tryParse(parts[2]);
    if (y == null || m == null || d == null) return null;
    return BadgeDay(y, m, d);
  }

  final int year;
  final int month;
  final int day;

  /// Date à minuit (heure locale), pour l'affichage.
  DateTime get date => DateTime(year, month, day);

  /// « AAAA-MM-JJ ».
  String get wire =>
      '${year.toString().padLeft(4, '0')}-'
      '${month.toString().padLeft(2, '0')}-${day.toString().padLeft(2, '0')}';

  @override
  int compareTo(BadgeDay other) => wire.compareTo(other.wire);

  @override
  bool operator ==(Object other) => other is BadgeDay && other.wire == wire;

  @override
  int get hashCode => wire.hashCode;

  @override
  String toString() => wire;
}

/// Catégorie de badges d'un événement (Staff, Presse…).
@immutable
final class BadgeCategory {
  const new({
    required this.id,
    required this.name,
    required this.color,
    this.photoRequired = false,
    this.validFrom,
    this.validUntil,
    this.design,
    this.fields,
    this.badges = 0,
    this.revoked = 0,
  });

  factory fromJson(Map<String, Object?> json) => BadgeCategory(
    id: json['id']! as String,
    name: json['name']! as String,
    color: json['color']! as String,
    photoRequired: json['photo_required'] == true,
    validFrom: BadgeDay.tryParse(json['valid_from']),
    validUntil: BadgeDay.tryParse(json['valid_until']),
    design: (json['design'] as Map?)?.cast<String, Object?>(),
    fields: (json['fields'] as Map?)?.cast<String, Object?>(),
    badges: (json['badges'] as num?)?.toInt() ?? 0,
    revoked: (json['revoked'] as num?)?.toInt() ?? 0,
  );

  final String id;
  final String name;

  /// `#RRGGBB`.
  final String color;
  final bool photoRequired;

  /// Validité par défaut des badges ; `null` : dates de l'événement.
  final BadgeDay? validFrom;
  final BadgeDay? validUntil;

  /// Design et informations propres (null : ceux de l'événement).
  final Map<String, Object?>? design;
  final Map<String, Object?>? fields;

  /// Badges actifs et révoqués.
  final int badges;
  final int revoked;
}

/// Réglages des badges d'un événement (`event_badge_setup`).
@immutable
final class BadgeSetup {
  const new({
    required this.eventFrom,
    required this.eventUntil,
    this.categories = const [],
    this.design = const {'kind': 'builtin', 'design': 1},
    this.fields = const {},
    this.quotaLimit,
    this.quotaUsed = 0,
    this.customDesign = true,
  });

  factory fromJson(Map<String, Object?> json) {
    final quota = (json['quota'] as Map?)?.cast<String, Object?>() ?? {};
    return BadgeSetup(
      eventFrom: BadgeDay.tryParse(json['event_from'])!,
      eventUntil: BadgeDay.tryParse(json['event_until'])!,
      categories: [
        for (final row in (json['categories'] as List?) ?? const [])
          BadgeCategory.fromJson(Map<String, Object?>.from(row as Map)),
      ],
      design:
          (json['design'] as Map?)?.cast<String, Object?>() ??
          const {'kind': 'builtin', 'design': 1},
      fields: (json['fields'] as Map?)?.cast<String, Object?>() ?? const {},
      quotaLimit: (quota['limit'] as num?)?.toInt(),
      quotaUsed: (quota['used'] as num?)?.toInt() ?? 0,
      customDesign: json['custom_design'] != false,
    );
  }

  /// Dates de l'événement (fuseau de l'événement).
  final BadgeDay eventFrom;
  final BadgeDay eventUntil;
  final List<BadgeCategory> categories;
  final Map<String, Object?> design;
  final Map<String, Object?> fields;

  /// Badges permis par le pack (null : illimité) et badges non révoqués.
  final int? quotaLimit;
  final int quotaUsed;

  /// Design importé compris dans le pack.
  final bool customDesign;

  BadgeCategory? category(String id) =>
      categories.where((c) => c.id == id).firstOrNull;
}

/// État d'un badge.
enum BadgeStatus {
  active('active'),
  revoked('revoked');

  new(this.wireName);

  final String wireName;

  static BadgeStatus fromWire(Object? value) =>
      value == 'revoked' ? revoked : active;
}

/// Badge d'accès nominatif (`event_access_badges`).
@immutable
final class AccessBadge {
  const new({
    required this.id,
    required this.number,
    required this.reference,
    required this.categoryId,
    this.holderName,
    this.jobTitle,
    this.company,
    this.phone,
    this.photoPath,
    this.photoUrl,
    this.validFrom,
    this.validUntil,
    this.status = BadgeStatus.active,
    this.revokedAt,
    this.revokedReason,
    this.passages = 0,
    this.passagesToday = 0,
    this.lastPassageAt,
    this.replacesId,
    this.copiedFromId,
    this.createdAt,
  });

  factory fromJson(Map<String, Object?> json, {String? photoUrl}) {
    DateTime? time(String key) => switch (json[key]) {
      final String value => DateTime.parse(value).toUtc(),
      _ => null,
    };
    return AccessBadge(
      id: json['id']! as String,
      number: (json['badge_number']! as num).toInt(),
      reference: json['public_reference']! as String,
      categoryId: json['category_id']! as String,
      holderName: json['holder_name'] as String?,
      jobTitle: json['job_title'] as String?,
      company: json['company'] as String?,
      phone: json['holder_phone'] as String?,
      photoPath: json['photo_path'] as String?,
      photoUrl: photoUrl,
      validFrom: BadgeDay.tryParse(json['valid_from']),
      validUntil: BadgeDay.tryParse(json['valid_until']),
      status: BadgeStatus.fromWire(json['status']),
      revokedAt: time('revoked_at'),
      revokedReason: json['revoked_reason'] as String?,
      passages: (json['passages_count'] as num?)?.toInt() ?? 0,
      passagesToday: (json['passages_today'] as num?)?.toInt() ?? 0,
      lastPassageAt: time('last_passage_at'),
      replacesId: json['replaces_badge_id'] as String?,
      copiedFromId: json['copied_from_badge_id'] as String?,
      createdAt: time('created_at'),
    );
  }

  final String id;

  /// Numéro dans l'événement (1, 2, 3…).
  final int number;

  /// `TB-XXXX-XXXX`.
  final String reference;
  final String categoryId;

  /// Nom du titulaire ; `null` : badge sans nom (ADR 0065).
  final String? holderName;
  final String? jobTitle;
  final String? company;
  final String? phone;

  /// Chemin dans l'espace privé `badge-photos`.
  final String? photoPath;

  /// Adresse signée de la photo (durée limitée), si elle a été obtenue.
  final String? photoUrl;

  /// Validité ; `null` : celle de l'événement.
  final BadgeDay? validFrom;
  final BadgeDay? validUntil;
  final BadgeStatus status;
  final DateTime? revokedAt;
  final String? revokedReason;
  final int passages;
  final int passagesToday;
  final DateTime? lastPassageAt;

  /// Badge remplacé (réémission) et badge d'origine (copie).
  final String? replacesId;
  final String? copiedFromId;
  final DateTime? createdAt;

  bool get isActive => status == BadgeStatus.active;

  /// Fonction et société, séparées par « · ».
  String? get role {
    final text = [?jobTitle, ?company].join(' · ');
    return text.isEmpty ? null : text;
  }

  /// Initiales du titulaire (vide pour un badge sans nom).
  String get initials => (holderName ?? '')
      .trim()
      .split(RegExp(r'\s+'))
      .where((word) => word.isNotEmpty)
      .take(2)
      .map((word) => String.fromCharCode(word.runes.first).toUpperCase())
      .join();
}

/// Passage accepté d'un badge (`access_badge_passages`).
typedef BadgePassage = ({
  String id,
  DateTime at,
  BadgeDay day,
  int number,
  String? checkpoint,
});

/// Données d'un badge à créer.
@immutable
final class BadgeDraft {
  const new({
    required this.categoryId,
    this.holderName,
    this.jobTitle,
    this.company,
    this.phone,
    this.photoPath,
    this.validFrom,
    this.validUntil,
  });

  final String categoryId;

  /// Nom du titulaire ; `null` : badge sans nom.
  final String? holderName;
  final String? jobTitle;
  final String? company;
  final String? phone;
  final String? photoPath;
  final BadgeDay? validFrom;
  final BadgeDay? validUntil;

  Map<String, Object?> toJson() => {
    'category_id': categoryId,
    'holder_name': ?holderName,
    'job_title': ?jobTitle,
    'company': ?company,
    'phone': ?phone,
    'photo_path': ?photoPath,
    'valid_from': ?validFrom?.wire,
    'valid_until': ?validUntil?.wire,
  };
}

/// Modification d'un badge : seuls les champs présents changent ; une
/// valeur `null` efface le champ.
typedef BadgeChanges = Map<String, Object?>;

/// Badge créé (numéro et référence).
typedef CreatedBadge = ({String id, int number, String reference});

/// Résultat d'une copie vers un autre événement.
typedef BadgeCopyResult = ({int copied, int skipped});

/// Échecs des badges (codes stables du serveur, ADR 0062).
enum BadgeFailure implements Exception {
  categoryExists,
  categoryNameInvalid,
  categoryColorInvalid,
  categoryInUse,
  categoriesLimit,
  categoryNotFound,
  holderRequired,
  holderNameInvalid,
  phoneInvalid,
  textTooLong,
  periodInvalid,
  photoInvalid,
  photoTooLarge,
  photoMissing,
  designInvalid,
  designImageInvalid,
  designFormat,
  designResolution,
  designQrTooSmall,
  revoked,
  alreadyReissued,
  copySameEvent,
  reasonInvalid,
  notFound,
  eventLocked,
  billing,
  maintenance,
  network,
  unknown;

  /// Échec correspondant au code d'une erreur du serveur.
  static BadgeFailure fromCode(String code) => switch (code) {
    'badge_category_exists' => categoryExists,
    'badge_category_name_invalid' => categoryNameInvalid,
    'badge_category_color_invalid' => categoryColorInvalid,
    'badge_category_in_use' => categoryInUse,
    'badge_categories_limit' => categoriesLimit,
    'badge_category_not_found' => categoryNotFound,
    'badge_holder_required' => holderRequired,
    'holder_name_invalid' => holderNameInvalid,
    'holder_phone_invalid' => phoneInvalid,
    'badge_text_too_long' => textTooLong,
    'badge_period_invalid' => periodInvalid,
    'badge_photo_invalid' => photoInvalid,
    'badge_photo_missing' => photoMissing,
    'badge_design_invalid' => designInvalid,
    'badge_design_image_invalid' => designImageInvalid,
    'badge_design_format' => designFormat,
    'badge_design_resolution' => designResolution,
    'badge_design_qr_too_small' => designQrTooSmall,
    'badge_revoked' => revoked,
    'badge_already_reissued' => alreadyReissued,
    'badge_copy_same_event' => copySameEvent,
    'badge_reason_invalid' => reasonInvalid,
    'badge_not_found' || 'event_not_found' => notFound,
    'event_locked' => eventLocked,
    'maintenance' => maintenance,
    _ when code.startsWith('billing_') => billing,
    _ => unknown,
  };
}

/// Photo d'un badge prête à l'envoi (portrait 3:4, réduite).
@immutable
final class BadgePhoto {
  const new({required this.bytes, this.thumbnail});

  /// JPEG principal.
  final Uint8List bytes;

  /// Vignette JPEG.
  final Uint8List? thumbnail;
}

/// Badges d'accès d'un événement (ADR 0062).
abstract interface class BadgeRepository {
  /// Réglages : catégories, design, quota.
  Future<BadgeSetup> setup(String eventId);

  /// Badges de l'événement (avec les adresses signées des photos).
  Future<List<AccessBadge>> badges(String eventId);

  /// Passages acceptés d'un badge, les plus récents d'abord.
  Future<List<BadgePassage>> passages(String badgeId);

  Future<BadgeCategory> createCategory(
    String eventId, {
    required String name,
    required String color,
    bool photoRequired = false,
    BadgeDay? validFrom,
    BadgeDay? validUntil,
  });

  Future<BadgeCategory> updateCategory(
    String categoryId, {
    required String name,
    required String color,
    required bool photoRequired,
    BadgeDay? validFrom,
    BadgeDay? validUntil,
  });

  Future<void> deleteCategory(String categoryId);

  /// Envoie une photo dans le dossier de l'événement ; renvoie son chemin.
  Future<String> uploadPhoto({
    required String organizationId,
    required String eventId,
    required BadgePhoto photo,
  });

  /// Adresse signée d'une photo (lecture, une heure).
  Future<String?> photoUrl(String path);

  Future<List<CreatedBadge>> create(String eventId, List<BadgeDraft> badges);

  Future<void> update(String badgeId, BadgeChanges changes);

  Future<void> setPhoto(String badgeId, String? path);

  /// Révoque des badges ; renvoie le nombre de badges révoqués.
  Future<int> revoke(List<String> badgeIds, {String? reason});

  Future<CreatedBadge> reissue(String badgeId, {String? reason});

  Future<BadgeCopyResult> copy(
    List<String> badgeIds,
    String targetEventId, {
    Map<String, String>? categoryMap,
  });

  /// Passages des badges pour le tableau de bord (`event_badge_stats`).
  Future<BadgeStats> stats(String eventId);

  /// QR des badges actifs (1 à 200) pour l'impression et l'envoi ; refusé
  /// si une catégorie exige une photo absente (`photoMissing`).
  Future<List<BadgeQr>> exportQr(List<String> badgeIds);

  /// Envoie l'image d'un design importé dans le dossier de la structure
  /// (`badge-designs`, PNG ou JPEG, 5 Mo au plus) ; renvoie son chemin.
  Future<String> uploadDesignImage({
    required String organizationId,
    required Uint8List bytes,
    required String mimeType,
  });

  /// Adresse publique de l'image d'un design importé.
  String designImageUrl(String path);

  /// Design et informations affichées de l'événement ([categoryId] null ;
  /// null = design 01, informations par défaut) ou d'une catégorie (null =
  /// ceux de l'événement). Renvoie les réglages à jour.
  Future<BadgeSetup> saveDesign(
    String eventId, {
    String? categoryId,
    Map<String, Object?>? design,
    Map<String, bool>? fields,
  });
}

/// Compteurs de passages (acceptés, personnes distinctes, refus).
typedef BadgeCounts = ({int passages, int people, int refused});

/// Ligne d'un tableau de passages : catégorie ou porte.
typedef BadgeStatsRow = ({
  String id,
  String name,
  String? color,
  int badges,
  int passagesToday,
  int peopleToday,
  int passages,
});

/// Passages des badges d'un événement (tableau de bord, ADR 0068) : séparés
/// des entrées du public ; jamais de nom ni de QR.
@immutable
final class BadgeStats {
  const new({
    this.badges = 0,
    this.revoked = 0,
    this.today = (passages: 0, people: 0, refused: 0),
    this.total = (passages: 0, people: 0, refused: 0),
    this.lastPassageAt,
    this.categories = const [],
    this.doors = const [],
  });

  factory fromJson(Map<String, Object?> json) {
    int n(Object? value) => value is num ? value.toInt() : 0;
    BadgeCounts counts(Object? value) {
      final map = value is Map ? value : const <Object?, Object?>{};
      return (
        passages: n(map['passages']),
        people: n(map['people']),
        refused: n(map['refused']),
      );
    }

    List<BadgeStatsRow> rows(Object? value) => [
      for (final row in value is List ? value : const [])
        if (row is Map)
          (
            id: '${row['id']}',
            name: '${row['name'] ?? ''}',
            color: row['color'] as String?,
            badges: n(row['badges']),
            passagesToday: n(row['passages_today']),
            peopleToday: n(row['people_today']),
            passages: n(row['passages']),
          ),
    ];

    return BadgeStats(
      badges: n(json['badges']),
      revoked: n(json['revoked']),
      today: counts(json['today']),
      total: counts(json['total']),
      lastPassageAt: switch (json['last_passage_at']) {
        final String value => DateTime.tryParse(value)?.toUtc(),
        _ => null,
      },
      categories: rows(json['categories']),
      doors: rows(json['doors']),
    );
  }

  /// Badges actifs et révoqués.
  final int badges;
  final int revoked;
  final BadgeCounts today;
  final BadgeCounts total;
  final DateTime? lastPassageAt;
  final List<BadgeStatsRow> categories;
  final List<BadgeStatsRow> doors;

  /// Rien à montrer : aucun badge ni aucun passage.
  bool get isEmpty => badges == 0 && total.passages == 0;
}

/// QR d'un badge actif (`export_access_badges`). Le jeton est un secret au
/// porteur : [toString] le masque.
@immutable
final class BadgeQr {
  const new({
    required this.badgeId,
    required this.number,
    required this.reference,
    required this.token,
  });

  factory fromJson(Map<String, Object?> json) => BadgeQr(
    badgeId: json['badge_id']! as String,
    number: (json['badge_number']! as num).toInt(),
    reference: json['public_reference']! as String,
    token: json['qr_token']! as String,
  );

  final String badgeId;
  final int number;
  final String reference;

  /// « TB1.… », à mettre seulement dans le QR.
  final String token;

  @override
  String toString() => 'BadgeQr($reference, TB1.***)';
}

/// Informations affichées réglables (section 7 de la spécification), dans
/// l'ordre de l'écran, avec leur valeur par défaut. Nom et QR : toujours.
const Map<String, bool> badgeDefaultFields = {
  'photo': true,
  'job_title': true,
  'company': true,
  'category_name': true,
  'category_color': true,
  'validity': true,
  'number': true,
  'event': true,
  'logo': true,
  'personal_notice': false,
  'seal': true,
};

/// Informations d'un réglage enregistré (valeurs par défaut complétées).
Map<String, bool> badgeFieldsOf(Map<String, Object?>? fields) => {
  for (final MapEntry(:key, :value) in badgeDefaultFields.entries)
    key: switch (fields?[key]) {
      final bool stored => stored,
      _ => value,
    },
};

/// Numéro du design Tikéo (1 à 13), `null` pour un design importé.
int? badgeDesignNumber(Map<String, Object?>? design) =>
    design?['kind'] == 'custom'
    ? null
    : switch (design?['design']) {
        final num n when n >= 1 && n <= 13 => n.toInt(),
        _ => 1,
      };

/// Designs qui portent le sceau d'authenticité.
const Set<int> badgeSealDesigns = {1, 2, 3, 4, 6, 9, 11, 12};
