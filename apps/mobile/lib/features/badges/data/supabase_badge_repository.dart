import 'dart:async';
import 'dart:io' show SocketException;
import 'dart:math' show Random;
import 'dart:typed_data';

import 'package:supabase_flutter/supabase_flutter.dart' as supabase;
import 'package:ticketsur/core/image_upload.dart';
import 'package:ticketsur/design_system/image_rules.dart';
import 'package:ticketsur/features/badges/domain/badge.dart';
import 'package:ticketsur/features/badges/domain/badge_custom_design.dart';
import 'package:ticketsur/features/billing/domain/billing_block.dart';

/// [BadgeRepository] adossé aux fonctions de la migration 7200 et à
/// l'espace privé `badge-photos` (ADR 0062).
class SupabaseBadgeRepository implements BadgeRepository {
  new(this._client, {Random? random}) : _random = random ?? Random.secure();

  final supabase.SupabaseClient _client;
  final Random _random;

  static const _photos = 'badge-photos';
  static const _designs = 'badge-designs';

  /// Limite de l'espace des designs importés (5 Mo).
  static const int maxDesignBytes = 5 * 1024 * 1024;

  /// Durée des adresses signées des photos (une heure).
  static const int _signedSeconds = 3600;

  /// Limite de l'espace des photos (2 Mo).
  static const int maxPhotoBytes = 2 * 1024 * 1024;

  Future<T> _guard<T>(Future<T> Function() body) async {
    try {
      return await body().timeout(const Duration(seconds: 30));
    } on Object catch (error) {
      throw mapBadgeError(error);
    }
  }

  Map<String, Object?> _map(Object? value) =>
      Map<String, Object?>.from(value! as Map);

  @override
  Future<BadgeSetup> setup(String eventId) => _guard(() async {
    final json = await _client.rpc<Map<String, dynamic>>(
      'event_badge_setup',
      params: {'p_event_id': eventId},
    );
    return BadgeSetup.fromJson(withBadgeDesignUrls(json, designImageUrl));
  });

  @override
  Future<List<AccessBadge>> badges(String eventId) => _guard(() async {
    final rows = await _client.rpc<List<dynamic>>(
      'event_access_badges',
      params: {'p_event_id': eventId},
    );
    final maps = [for (final row in rows) _map(row)];
    final paths = {
      for (final row in maps)
        if (row['photo_path'] case final String path) path,
    }.toList();
    final urls = <String, String>{};
    if (paths.isNotEmpty) {
      try {
        final results = await _client.storage
            .from(_photos)
            .createSignedUrlsResult(paths, _signedSeconds);
        for (final result in results) {
          if (result case supabase.SignedUrlSuccess(
            :final path,
            :final signedUrl,
          )) {
            urls[path] = signedUrl;
          }
        }
      } on Object {
        // Sans adresses : initiales à la place des photos.
      }
    }
    return [
      for (final row in maps)
        AccessBadge.fromJson(row, photoUrl: urls[row['photo_path']]),
    ];
  });

  @override
  Future<BadgeStats> stats(String eventId) => _guard(() async {
    final json = await _client.rpc<Object?>(
      'event_badge_stats',
      params: {'p_event_id': eventId},
    );
    return BadgeStats.fromJson(
      json is Map ? Map<String, Object?>.from(json) : const {},
    );
  });

  @override
  Future<List<BadgeQr>> exportQr(List<String> badgeIds) => _guard(() async {
    final rows = await _client.rpc<List<dynamic>>(
      'export_access_badges',
      params: {'p_badge_ids': badgeIds},
    );
    return [
      for (final row in rows)
        BadgeQr.fromJson(Map<String, Object?>.from(row as Map)),
    ];
  });

  @override
  Future<List<BadgePassage>> passages(String badgeId) => _guard(() async {
    final rows = await _client.rpc<List<dynamic>>(
      'access_badge_passages',
      params: {'p_badge_id': badgeId},
    );
    return [
      for (final row in rows.map(_map))
        (
          id: row['passage_id']! as String,
          at: DateTime.parse(row['server_time']! as String).toUtc(),
          day: BadgeDay.tryParse(row['passage_day'])!,
          number: (row['passage_number']! as num).toInt(),
          checkpoint: row['checkpoint_name'] as String?,
        ),
    ];
  });

  @override
  Future<BadgeCategory> createCategory(
    String eventId, {
    required String name,
    required String color,
    bool photoRequired = false,
    BadgeDay? validFrom,
    BadgeDay? validUntil,
  }) => _guard(() async {
    final row = await _client.rpc<Map<String, dynamic>>(
      'create_badge_category',
      params: {
        'p_event_id': eventId,
        'p_name': name,
        'p_color': color,
        'p_photo_required': photoRequired,
        'p_valid_from': validFrom?.wire,
        'p_valid_until': validUntil?.wire,
      },
    );
    return BadgeCategory.fromJson(row);
  });

  @override
  Future<BadgeCategory> updateCategory(
    String categoryId, {
    required String name,
    required String color,
    required bool photoRequired,
    BadgeDay? validFrom,
    BadgeDay? validUntil,
  }) => _guard(() async {
    final row = await _client.rpc<Map<String, dynamic>>(
      'update_badge_category',
      params: {
        'p_category_id': categoryId,
        'p_name': name,
        'p_color': color,
        'p_photo_required': photoRequired,
        'p_valid_from': validFrom?.wire,
        'p_valid_until': validUntil?.wire,
      },
    );
    return BadgeCategory.fromJson(row);
  });

  @override
  Future<void> deleteCategory(String categoryId) => _guard(() async {
    await _client.rpc<Object?>(
      'delete_badge_category',
      params: {'p_category_id': categoryId},
    );
  });

  @override
  Future<String> uploadPhoto({
    required String organizationId,
    required String eventId,
    required BadgePhoto photo,
  }) => _guard(() async {
    if (photo.bytes.length > maxPhotoBytes) throw BadgeFailure.photoTooLarge;
    final name = List.generate(
      24,
      (_) => _random.nextInt(16).toRadixString(16),
    ).join();
    final path = '$organizationId/$eventId/$name.jpg';
    await uploadWithThumbnail(
      _client.storage.from(_photos),
      path,
      PreparedImage(
        bytes: photo.bytes,
        mimeType: 'image/jpeg',
        thumbnail: photo.thumbnail,
      ),
    );
    return path;
  });

  @override
  Future<String?> photoUrl(String path) async {
    try {
      return await _client.storage
          .from(_photos)
          .createSignedUrl(path, _signedSeconds)
          .timeout(const Duration(seconds: 20));
    } on Object {
      return null;
    }
  }

  @override
  Future<List<CreatedBadge>> create(String eventId, List<BadgeDraft> badges) =>
      _guard(() async {
        final rows = await _client.rpc<List<dynamic>>(
          'create_access_badges',
          params: {
            'p_event_id': eventId,
            'p_badges': [for (final badge in badges) badge.toJson()],
          },
        );
        return [for (final row in rows.map(_map)) _created(row)];
      });

  CreatedBadge _created(Map<String, Object?> row) => (
    id: row['badge_id']! as String,
    number: (row['badge_number']! as num).toInt(),
    reference: row['public_reference']! as String,
  );

  @override
  Future<void> update(String badgeId, BadgeChanges changes) => _guard(() async {
    await _client.rpc<Object?>(
      'update_access_badge',
      params: {'p_badge_id': badgeId, 'p_data': changes},
    );
  });

  @override
  Future<void> setPhoto(String badgeId, String? path) => _guard(() async {
    await _client.rpc<Object?>(
      'set_access_badge_photo',
      params: {'p_badge_id': badgeId, 'p_path': path},
    );
  });

  @override
  Future<int> revoke(List<String> badgeIds, {String? reason}) =>
      _guard(() async {
        var revoked = 0;
        // 500 badges au plus par appel.
        for (var start = 0; start < badgeIds.length; start += 500) {
          final count = await _client.rpc<int>(
            'revoke_access_badges',
            params: {
              'p_badge_ids': badgeIds.sublist(
                start,
                (start + 500).clamp(0, badgeIds.length),
              ),
              'p_reason': reason,
            },
          );
          revoked += count;
        }
        return revoked;
      });

  @override
  Future<CreatedBadge> reissue(String badgeId, {String? reason}) =>
      _guard(() async {
        final rows = await _client.rpc<List<dynamic>>(
          'reissue_access_badge',
          params: {'p_badge_id': badgeId, 'p_reason': reason},
        );
        return _created(_map(rows.single));
      });

  @override
  Future<BadgeCopyResult> copy(
    List<String> badgeIds,
    String targetEventId, {
    Map<String, String>? categoryMap,
  }) => _guard(() async {
    var copied = 0;
    var skipped = 0;
    for (var start = 0; start < badgeIds.length; start += 500) {
      final json = await _client.rpc<Map<String, dynamic>>(
        'copy_access_badges',
        params: {
          'p_badge_ids': badgeIds.sublist(
            start,
            (start + 500).clamp(0, badgeIds.length),
          ),
          'p_target_event_id': targetEventId,
          'p_category_map': categoryMap,
        },
      );
      copied += (json['copied'] as num?)?.toInt() ?? 0;
      skipped += (json['skipped'] as num?)?.toInt() ?? 0;
    }
    return (copied: copied, skipped: skipped);
  });

  @override
  Future<BadgeSetup> saveDesign(
    String eventId, {
    String? categoryId,
    Map<String, Object?>? design,
    Map<String, bool>? fields,
  }) => _guard(() async {
    final json = await _client.rpc<Map<String, dynamic>>(
      'set_badge_design',
      params: {
        'p_event_id': eventId,
        'p_category_id': categoryId,
        'p_design': design,
        'p_fields': fields,
      },
    );
    return BadgeSetup.fromJson(withBadgeDesignUrls(json, designImageUrl));
  });

  @override
  Future<String> uploadDesignImage({
    required String organizationId,
    required Uint8List bytes,
    required String mimeType,
  }) => _guard(() async {
    if (bytes.length > maxDesignBytes) throw BadgeFailure.designImageInvalid;
    final extension = switch (mimeType) {
      'image/png' => 'png',
      'image/jpeg' => 'jpg',
      _ => throw BadgeFailure.designImageInvalid,
    };
    final name = List.generate(
      16,
      (_) => _random.nextInt(16).toRadixString(16),
    ).join();
    final path = '$organizationId/$name.$extension';
    try {
      await _client.storage
          .from(_designs)
          .uploadBinary(
            path,
            bytes,
            fileOptions: supabase.FileOptions(
              contentType: mimeType,
              cacheControl: '31536000',
            ),
          );
    } on supabase.StorageException {
      throw BadgeFailure.designImageInvalid;
    }
    return path;
  });

  @override
  String designImageUrl(String path) =>
      _client.storage.from(_designs).getPublicUrl(path);
}

/// Traduit une erreur PostgREST, Storage ou réseau en [BadgeFailure] ; un
/// blocage du pack ouvre la feuille « Limite atteinte ».
BadgeFailure mapBadgeError(Object error) {
  if (error is BadgeFailure) return error;
  if (error is SocketException ||
      error is TimeoutException ||
      error is supabase.AuthRetryableFetchException) {
    return BadgeFailure.network;
  }
  if (error is supabase.PostgrestException) {
    captureBillingBlock(error);
    return BadgeFailure.fromCode(error.message);
  }
  if (error is supabase.StorageException) return BadgeFailure.photoInvalid;
  return BadgeFailure.unknown;
}
