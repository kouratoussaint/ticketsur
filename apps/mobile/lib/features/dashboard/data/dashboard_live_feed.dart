import 'dart:async';

import 'package:supabase_flutter/supabase_flutter.dart';

/// Ce que dit le canal temps réel d'un tableau de bord (ADR 0060).
enum DashboardLiveEvent {
  /// Canal ouvert : les scans arrivent au fil de l'eau.
  connected,

  /// Canal fermé ou refusé : l'écran revient à l'actualisation régulière.
  disconnected,

  /// Un scan vient d'être enregistré pour l'événement.
  changed,
}

/// Signaux des scans d'un événement. Aucune donnée ne passe par ce canal :
/// l'écran relit `event_dashboard`.
abstract interface class DashboardLiveFeed {
  Stream<DashboardLiveEvent> watch(String eventId);
}

/// Sans temps réel (tests, configuration absente) : rien n'arrive.
final class NoDashboardLiveFeed implements DashboardLiveFeed {
  const new();

  @override
  Stream<DashboardLiveEvent> watch(String eventId) => const Stream.empty();
}

/// Canal privé Supabase Realtime `dashboard:<événement>` : propriétaire et
/// gestionnaires seulement (politique sur `realtime.messages`).
final class SupabaseDashboardLiveFeed implements DashboardLiveFeed {
  new(this._client);

  final SupabaseClient _client;

  @override
  Stream<DashboardLiveEvent> watch(String eventId) {
    RealtimeChannel? channel;
    late final StreamController<DashboardLiveEvent> controller;
    controller = StreamController<DashboardLiveEvent>(
      onListen: () {
        channel = _client
            .channel(
              'dashboard:$eventId',
              opts: const RealtimeChannelConfig(private: true),
            )
            .onBroadcast(
              event: 'scan',
              callback: (_) {
                if (!controller.isClosed) {
                  controller.add(DashboardLiveEvent.changed);
                }
              },
            )
            .subscribe((status, error) {
              if (controller.isClosed) return;
              controller.add(
                status == RealtimeSubscribeStatus.subscribed
                    ? DashboardLiveEvent.connected
                    : DashboardLiveEvent.disconnected,
              );
            });
      },
      onCancel: () async {
        final open = channel;
        channel = null;
        if (open != null) await _client.removeChannel(open);
      },
    );
    return controller.stream;
  }
}
