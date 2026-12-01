import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ticketsur/features/auth/application/auth_providers.dart';
import 'package:ticketsur/features/notifications/application/event_topics.dart';
import 'package:ticketsur/features/notifications/domain/notification_center.dart';
import 'package:ticketsur/features/organizations/application/organization_providers.dart';

/// Dépôt du centre de notifications (Supabase au démarrage, faux en test).
final notificationCenterRepositoryProvider =
    Provider<NotificationCenterRepository>(
      (ref) => throw UnimplementedError(
        'notificationCenterRepositoryProvider doit être surchargé.',
      ),
    );

/// Sujets d'événements et de villes de l'appareil (gardés par
/// [eventTopicsProvider]) : leurs messages vont aussi au centre.
Set<String> deviceNotificationTopics(Ref ref) => {
  ...?ref.read(sharedPreferencesProvider).getStringList(eventTopicsPreference),
};

/// Notifications des 30 derniers jours (relues à l'ouverture du centre, à
/// l'arrivée d'un message et au retour dans l'app).
final FutureProvider<List<AppNotification>> notificationsProvider =
    FutureProvider<List<AppNotification>>((ref) async {
      // Compte changé : autre liste.
      ref.watch(currentUserProvider.select((user) => user.value?.id));
      return await ref
          .read(notificationCenterRepositoryProvider)
          .list(deviceNotificationTopics(ref));
    });

/// Ce que le compte (ou l'appareil sans compte) a déjà vu ou effacé, gardé
/// sur l'appareil : `seen` (lu jusqu'à), `cleared` (effacé jusqu'à).
typedef InboxMarks = ({DateTime? seen, DateTime? cleared});

class NotificationInbox extends Notifier<InboxMarks> {
  String get _scope => ref.read(currentUserProvider).value?.id ?? 'appareil';

  @override
  InboxMarks build() {
    ref.watch(currentUserProvider.select((user) => user.value?.id));
    final prefs = ref.read(sharedPreferencesProvider);
    DateTime? read(String key) => switch (prefs.getString('$key.$_scope')) {
      final String at => DateTime.tryParse(at)?.toUtc(),
      _ => null,
    };
    return (
      seen: read('notifications.seen'),
      cleared: read('notifications.cleared'),
    );
  }

  Future<void> _save(String key, DateTime at) => ref
      .read(sharedPreferencesProvider)
      .setString('$key.$_scope', at.toUtc().toIso8601String());

  /// Tout ce qui est arrivé jusqu'à [at] est lu.
  Future<void> markSeen(DateTime at) async {
    if (state.seen case final seen? when !at.isAfter(seen)) return;
    state = (seen: at, cleared: state.cleared);
    await _save('notifications.seen', at);
  }

  /// Efface la liste jusqu'à [at] (les suivantes s'afficheront).
  Future<void> clear(DateTime at) async {
    state = (seen: at, cleared: at);
    await _save('notifications.cleared', at);
    await _save('notifications.seen', at);
  }
}

final NotifierProvider<NotificationInbox, InboxMarks>
notificationInboxProvider = NotifierProvider<NotificationInbox, InboxMarks>(
  NotificationInbox.new,
);

/// Notifications affichées (après « Tout effacer »).
List<AppNotification> visibleNotifications(
  List<AppNotification> all,
  InboxMarks marks,
) => [
  for (final n in all)
    if (marks.cleared == null || n.createdAt.isAfter(marks.cleared!)) n,
];

/// Nombre de notifications non lues (point de la cloche).
final Provider<int> unreadNotificationsProvider = Provider<int>((ref) {
  final all = ref.watch(notificationsProvider).value ?? const [];
  final marks = ref.watch(notificationInboxProvider);
  return visibleNotifications(
    all,
    marks,
  ).where((n) => marks.seen == null || n.createdAt.isAfter(marks.seen!)).length;
});
