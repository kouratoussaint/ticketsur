import 'dart:typed_data';

import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ticketsur/app/app_locale.dart';
import 'package:ticketsur/design_system/components/controls.dart';
import 'package:ticketsur/design_system/ticketsur_colors.dart';
import 'package:ticketsur/design_system/ticketsur_spacing.dart';
import 'package:ticketsur/design_system/tikeo_tints.dart';
import 'package:ticketsur/features/badges/domain/badge.dart';
import 'package:ticketsur/features/events/domain/event.dart';
import 'package:ticketsur/features/events/domain/event_time.dart';
import 'package:ticketsur/l10n/l10n.dart';

/// Nom affiché d'un badge : celui du titulaire, sinon « Badge n° 12 ».
String badgeTitle(AppLocalizations l10n, AccessBadge badge) =>
    badge.holderName ?? l10n.badgeUnnamed(badge.number);

/// L'événement accepte encore des badges (création, modification).
bool badgesWritable(TicketEvent event) => event.status.isActive;

/// Teinte d'une catégorie : fond de sa couleur, texte blanc.
TikeoTint categoryTint(BadgeCategory? category) {
  final color = badgeColor(category?.color ?? '#374151');
  return TikeoTint(
    background: color,
    icon: TicketSurColors.white,
    text: TicketSurColors.white,
  );
}

/// Pastille d'une catégorie (sa couleur, son nom).
class BadgeCategoryPill extends StatelessWidget {
  const new({required this.category, this.large = false, super.key});

  final BadgeCategory? category;
  final bool large;

  @override
  Widget build(BuildContext context) => TikeoPill(
    label: category?.name ?? context.l10n.badgeCategoryUnknown,
    tint: categoryTint(category),
    large: large,
  );
}

/// Pastille « Révoqué ».
class BadgeRevokedPill extends StatelessWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context) => TikeoPill(
    label: context.l10n.badgeStateRevoked,
    tint: context.tints.red,
    icon: Icons.block_rounded,
  );
}

/// Photo du titulaire (portrait 3:4 arrondi) ou ses initiales.
class BadgeAvatar extends StatelessWidget {
  const new({
    required this.badge,
    this.category,
    this.width = 44,
    this.bytes,
    super.key,
  });

  final AccessBadge? badge;
  final BadgeCategory? category;
  final double width;

  /// Photo locale (pas encore envoyée), prioritaire sur l'adresse.
  final Uint8List? bytes;

  @override
  Widget build(BuildContext context) {
    final height = width / 3 * 4;
    final color = badgeColor(category?.color ?? '#374151');
    final radius = BorderRadius.circular(width / 5);
    final url = badge?.photoUrl;
    final Widget content;
    if (bytes case final bytes?) {
      content = Image.memory(bytes, fit: BoxFit.cover);
    } else if (url != null) {
      // Photo personnelle : mémoire seulement, jamais le cache disque.
      content = Image(
        image: ResizeImage.resizeIfNeeded(
          (width * 3).round(),
          null,
          NetworkImage(url),
        ),
        fit: BoxFit.cover,
        errorBuilder: (context, error, stack) =>
            _Initials(text: badge?.initials ?? '', color: color, width: width),
      );
    } else if (badge != null && badge!.holderName == null) {
      // Badge sans nom : pictogramme à la place des initiales.
      content = ColoredBox(
        color: color.withValues(alpha: 0.14),
        child: Icon(
          Icons.badge_rounded,
          size: width * 0.5,
          color: Theme.of(context).colorScheme.onSurfaceVariant,
        ),
      );
    } else {
      content = _Initials(
        text: badge?.initials ?? '',
        color: color,
        width: width,
      );
    }
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        borderRadius: radius,
        border: Border.all(color: color, width: width > 60 ? 3 : 2),
      ),
      child: ClipRRect(
        borderRadius: radius,
        child: ExcludeSemantics(child: content),
      ),
    );
  }
}

class _Initials extends StatelessWidget {
  const new({required this.text, required this.color, required this.width});

  final String text;
  final Color color;
  final double width;

  @override
  Widget build(BuildContext context) => ColoredBox(
    color: color.withValues(alpha: 0.14),
    child: Center(
      child: Text(
        text.isEmpty ? '?' : text,
        style: TextStyle(
          fontWeight: FontWeight.w800,
          fontSize: width * 0.34,
          color: Theme.of(context).colorScheme.onSurface,
        ),
      ),
    ),
  );
}

String _day(BadgeDay day) => DateFormat.MMMd(appLocaleTag).format(day.date);

/// Période de validité lisible : « Le 12 déc. » ou « Du 12 au 14 déc. ».
String badgeValidityLabel(
  AppLocalizations l10n,
  BadgeDay from,
  BadgeDay until,
) => from == until
    ? l10n.badgeValidOn(_day(from))
    : l10n.badgeValidRange(_day(from), _day(until));

/// Validité d'un badge : la sienne, sinon celle de l'événement.
String badgeValidity(
  AppLocalizations l10n,
  AccessBadge badge,
  BadgeSetup setup,
) => badgeValidityLabel(
  l10n,
  badge.validFrom ?? setup.eventFrom,
  badge.validUntil ?? setup.eventUntil,
);

/// Message lisible d'un échec.
String badgeFailureMessage(AppLocalizations l10n, Object error) =>
    switch (error) {
      BadgeFailure.categoryExists => l10n.badgeErrorCategoryExists,
      BadgeFailure.categoryNameInvalid => l10n.badgeErrorCategoryName,
      BadgeFailure.categoryColorInvalid => l10n.badgeErrorCategoryColor,
      BadgeFailure.categoryInUse => l10n.badgeErrorCategoryInUse,
      BadgeFailure.categoriesLimit => l10n.badgeErrorCategoriesLimit,
      BadgeFailure.categoryNotFound => l10n.badgeErrorCategoryNotFound,
      BadgeFailure.holderRequired => l10n.badgeErrorNameRequired,
      BadgeFailure.holderNameInvalid => l10n.badgeErrorNameTooLong,
      BadgeFailure.phoneInvalid => l10n.badgeErrorPhone,
      BadgeFailure.textTooLong => l10n.badgeErrorTextTooLong,
      BadgeFailure.periodInvalid => l10n.badgeErrorPeriod,
      BadgeFailure.photoInvalid => l10n.badgeErrorPhoto,
      BadgeFailure.photoTooLarge => l10n.badgeErrorPhotoTooLarge,
      BadgeFailure.photoMissing => l10n.badgeErrorPhotoRequired,
      BadgeFailure.designInvalid => l10n.badgeErrorDesignInvalid,
      BadgeFailure.designImageInvalid => l10n.badgeErrorDesignImage,
      BadgeFailure.designFormat => l10n.badgeCustomErrorFormat,
      BadgeFailure.designResolution => l10n.badgeErrorDesignResolution,
      BadgeFailure.designQrTooSmall => l10n.badgeErrorDesignQr,
      BadgeFailure.revoked => l10n.badgeErrorRevoked,
      BadgeFailure.alreadyReissued => l10n.badgeErrorAlreadyReissued,
      BadgeFailure.copySameEvent => l10n.badgeErrorCopySameEvent,
      BadgeFailure.reasonInvalid => l10n.badgeErrorReason,
      BadgeFailure.notFound => l10n.badgeErrorNotFound,
      BadgeFailure.eventLocked => l10n.badgeErrorEventLocked,
      BadgeFailure.billing => l10n.badgeErrorBilling,
      BadgeFailure.maintenance => l10n.badgeErrorMaintenance,
      BadgeFailure.network => l10n.badgeErrorNetwork,
      _ => l10n.badgeErrorUnknown,
    };

/// Demande le motif d'une révocation (motifs proposés ou texte libre).
/// Renvoie `null` si l'utilisateur annule, une chaîne (éventuellement vide)
/// sinon.
Future<String?> askRevokeReason(
  BuildContext context, {
  required String title,
  required String body,
  required String confirmLabel,
}) => showModalBottomSheet<String>(
  context: context,
  useRootNavigator: true,
  isScrollControlled: true,
  showDragHandle: true,
  useSafeArea: true,
  builder: (context) =>
      _ReasonSheet(title: title, body: body, confirmLabel: confirmLabel),
);

class _ReasonSheet extends StatefulWidget {
  const new({
    required this.title,
    required this.body,
    required this.confirmLabel,
  });

  final String title;
  final String body;
  final String confirmLabel;

  @override
  State<_ReasonSheet> createState() => _ReasonSheetState();
}

class _ReasonSheetState extends State<_ReasonSheet> {
  final _reason = TextEditingController();

  @override
  void dispose() {
    _reason.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final suggestions = [
      l10n.badgeReasonLost,
      l10n.badgeReasonStolen,
      l10n.badgeReasonEnded,
    ];
    return Padding(
      padding: EdgeInsets.only(
        left: TicketSurSpacing.md,
        right: TicketSurSpacing.md,
        bottom: MediaQuery.viewInsetsOf(context).bottom + TicketSurSpacing.md,
      ),
      child: SingleChildScrollView(
        key: const Key('badge-reason-sheet'),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(widget.title, style: theme.textTheme.titleLarge),
            const SizedBox(height: TicketSurSpacing.xs),
            Text(widget.body, style: theme.textTheme.bodyMedium),
            const SizedBox(height: TicketSurSpacing.md),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final (index, label) in suggestions.indexed)
                  ActionChip(
                    key: Key('badge-reason-$index'),
                    label: Text(label),
                    onPressed: () => setState(() => _reason.text = label),
                  ),
              ],
            ),
            const SizedBox(height: TicketSurSpacing.sm),
            TextField(
              key: const Key('badge-reason-field'),
              controller: _reason,
              maxLength: 200,
              textCapitalization: TextCapitalization.sentences,
              decoration: InputDecoration(labelText: l10n.badgeReasonLabel),
            ),
            const SizedBox(height: TicketSurSpacing.sm),
            TikeoDangerButton(
              key: const Key('badge-reason-submit'),
              label: widget.confirmLabel,
              icon: Icons.block_rounded,
              onPressed: () => Navigator.of(context).pop(_reason.text.trim()),
            ),
          ],
        ),
      ),
    );
  }
}

/// Feuille de choix d'un événement de la structure (sauf [exclude]).
/// Renvoie l'événement choisi.
Future<TicketEvent?> pickBadgeEvent(
  BuildContext context, {
  required List<TicketEvent> events,
  required String title,
  String? body,
  String? exclude,
  String keyPrefix = 'badges-event',
}) => showModalBottomSheet<TicketEvent>(
  context: context,
  useRootNavigator: true,
  isScrollControlled: true,
  showDragHandle: true,
  useSafeArea: true,
  builder: (context) {
    final theme = Theme.of(context);
    final l10n = context.l10n;
    final choices = events.where((e) => e.id != exclude).toList();
    return SingleChildScrollView(
      key: Key('$keyPrefix-sheet'),
      padding: const EdgeInsets.fromLTRB(
        TicketSurSpacing.md,
        0,
        TicketSurSpacing.md,
        TicketSurSpacing.md,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(title, style: theme.textTheme.titleLarge),
          if (body != null) ...[
            const SizedBox(height: TicketSurSpacing.xs),
            Text(body, style: theme.textTheme.bodyMedium),
          ],
          const SizedBox(height: TicketSurSpacing.sm),
          if (choices.isEmpty)
            Text(
              l10n.badgeNoOtherEvent,
              key: Key('$keyPrefix-none'),
              style: theme.textTheme.bodyLarge,
            ),
          for (final event in choices)
            ListTile(
              key: Key('$keyPrefix-${event.id}'),
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.event_rounded),
              title: Text(event.title),
              subtitle: Text(
                DateFormat.yMMMd(appLocaleTag)
                    .format(wallTimeIn(event.timezone, event.startsAt)),
              ),
              onTap: () => Navigator.of(context).pop(event),
            ),
        ],
      ),
    );
  },
);

/// Deux boutons « Du … » et « Au … » ([onPick] reçoit vrai pour « Du »).
class BadgeDayRange extends StatelessWidget {
  const new({
    required this.from,
    required this.until,
    required this.keyPrefix,
    required this.onPick,
    super.key,
  });

  final BadgeDay from;
  final BadgeDay until;
  final String keyPrefix;
  final ValueChanged<bool> onPick;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final format = DateFormat.yMMMd(appLocaleTag);
    return Padding(
      padding: const EdgeInsets.only(bottom: TicketSurSpacing.sm),
      child: Row(
        children: [
          Expanded(
            child: OutlinedButton.icon(
              key: Key('$keyPrefix-from'),
              style: OutlinedButton.styleFrom(minimumSize: const Size(0, 48)),
              onPressed: () => onPick(true),
              icon: const Icon(Icons.event_rounded),
              label: Text(l10n.badgeFrom(format.format(from.date))),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: OutlinedButton.icon(
              key: Key('$keyPrefix-until'),
              style: OutlinedButton.styleFrom(minimumSize: const Size(0, 48)),
              onPressed: () => onPick(false),
              icon: const Icon(Icons.event_available_rounded),
              label: Text(l10n.badgeUntil(format.format(until.date))),
            ),
          ),
        ],
      ),
    );
  }
}
