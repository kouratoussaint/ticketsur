import 'dart:typed_data';

import 'package:ticketsur/features/events/domain/event.dart';
import 'package:ticketsur/features/events/domain/event_setup.dart'
    show EntryPolicy;
import 'package:ticketsur/features/ticket_templates/domain/ticket_template.dart';

/// Modèles de tickets en mémoire.
class FakeTicketTemplateRepository implements TicketTemplateRepository {
  new({
    Map<String, TicketTemplate>? templates,
    Map<String, TicketArtInfo>? info,
    this.settings = const TicketDisplaySettings(),
  }) : templates = templates ?? {},
       info = info ?? {};

  final Map<String, TicketTemplate> templates;
  final Map<String, TicketArtInfo> info;

  /// Informations affichées (événement et catégories).
  TicketDisplaySettings settings;

  /// Réglages enregistrés : (catégorie, invitation, réglage).
  final List<(String?, bool, TicketFields?)> savedFields = [];

  /// Appels : « save `catégorie` `builtin n|invitation n format|custom|
  /// custom format|default` » (« custom format » : design d'invitation
  /// importé), « upload ».
  final List<String> calls = [];

  /// Échec simulé du prochain enregistrement.
  TemplateFailure? nextFailure;

  @override
  Future<Map<String, TicketTemplate>> forEvent(String eventId) async =>
      Map.of(templates);

  @override
  Future<void> save(String categoryId, TicketTemplate? template) async {
    if (nextFailure case final failure?) {
      nextFailure = null;
      throw failure;
    }
    final kind = switch (template) {
      null => 'default',
      BuiltinTemplate(:final themeId, :final singleFontTitle) =>
        singleFontTitle ? 'builtin $themeId une-police' : 'builtin $themeId',
      InvitationTemplate(:final design, :final format) =>
        'invitation $design ${format.wireName}',
      CustomTemplate(:final format, style: _?) => 'custom ${format.wireName}',
      CustomTemplate() => 'custom',
    };
    calls.add('save $categoryId $kind');
    if (template == null) {
      templates.remove(categoryId);
    } else {
      templates[categoryId] = template;
    }
  }

  @override
  Future<String> uploadImage(
    TicketEvent event,
    Uint8List bytes,
    String mimeType,
  ) async {
    calls.add('upload');
    return '${event.organizationId}/${event.id}/Modele_test.jpg';
  }

  @override
  String imageUrl(String path) => 'https://exemple.test/$path';

  @override
  Future<Map<String, TicketArtInfo>> artInfo(List<String> ticketIds) async => {
    for (final id in ticketIds) id: ?info[id],
  };

  @override
  Future<TicketDisplaySettings> display(String eventId) async => settings;

  @override
  Future<TicketDisplaySettings> saveFields(
    String eventId, {
    required TicketFields? fields,
    String? categoryId,
    bool invitation = false,
  }) async {
    if (nextFailure case final failure?) {
      nextFailure = null;
      throw failure;
    }
    savedFields.add((categoryId, invitation, fields));
    final categories = {...settings.categories};
    if (categoryId != null) {
      final current = categories[categoryId];
      categories[categoryId] = (
        invitation: current?.invitation ?? invitation,
        fields: fields,
        price: current?.price,
        entryPolicy: current?.entryPolicy ?? EntryPolicy.single,
        maxEntries: current?.maxEntries,
      );
    }
    return settings = TicketDisplaySettings(
      tickets: categoryId == null && !invitation ? fields : settings.tickets,
      invitations: categoryId == null && invitation
          ? fields
          : settings.invitations,
      categories: categories,
    );
  }
}
