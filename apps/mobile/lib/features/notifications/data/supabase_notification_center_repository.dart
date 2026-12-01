import 'dart:async';

import 'package:supabase_flutter/supabase_flutter.dart' as supabase;
import 'package:ticketsur/features/notifications/domain/notification_center.dart';

/// [NotificationCenterRepository] adossé à `my_notifications` (migration 7100).
class SupabaseNotificationCenterRepository
    implements NotificationCenterRepository {
  new(this._client);

  final supabase.SupabaseClient _client;

  @override
  Future<List<AppNotification>> list(Set<String> topics) async {
    final rows = await _client
        .rpc<List<dynamic>>(
          'my_notifications',
          params: {'p_topics': topics.toList(), 'p_limit': 100},
        )
        .timeout(const Duration(seconds: 20));
    return [
      for (final row in rows)
        AppNotification.fromJson(Map<String, Object?>.from(row as Map)),
    ];
  }
}
