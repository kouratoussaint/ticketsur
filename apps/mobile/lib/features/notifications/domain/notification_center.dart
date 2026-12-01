import 'package:flutter/foundation.dart' show immutable;

/// Notification reçue, relue pour le centre de notifications (ADR 0061).
@immutable
final class AppNotification {
  const new({
    required this.id,
    required this.title,
    required this.body,
    required this.createdAt,
    this.route,
    this.personal = false,
  });

  /// Lit une ligne de `my_notifications`.
  factory fromJson(Map<String, Object?> json) => AppNotification(
    id: (json['id']! as num).toInt(),
    title: json['title']! as String,
    body: (json['body'] as String?) ?? '',
    route: json['route'] as String?,
    createdAt: DateTime.parse(json['created_at']! as String).toUtc(),
    personal: json['personal'] == true,
  );

  final int id;
  final String title;
  final String body;

  /// Page interne ouverte au toucher (`null` ou « / » : aucune).
  final String? route;
  final DateTime createdAt;

  /// Message adressé au compte (sinon : annonce ou sujet de l'appareil).
  final bool personal;
}

/// Notifications des 30 derniers jours du compte et de l'appareil.
abstract interface class NotificationCenterRepository {
  /// [topics] : sujets d'événements et de villes de l'appareil.
  Future<List<AppNotification>> list(Set<String> topics);
}
