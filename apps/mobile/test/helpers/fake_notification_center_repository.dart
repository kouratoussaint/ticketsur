import 'package:ticketsur/features/notifications/domain/notification_center.dart';

/// Faux centre de notifications : renvoie [items] (ou lève [failure]) et
/// garde les sujets demandés.
class FakeNotificationCenterRepository implements NotificationCenterRepository {
  new([List<AppNotification>? items]) : items = [...?items];

  List<AppNotification> items;
  Exception? failure;
  final List<Set<String>> calls = [];

  @override
  Future<List<AppNotification>> list(Set<String> topics) async {
    calls.add(topics);
    if (failure case final failure?) throw failure;
    return items;
  }
}

/// Notification de test.
AppNotification appNotification({
  int id = 1,
  String title = 'Réponse du support',
  String body = 'Votre demande a reçu une réponse.',
  String? route = '/support/aaaaaaaa-0000-0000-0000-000000000001',
  DateTime? at,
  bool personal = true,
}) => AppNotification(
  id: id,
  title: title,
  body: body,
  route: route,
  createdAt: at ?? DateTime.utc(2030, 5, 31, 22),
  personal: personal,
);
