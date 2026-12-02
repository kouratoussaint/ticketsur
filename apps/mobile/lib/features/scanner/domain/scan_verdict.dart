import 'package:ticketsur/design_system/verdict_colors.dart';
import 'package:ticketsur/features/badges/domain/badge.dart' show BadgeDay;
import 'package:ticketsur/features/events/domain/event_setup.dart'
    show EntryPolicy;

/// Compteur d'un pass à plusieurs entrées (champ facultatif `entries`).
final class PassEntries {
  const new({required this.policy, required this.used, this.max});

  /// Lit `entries` ; `null` pour un ticket à entrée unique ou une forme
  /// inattendue (l'écran garde alors son affichage habituel).
  static PassEntries? fromJson(Object? json) {
    if (json is! Map<String, Object?>) return null;
    final policy = EntryPolicy.fromWire(json['policy']);
    final used = json['used'];
    if (policy == EntryPolicy.single || used is! num) return null;
    final max = json['max'];
    return PassEntries(
      policy: policy,
      used: used.toInt(),
      max: max is num ? max.toInt() : null,
    );
  }

  /// [EntryPolicy.perDay] ou [EntryPolicy.limited].
  final EntryPolicy policy;

  /// Entrées utilisées, celle-ci comprise si elle vient d'être acceptée.
  final int used;

  /// Entrées autorisées d'un pass [EntryPolicy.limited].
  final int? max;

  /// Plus aucune entrée possible (pass limité).
  bool get exhausted => max != null && used >= max!;
}

/// Badge d'accès lu au scan (champ `badge` d'une réponse `kind: badge`,
/// ADR 0062) : ce que le contrôleur compare au porteur.
final class BadgeScan {
  const new({
    this.publicReference,
    this.number,
    this.holderName,
    this.jobTitle,
    this.company,
    this.category,
    this.color,
    this.photoPath,
    this.validFrom,
    this.validUntil,
    this.passage,
    this.revokedAt,
    this.revokedReason,
  });

  /// Lit `badge` ; `null` si absent (badge inconnu ou d'un autre événement).
  static BadgeScan? fromJson(Object? json) {
    if (json is! Map<String, Object?>) return null;
    int? number(Object? value) => value is num ? value.toInt() : null;
    return BadgeScan(
      publicReference: ScanVerdict._string(json['public_reference']),
      number: number(json['number']),
      holderName: ScanVerdict._string(json['holder_name']),
      jobTitle: ScanVerdict._string(json['job_title']),
      company: ScanVerdict._string(json['company']),
      category: ScanVerdict._string(json['category']),
      color: ScanVerdict._string(json['color']),
      photoPath: ScanVerdict._string(json['photo_path']),
      validFrom: BadgeDay.tryParse(json['valid_from']),
      validUntil: BadgeDay.tryParse(json['valid_until']),
      passage: number(json['passage']),
      revokedAt: ScanVerdict._date(json['revoked_at']),
      revokedReason: ScanVerdict._string(json['revoked_reason']),
    );
  }

  /// Référence imprimée (`TB-XXXX-XXXX`), jamais le jeton.
  final String? publicReference;

  /// Numéro du badge dans l'événement.
  final int? number;

  /// Titulaire (absent pour un badge sans nom, ADR 0065).
  final String? holderName;
  final String? jobTitle;
  final String? company;

  /// Catégorie et sa couleur (`#RRGGBB`).
  final String? category;
  final String? color;

  /// Photo dans le dossier privé `badge-photos` (adresse signée à demander).
  final String? photoPath;

  /// Période de validité (dates de l'événement par défaut).
  final BadgeDay? validFrom;
  final BadgeDay? validUntil;

  /// Numéro du passage du jour (badge accepté).
  final int? passage;

  /// Révocation (badge révoqué).
  final DateTime? revokedAt;
  final String? revokedReason;
}

/// Codes de verdict du contrat `validate_scan` (version 1).
enum ScanResult {
  /// Entrée autorisée, ticket consommé par CETTE requête.
  accepted('accepted', VerdictKind.admitted),

  /// Ticket déjà consommé par une validation antérieure.
  alreadyUsed('already_used', VerdictKind.refused),

  /// Ticket annulé par l'organisateur.
  revoked('revoked', VerdictKind.refused),

  /// Ticket expiré.
  expired('expired', VerdictKind.refused),

  /// Jeton inconnu.
  notFound('not_found', VerdictKind.refused),

  /// Ticket d'un autre événement.
  wrongEvent('wrong_event', VerdictKind.refused),

  /// Agent non autorisé pour cet événement ou cette porte.
  unauthorized('unauthorized', VerdictKind.refused),

  /// Événement fermé au contrôle.
  eventInactive('event_inactive', VerdictKind.refused),

  /// Trop de tentatives : aucun verdict positif.
  rateLimited('rate_limited', VerdictKind.indeterminate),

  /// Résultat encore inconnu : rejouer la même requête.
  pending('pending', VerdictKind.indeterminate),

  /// Serveur injoignable ou réponse inexploitable (produit par le mobile).
  unavailable('unavailable', VerdictKind.indeterminate);

  new(this.wireName, this.kind);

  /// Valeur transmise par le serveur.
  final String wireName;

  /// Nature du verdict pour l'agent.
  final VerdictKind kind;

  /// Retrouve un code à partir de sa valeur serveur, `null` si inconnue.
  static ScanResult? fromWire(Object? value) {
    for (final result in values) {
      if (result.wireName == value) return result;
    }
    return null;
  }
}

/// Verdict d'un scan tel que l'application l'affiche.
///
/// Règle de sûreté : seul un `accepted` valide, de version connue, portant un
/// `validation_id` et répondant à la bonne `request_id` peut devenir
/// [VerdictKind.admitted]. Toute autre réponse inattendue devient
/// [ScanResult.unavailable], donc indéterminée — jamais verte.
final class ScanVerdict {
  /// Crée un verdict (préférer [ScanVerdict.fromServer]).
  const new({
    required this.requestId,
    required this.result,
    this.validationId,
    this.publicReference,
    this.category,
    this.holderName,
    this.firstValidatedAt,
    this.checkpointLabel,
    this.serverTime,
    this.entries,
    this.isBadge = false,
    this.badge,
  });

  /// Verdict produit localement quand le serveur ne répond pas.
  const new unavailable(this.requestId)
    : result = ScanResult.unavailable,
      validationId = null,
      publicReference = null,
      category = null,
      holderName = null,
      firstValidatedAt = null,
      checkpointLabel = null,
      serverTime = null,
      entries = null,
      isBadge = false,
      badge = null;

  /// Interprète la réponse JSON de `validate_scan`.
  factory fromServer(Object? json, {required String expectedRequestId}) {
    if (json is! Map<String, Object?>) {
      return ScanVerdict.unavailable(expectedRequestId);
    }
    final result = ScanResult.fromWire(json['result']);
    final sameRequest = json['request_id'] == expectedRequestId;
    // `unauthorized` sans session est renvoyé sans numéro de version.
    final knownVersion =
        json['version'] == supportedVersion ||
        (json['version'] == null && result == ScanResult.unauthorized);
    if (result == null || !sameRequest || !knownVersion) {
      return ScanVerdict.unavailable(expectedRequestId);
    }

    final validationId = _string(json['validation_id']);
    if (result == ScanResult.accepted && validationId == null) {
      return ScanVerdict.unavailable(expectedRequestId);
    }

    final ticket = json['ticket'];
    final ticketMap = ticket is Map<String, Object?> ? ticket : null;
    return ScanVerdict(
      requestId: expectedRequestId,
      result: result,
      validationId: validationId,
      publicReference: _string(ticketMap?['public_reference']),
      category: _string(ticketMap?['category']),
      holderName: _string(ticketMap?['holder_name']),
      firstValidatedAt: _date(json['first_validated_at']),
      checkpointLabel: _string(json['checkpoint_label']),
      serverTime: _date(json['server_time']),
      entries: PassEntries.fromJson(json['entries']),
      isBadge: json['kind'] == 'badge',
      badge: json['kind'] == 'badge' ? BadgeScan.fromJson(json['badge']) : null,
    );
  }

  /// Version du contrat comprise par cette application.
  static const int supportedVersion = 1;

  /// Identifiant stable de la requête (rejeu idempotent).
  final String requestId;

  /// Code de verdict.
  final ScanResult result;

  /// Identifiant de la validation acceptée.
  final String? validationId;

  /// Référence imprimée du ticket (jamais le jeton).
  final String? publicReference;

  /// Catégorie du ticket.
  final String? category;

  /// Titulaire d'un ticket nominatif (absent sinon, ou serveur ancien).
  final String? holderName;

  /// Heure serveur (UTC) de la première validation effective.
  final DateTime? firstValidatedAt;

  /// Porte de la première validation.
  final String? checkpointLabel;

  /// Heure du serveur au moment de la réponse (UTC).
  final DateTime? serverTime;

  /// Pass à plusieurs entrées : règle et compteur (ADR 0024).
  final PassEntries? entries;

  /// QR d'un badge d'accès (réponse `kind: badge`, ADR 0062).
  final bool isBadge;

  /// Badge lu (absent s'il est inconnu ou d'un autre événement).
  final BadgeScan? badge;

  /// Nature du verdict pour l'agent.
  VerdictKind get kind => result.kind;

  static String? _string(Object? value) =>
      value is String && value.isNotEmpty ? value : null;

  static DateTime? _date(Object? value) =>
      value is String ? DateTime.tryParse(value)?.toUtc() : null;
}
