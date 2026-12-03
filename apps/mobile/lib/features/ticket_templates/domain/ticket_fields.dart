import 'package:flutter/foundation.dart' show immutable, mapEquals;
import 'package:ticketsur/features/events/domain/event_setup.dart'
    show EntryPolicy;

/// Informations d'un ticket ou d'une invitation que le promoteur peut
/// afficher ou masquer (ADR 0072, section 5 de la spécification « Impression
/// A4, modèles d'invitation et informations affichées »).
enum TicketField {
  photo('photo'),
  title('title'),
  tagline('tagline'),
  datetime('datetime'),
  venue('venue'),
  categoryName('category_name'),
  price('price'),
  holder('holder'),
  orgLogo('org_logo'),
  orgName('org_name'),
  scanHere('scan_here'),
  number('number'),
  reference('reference'),
  personalNotice('personal_notice'),
  freeText('free_text'),
  formula('formula'),
  entries('entries'),
  invitationMention('invitation_mention'),
  tikeoLogo('tikeo_logo'),
  qr('qr');

  new(this.wireName);

  /// Clé côté serveur.
  final String wireName;

  /// Toujours sur le ticket (titre, logo Tikéo, QR).
  bool get locked =>
      this == TicketField.title ||
      this == TicketField.tikeoLogo ||
      this == TicketField.qr;

  /// Seules informations posées sur un design importé : les autres sont
  /// déjà dans l'image.
  bool get onCustomDesign =>
      this == TicketField.holder ||
      this == TicketField.number ||
      this == TicketField.reference;

  /// Réglables pour les tickets (ordre de l'écran).
  static const List<TicketField> forTickets = [
    photo,
    tagline,
    datetime,
    venue,
    categoryName,
    price,
    holder,
    orgLogo,
    orgName,
    scanHere,
    number,
    reference,
    personalNotice,
    freeText,
  ];

  /// Réglables pour les invitations (ordre de l'écran).
  static const List<TicketField> forInvitations = [
    photo,
    tagline,
    datetime,
    venue,
    holder,
    formula,
    freeText,
    entries,
    categoryName,
    orgLogo,
    orgName,
    invitationMention,
    number,
    reference,
    personalNotice,
  ];

  /// Valeur par défaut (rien de réglé).
  bool defaultFor({required bool invitation}) => switch (this) {
    TicketField.price || TicketField.freeText => false,
    TicketField.personalNotice => invitation,
    _ => true,
  };

  static TicketField? byWire(String name) =>
      values.where((f) => f.wireName == name).firstOrNull;
}

/// Mention libre : 80 caractères au plus ; formule : 120.
const int ticketFreeTextMax = 80;
const int ticketFormulaMax = 120;

/// Réglage enregistré : valeurs choisies (les autres gardent leur valeur
/// par défaut), mention libre et formule d'invitation.
@immutable
final class TicketFields {
  const new({this.values = const {}, this.freeText, this.formula});

  /// Réglage lu (`event_ticket_display`, `my_tickets`) ; `null` si absent.
  static TicketFields? tryParse(Object? json) {
    if (json is! Map) return null;
    String? text(String key) => switch (json[key]) {
      final String value when value.trim().isNotEmpty => value.trim(),
      _ => null,
    };
    return TicketFields(
      values: {
        for (final MapEntry(:key, :value) in json.entries)
          if (TicketField.byWire('$key') case final field? when value is bool)
            field: value,
      },
      freeText: text('free_text_value'),
      formula: text('formula_value'),
    );
  }

  final Map<TicketField, bool> values;
  final String? freeText;

  /// Formule d'invitation ; `null` : formule par défaut.
  final String? formula;

  bool valueOf(TicketField field, {required bool invitation}) =>
      field.locked ||
      (values[field] ?? field.defaultFor(invitation: invitation));

  TicketFields withValue(TicketField field, {required bool shown}) =>
      TicketFields(
        values: {...values, field: shown},
        freeText: freeText,
        formula: formula,
      );

  TicketFields withTexts({String? freeText, String? formula}) => TicketFields(
    values: values,
    freeText: switch (freeText?.trim()) {
      final text? when text.isNotEmpty => text,
      _ => null,
    },
    formula: switch (formula?.trim()) {
      final text? when text.isNotEmpty => text,
      _ => null,
    },
  );

  /// JSON pour `set_ticket_fields` : toutes les valeurs réglables du type
  /// ([invitation]), pour figer le réglage tel qu'il est vu.
  Map<String, Object?> toJson({required bool invitation}) => {
    for (final field
        in invitation ? TicketField.forInvitations : TicketField.forTickets)
      field.wireName: valueOf(field, invitation: invitation),
    'free_text_value': ?freeText,
    'formula_value': ?formula,
  };

  @override
  bool operator ==(Object other) =>
      other is TicketFields &&
      mapEquals(other.values, values) &&
      other.freeText == freeText &&
      other.formula == formula;

  @override
  int get hashCode => Object.hash(
    Object.hashAllUnordered(values.entries.map((e) => (e.key, e.value))),
    freeText,
    formula,
  );
}

/// Ce qu'affiche le ticket d'une catégorie : réglage effectif (catégorie,
/// sinon événement), prix indicatif et règle d'entrée.
@immutable
final class TicketDisplay {
  const new({
    this.fields = const TicketFields(),
    this.invitation = false,
    this.price,
    this.entryPolicy = EntryPolicy.single,
    this.maxEntries,
  });

  /// Ligne `display` de `my_tickets`.
  factory fromJson(Object? json, {required bool invitation}) {
    final map = json is Map ? json : const <String, Object?>{};
    return TicketDisplay(
      fields: TicketFields.tryParse(map['fields']) ?? const TicketFields(),
      invitation: invitation,
      price: (map['price'] as num?)?.toInt(),
      entryPolicy: EntryPolicy.fromWire(map['entry_policy']),
      maxEntries: (map['max_entries'] as num?)?.toInt(),
    );
  }

  final TicketFields fields;
  final bool invitation;
  final int? price;
  final EntryPolicy entryPolicy;
  final int? maxEntries;

  /// Information affichée sur ce ticket. Formule, nombre d'entrées et
  /// mention « INVITATION » ne concernent que les invitations ; le prix
  /// que les tickets ; « Scannez ici » reste sur les invitations.
  bool show(TicketField field) => switch (field) {
    _ when field.locked => true,
    TicketField.formula ||
    TicketField.entries ||
    TicketField.invitationMention when !invitation => false,
    TicketField.price when invitation => false,
    TicketField.price when price == null => false,
    TicketField.scanHere when invitation => true,
    TicketField.freeText when fields.freeText == null => false,
    _ => fields.valueOf(field, invitation: invitation),
  };

  /// Ligne `display` pour le cache de « Mes tickets ».
  Map<String, Object?> toJson() => {
    'fields': fields.toJson(invitation: invitation),
    'price': price,
    'entry_policy': entryPolicy.wireName,
    'max_entries': maxEntries,
  };
}

/// Réglage propre d'une catégorie (`null` : comme l'événement), avec son
/// prix et sa règle d'entrée.
typedef TicketCategoryDisplay = ({
  bool invitation,
  TicketFields? fields,
  int? price,
  EntryPolicy entryPolicy,
  int? maxEntries,
});

/// Réglages d'un événement (`event_ticket_display`).
@immutable
final class TicketDisplaySettings {
  const new({this.tickets, this.invitations, this.categories = const {}});

  factory fromJson(Map<String, Object?> json) => TicketDisplaySettings(
    tickets: TicketFields.tryParse(json['tickets']),
    invitations: TicketFields.tryParse(json['invitations']),
    categories: {
      for (final row in (json['categories'] as List?) ?? const [])
        if (row case {'id': final String id})
          id: (
            invitation: row['invitation'] == true,
            fields: TicketFields.tryParse(row['fields']),
            price: (row['price'] as num?)?.toInt(),
            entryPolicy: EntryPolicy.fromWire(row['entry_policy']),
            maxEntries: (row['max_entries'] as num?)?.toInt(),
          ),
    },
  );

  /// Réglage de l'événement pour les tickets ; `null` : valeurs par défaut.
  final TicketFields? tickets;

  /// Réglage de l'événement pour les invitations.
  final TicketFields? invitations;
  final Map<String, TicketCategoryDisplay> categories;

  /// Réglage de l'événement pour un type.
  TicketFields eventFields({required bool invitation}) =>
      (invitation ? invitations : tickets) ?? const TicketFields();

  /// Ce qu'affiche le ticket d'une catégorie ([invitation] si la catégorie
  /// est inconnue).
  TicketDisplay displayFor(String? categoryId, {bool invitation = false}) {
    final category = categories[categoryId];
    final isInvitation = category?.invitation ?? invitation;
    return TicketDisplay(
      fields: category?.fields ?? eventFields(invitation: isInvitation),
      invitation: isInvitation,
      price: category?.price,
      entryPolicy: category?.entryPolicy ?? EntryPolicy.single,
      maxEntries: category?.maxEntries,
    );
  }
}
