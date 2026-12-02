import 'package:flutter/foundation.dart' show immutable;

/// Contenu d'un QR Tikéo : `TS1.` (ticket) ou `TB1.` (badge d'accès,
/// ADR 0062) suivi de 43 caractères base64url (256 bits aléatoires générés
/// par le serveur).
///
/// Le jeton est un secret au porteur : [toString] le masque pour qu'il ne
/// fuite jamais dans les journaux, les rapports de crash ou l'analytique.
@immutable
final class TicketQrPayload {
  const new _(this.token);

  static final RegExp _format = RegExp(r'^T[SB]1\.[A-Za-z0-9_-]{43}$');

  /// Jeton complet, à n'envoyer qu'au serveur de validation.
  final String token;

  /// QR d'un badge d'accès (`TB1.`) plutôt que d'un ticket.
  bool get isBadge => token.startsWith('TB1.');

  /// Retourne le jeton si [raw] a le format Tikéo, sinon `null`.
  ///
  /// Un QR étranger (URL, Wi-Fi, autre billetterie) est écarté localement,
  /// sans appel réseau ; il ne produit jamais de verdict positif.
  static TicketQrPayload? tryParse(String? raw) {
    final value = raw?.trim();
    if (value == null || !_format.hasMatch(value)) return null;
    return TicketQrPayload._(value);
  }

  @override
  bool operator ==(Object other) =>
      other is TicketQrPayload && other.token == token;

  @override
  int get hashCode => token.hashCode;

  @override
  String toString() => 'TicketQrPayload(${token.substring(0, 4)}***)';
}
