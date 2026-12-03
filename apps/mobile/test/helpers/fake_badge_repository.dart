import 'dart:typed_data';

import 'package:ticketsur/features/badges/domain/badge.dart';

/// Catégorie de badges de test.
BadgeCategory badgeCategory({
  String id = 'cat-staff',
  String name = 'Staff',
  String color = '#006B5B',
  bool photoRequired = false,
  BadgeDay? validFrom,
  BadgeDay? validUntil,
}) => BadgeCategory(
  id: id,
  name: name,
  color: color,
  photoRequired: photoRequired,
  validFrom: validFrom,
  validUntil: validUntil,
);

/// Badge de test.
AccessBadge accessBadge({
  String id = 'b1',
  int number = 1,
  String categoryId = 'cat-staff',
  String? holderName = 'Awa Ouédraogo',
  String? jobTitle = 'Régie',
  String? company,
  String? phone,
  String? photoPath,
  BadgeStatus status = BadgeStatus.active,
  String? revokedReason,
  int passages = 0,
  int passagesToday = 0,
  String? replacesId,
}) => AccessBadge(
  id: id,
  number: number,
  reference: 'TB-AAAA-${number.toString().padLeft(4, '2')}',
  categoryId: categoryId,
  holderName: holderName,
  jobTitle: jobTitle,
  company: company,
  phone: phone,
  photoPath: photoPath,
  status: status,
  revokedAt: status == BadgeStatus.revoked
      ? DateTime.utc(2030, 6, 20, 19)
      : null,
  revokedReason: revokedReason,
  passages: passages,
  passagesToday: passagesToday,
  replacesId: replacesId,
);

/// Faux dépôt des badges, piloté par les tests (par événement).
class FakeBadgeRepository implements BadgeRepository {
  new({
    Map<String, List<BadgeCategory>>? categories,
    Map<String, List<AccessBadge>>? badges,
    Map<String, List<BadgePassage>>? passages,
    this.eventFrom = const BadgeDay(2030, 6, 20),
    this.eventUntil = const BadgeDay(2030, 6, 21),
    this.quotaLimit,
  }) : categories = {
         for (final MapEntry(:key, :value) in (categories ?? {}).entries)
           key: [...value],
       },
       badgeLists = {
         for (final MapEntry(:key, :value) in (badges ?? {}).entries)
           key: [...value],
       },
       passageLists = {...?passages};

  final Map<String, List<BadgeCategory>> categories;
  final Map<String, List<AccessBadge>> badgeLists;
  final Map<String, List<BadgePassage>> passageLists;
  final BadgeDay eventFrom;
  final BadgeDay eventUntil;
  int? quotaLimit;

  /// Appels reçus (« create evt 1 », « revoke b1,b2 Perdu »…).
  final List<String> calls = [];

  /// Badges créés et modifications reçues.
  final List<BadgeDraft> created = [];
  final List<(String, BadgeChanges)> updates = [];
  final List<BadgePhoto> uploaded = [];

  /// Échec du prochain appel (lecture ou écriture).
  BadgeFailure? nextFailure;

  int _next = 100;

  void _fail() {
    if (nextFailure case final failure?) {
      nextFailure = null;
      throw failure;
    }
  }

  String? _eventOf(String badgeId) {
    for (final MapEntry(:key, :value) in badgeLists.entries) {
      if (value.any((b) => b.id == badgeId)) return key;
    }
    return null;
  }

  void _replace(String eventId, AccessBadge badge) {
    final list = badgeLists[eventId]!;
    list[list.indexWhere((b) => b.id == badge.id)] = badge;
  }

  AccessBadge _copyWith(
    AccessBadge b, {
    String? categoryId,
    String? holderName,
    String? jobTitle,
    String? company,
    String? phone,
    String? photoPath,
    bool clearPhoto = false,
    BadgeStatus? status,
    String? revokedReason,
  }) => AccessBadge(
    id: b.id,
    number: b.number,
    reference: b.reference,
    categoryId: categoryId ?? b.categoryId,
    holderName: holderName ?? b.holderName,
    jobTitle: jobTitle ?? b.jobTitle,
    company: company ?? b.company,
    phone: phone ?? b.phone,
    photoPath: clearPhoto ? null : photoPath ?? b.photoPath,
    validFrom: b.validFrom,
    validUntil: b.validUntil,
    status: status ?? b.status,
    revokedAt: status == BadgeStatus.revoked
        ? DateTime.utc(2030, 6, 20, 21)
        : b.revokedAt,
    revokedReason: revokedReason ?? b.revokedReason,
    passages: b.passages,
    passagesToday: b.passagesToday,
    replacesId: b.replacesId,
    copiedFromId: b.copiedFromId,
  );

  @override
  Future<BadgeSetup> setup(String eventId) async {
    calls.add('setup $eventId');
    _fail();
    final list = badgeLists[eventId] ?? const [];
    return BadgeSetup(
      eventFrom: eventFrom,
      eventUntil: eventUntil,
      categories: [
        for (final c in categories[eventId] ?? const <BadgeCategory>[])
          BadgeCategory(
            id: c.id,
            name: c.name,
            color: c.color,
            photoRequired: c.photoRequired,
            validFrom: c.validFrom,
            validUntil: c.validUntil,
            design: c.design,
            fields: c.fields,
            badges: list
                .where((b) => b.categoryId == c.id && b.isActive)
                .length,
            revoked: list
                .where((b) => b.categoryId == c.id && !b.isActive)
                .length,
          ),
      ],
      design: eventDesign,
      fields: eventFields,
      quotaLimit: quotaLimit,
      customDesign: customDesign,
      quotaUsed: list.where((b) => b.isActive).length,
    );
  }

  @override
  Future<List<AccessBadge>> badges(String eventId) async {
    calls.add('badges $eventId');
    _fail();
    return [...?badgeLists[eventId]];
  }

  @override
  Future<List<BadgePassage>> passages(String badgeId) async {
    calls.add('passages $badgeId');
    _fail();
    return [...?passageLists[badgeId]];
  }

  @override
  Future<BadgeCategory> createCategory(
    String eventId, {
    required String name,
    required String color,
    bool photoRequired = false,
    BadgeDay? validFrom,
    BadgeDay? validUntil,
  }) async {
    calls.add('createCategory $eventId $name $color $photoRequired');
    _fail();
    final list = categories.putIfAbsent(eventId, () => []);
    if (list.any((c) => c.name.toLowerCase() == name.toLowerCase())) {
      throw BadgeFailure.categoryExists;
    }
    final category = BadgeCategory(
      id: 'cat-${_next++}',
      name: name,
      color: color,
      photoRequired: photoRequired,
      validFrom: validFrom,
      validUntil: validUntil,
    );
    list.add(category);
    return category;
  }

  @override
  Future<BadgeCategory> updateCategory(
    String categoryId, {
    required String name,
    required String color,
    required bool photoRequired,
    BadgeDay? validFrom,
    BadgeDay? validUntil,
  }) async {
    calls.add('updateCategory $categoryId $name $color $photoRequired');
    _fail();
    for (final list in categories.values) {
      final index = list.indexWhere((c) => c.id == categoryId);
      if (index >= 0) {
        return list[index] = BadgeCategory(
          id: categoryId,
          name: name,
          color: color,
          photoRequired: photoRequired,
          validFrom: validFrom,
          validUntil: validUntil,
        );
      }
    }
    throw BadgeFailure.categoryNotFound;
  }

  @override
  Future<void> deleteCategory(String categoryId) async {
    calls.add('deleteCategory $categoryId');
    _fail();
    for (final list in categories.values) {
      list.removeWhere((c) => c.id == categoryId);
    }
  }

  @override
  Future<String> uploadPhoto({
    required String organizationId,
    required String eventId,
    required BadgePhoto photo,
  }) async {
    calls.add('uploadPhoto $eventId');
    _fail();
    uploaded.add(photo);
    return '$organizationId/$eventId/photo-${uploaded.length}.jpg';
  }

  /// Design importé compris dans le pack.
  bool customDesign = true;

  /// Images de design envoyées : (structure, type, taille).
  final List<(String, String, int)> designUploads = [];

  @override
  Future<String> uploadDesignImage({
    required String organizationId,
    required Uint8List bytes,
    required String mimeType,
  }) async {
    calls.add('uploadDesignImage $organizationId');
    _fail();
    designUploads.add((organizationId, mimeType, bytes.length));
    final extension = mimeType == 'image/png' ? 'png' : 'jpg';
    return '$organizationId/design${designUploads.length}abcdef.$extension';
  }

  @override
  String designImageUrl(String path) => 'https://designs.test/$path';

  @override
  Future<String?> photoUrl(String path) async {
    photoRequests.add(path);
    return null;
  }

  /// Photos demandées (adresse signée), dans l'ordre.
  final List<String> photoRequests = [];

  @override
  Future<List<CreatedBadge>> create(
    String eventId,
    List<BadgeDraft> badges,
  ) async {
    calls.add('create $eventId ${badges.length}');
    _fail();
    final list = badgeLists.putIfAbsent(eventId, () => []);
    final result = <CreatedBadge>[];
    for (final draft in badges) {
      created.add(draft);
      final number = list.fold(0, (max, b) => b.number > max ? b.number : max);
      final badge = AccessBadge(
        id: 'b-${_next++}',
        number: number + 1,
        reference: 'TB-NEW2-${(number + 1).toString().padLeft(4, '2')}',
        categoryId: draft.categoryId,
        holderName: draft.holderName,
        jobTitle: draft.jobTitle,
        company: draft.company,
        phone: draft.phone,
        photoPath: draft.photoPath,
        validFrom: draft.validFrom,
        validUntil: draft.validUntil,
      );
      list.add(badge);
      result.add((
        id: badge.id,
        number: badge.number,
        reference: badge.reference,
      ));
    }
    return result;
  }

  @override
  Future<void> update(String badgeId, BadgeChanges changes) async {
    calls.add('update $badgeId ${changes.keys.join(',')}');
    _fail();
    updates.add((badgeId, changes));
    final eventId = _eventOf(badgeId)!;
    final badge = badgeLists[eventId]!.firstWhere((b) => b.id == badgeId);
    _replace(
      eventId,
      _copyWith(
        badge,
        categoryId: changes['category_id'] as String?,
        holderName: changes['holder_name'] as String?,
        jobTitle: changes['job_title'] as String?,
        company: changes['company'] as String?,
        phone: changes['phone'] as String?,
      ),
    );
  }

  @override
  Future<void> setPhoto(String badgeId, String? path) async {
    calls.add('setPhoto $badgeId ${path ?? '-'}');
    _fail();
    final eventId = _eventOf(badgeId)!;
    final badge = badgeLists[eventId]!.firstWhere((b) => b.id == badgeId);
    _replace(
      eventId,
      _copyWith(badge, photoPath: path, clearPhoto: path == null),
    );
  }

  @override
  Future<int> revoke(List<String> badgeIds, {String? reason}) async {
    calls.add('revoke ${badgeIds.join(',')} ${reason ?? '-'}');
    _fail();
    var count = 0;
    for (final id in badgeIds) {
      final eventId = _eventOf(id);
      if (eventId == null) continue;
      final badge = badgeLists[eventId]!.firstWhere((b) => b.id == id);
      if (!badge.isActive) continue;
      _replace(
        eventId,
        _copyWith(badge, status: BadgeStatus.revoked, revokedReason: reason),
      );
      count++;
    }
    return count;
  }

  @override
  Future<CreatedBadge> reissue(String badgeId, {String? reason}) async {
    calls.add('reissue $badgeId ${reason ?? '-'}');
    _fail();
    final eventId = _eventOf(badgeId)!;
    final list = badgeLists[eventId]!;
    if (list.any((b) => b.replacesId == badgeId)) {
      throw BadgeFailure.alreadyReissued;
    }
    final old = list.firstWhere((b) => b.id == badgeId);
    if (old.isActive) {
      _replace(
        eventId,
        _copyWith(
          old,
          status: BadgeStatus.revoked,
          revokedReason: reason ?? 'Badge réémis',
        ),
      );
    }
    final number =
        list.fold(0, (max, b) => b.number > max ? b.number : max) + 1;
    final badge = AccessBadge(
      id: 'b-${_next++}',
      number: number,
      reference: 'TB-RE22-${number.toString().padLeft(4, '2')}',
      categoryId: old.categoryId,
      holderName: old.holderName,
      jobTitle: old.jobTitle,
      company: old.company,
      phone: old.phone,
      photoPath: old.photoPath,
      replacesId: badgeId,
    );
    list.add(badge);
    return (id: badge.id, number: number, reference: badge.reference);
  }

  @override
  Future<BadgeCopyResult> copy(
    List<String> badgeIds,
    String targetEventId, {
    Map<String, String>? categoryMap,
  }) async {
    calls.add('copy ${badgeIds.join(',')} $targetEventId');
    _fail();
    final target = badgeLists.putIfAbsent(targetEventId, () => []);
    var copied = 0;
    var skipped = 0;
    for (final id in badgeIds) {
      if (target.any((b) => b.copiedFromId == id && b.isActive)) {
        skipped++;
        continue;
      }
      final source = badgeLists[_eventOf(id)]!.firstWhere((b) => b.id == id);
      target.add(
        AccessBadge(
          id: 'b-${_next++}',
          number: target.length + 1,
          reference:
              'TB-CP22-${(target.length + 1).toString().padLeft(4, '2')}',
          categoryId: source.categoryId,
          holderName: source.holderName,
          copiedFromId: id,
        ),
      );
      copied++;
    }
    return (copied: copied, skipped: skipped);
  }

  /// Réglages enregistrés : (événement, catégorie, design, informations).
  final List<(String, String?, Map<String, Object?>?, Map<String, bool>?)>
  designs = [];

  /// Passages renvoyés au tableau de bord, par événement.
  final Map<String, BadgeStats> statsByEvent = {};

  @override
  Future<BadgeStats> stats(String eventId) async {
    calls.add('stats $eventId');
    _fail();
    return statsByEvent[eventId] ?? const BadgeStats();
  }

  @override
  Future<List<BadgeQr>> exportQr(List<String> badgeIds) async {
    calls.add('exportQr ${badgeIds.length}');
    _fail();
    return [
      for (final list in badgeLists.values)
        for (final badge in list)
          if (badgeIds.contains(badge.id) && badge.isActive)
            BadgeQr(
              badgeId: badge.id,
              number: badge.number,
              reference: badge.reference,
              token: 'TB1.${badge.number.toString().padLeft(43, 'B')}',
            ),
    ];
  }

  /// Design et informations de l'événement (absents : par défaut).
  Map<String, Object?> eventDesign = const {'kind': 'builtin', 'design': 1};
  Map<String, Object?> eventFields = const {};

  @override
  Future<BadgeSetup> saveDesign(
    String eventId, {
    String? categoryId,
    Map<String, Object?>? design,
    Map<String, bool>? fields,
  }) async {
    calls.add('saveDesign $eventId ${categoryId ?? 'event'}');
    _fail();
    designs.add((eventId, categoryId, design, fields));
    if (categoryId == null) {
      eventDesign = design ?? const {'kind': 'builtin', 'design': 1};
      eventFields = fields ?? const {};
    } else {
      final list = categories[eventId]!;
      final index = list.indexWhere((c) => c.id == categoryId);
      final c = list[index];
      list[index] = BadgeCategory(
        id: c.id,
        name: c.name,
        color: c.color,
        photoRequired: c.photoRequired,
        validFrom: c.validFrom,
        validUntil: c.validUntil,
        design: design,
        fields: fields,
      );
    }
    return await setup(eventId);
  }
}
