import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ticketsur/design_system/components/controls.dart';
import 'package:ticketsur/design_system/ticketsur_spacing.dart';
import 'package:ticketsur/design_system/widgets/toaster.dart';
import 'package:ticketsur/features/badges/domain/badge.dart';
import 'package:ticketsur/features/badges/presentation/artwork/badge_artwork.dart';
import 'package:ticketsur/features/badges/presentation/badge_print.dart';
import 'package:ticketsur/features/badges/presentation/badge_widgets.dart';
import 'package:ticketsur/features/ticket_send/application/send_providers.dart';
import 'package:ticketsur/features/ticket_send/domain/ticket_sender.dart';
import 'package:ticketsur/features/tickets/application/ticket_providers.dart';
import 'package:ticketsur/features/tickets/domain/ticket_delivery.dart';
import 'package:ticketsur/features/tickets/domain/ticket_holder.dart';
import 'package:ticketsur/l10n/l10n.dart';

/// Sortie choisie dans la feuille B8.
enum BadgeOutput { a6, cr80, image }

/// Feuille « Imprimer ou envoyer » (B8) pour une sélection de badges :
/// PDF A6 (4 par A4) ou CR80 (9 par A4), ou une image par badge envoyée par
/// WhatsApp, SMS ou partagée.
Future<void> showBadgePrintSheet(
  BuildContext context, {
  required BadgePrintJob job,
  BadgeOutput initial = BadgeOutput.a6,
}) => showModalBottomSheet<void>(
  context: context,
  useRootNavigator: true,
  isScrollControlled: true,
  builder: (_) => _BadgePrintSheet(job: job, initial: initial),
);

class _BadgePrintSheet extends ConsumerStatefulWidget {
  const new({required this.job, required this.initial});

  final BadgePrintJob job;
  final BadgeOutput initial;

  @override
  ConsumerState<_BadgePrintSheet> createState() => _BadgePrintSheetState();
}

class _BadgePrintSheetState extends ConsumerState<_BadgePrintSheet> {
  late BadgeOutput _output = widget.initial;
  bool _busy = false;
  String? _sending;
  (int, int)? _progress;
  String? _error;

  List<AccessBadge> get _active => widget.job.active;

  String _message(Object error) {
    final l10n = context.l10n;
    return switch (error) {
      BadgePhotoUnavailable(:final number) => l10n.badgePrintPhotoError(number),
      BadgeDesignUnavailable() => l10n.badgePrintDesignError,
      BadgeFailure.photoMissing => l10n.badgePrintPhotoMissing,
      BadgeFailure() => badgeFailureMessage(l10n, error),
      _ => l10n.badgePrintError,
    };
  }

  Future<void> _pdf() async {
    final format = _output == BadgeOutput.cr80
        ? BadgeFormat.cr80
        : BadgeFormat.a6;
    final l10n = context.l10n;
    final toast = Toaster.of(context);
    final share = ref.read(shareFilesProvider);
    setState(() {
      _busy = true;
      _error = null;
      _progress = (0, _active.length);
    });
    try {
      final bytes = await ref
          .read(badgePrinterProvider)
          .pdf(
            context,
            widget.job,
            format: format,
            onProgress: (done, total) {
              if (mounted) setState(() => _progress = (done, total));
            },
          );
      await share([
        (
          bytes: bytes,
          name: 'Badges-${format.name.toUpperCase()}-${_active.length}.pdf',
          mimeType: 'application/pdf',
        ),
      ], text: widget.job.event.title);
      toast.success(l10n.badgePrintDone, key: const Key('badge-print-done'));
      if (mounted) Navigator.of(context).pop();
    } on Object catch (error) {
      if (mounted) setState(() => _error = _message(error));
    } finally {
      if (mounted) {
        setState(() {
          _busy = false;
          _progress = null;
        });
      }
    }
  }

  Future<void> _send(AccessBadge badge, DeliveryChannel? channel) async {
    final l10n = context.l10n;
    final toast = Toaster.of(context);
    final share = ref.read(shareFilesProvider);
    final sender = ref.read(ticketSenderProvider);
    final category =
        badgeCategoryOf(widget.job.setup, badge.categoryId)?.name ??
        l10n.badgeCategoryUnknown;
    final text = l10n.badgeSendMessage(category, widget.job.event.title);
    setState(() {
      _sending = badge.id;
      _error = null;
    });
    try {
      final bytes = await ref
          .read(badgePrinterProvider)
          .image(context, widget.job, badge);
      final name = 'Badge-${badge.reference}.png';
      if (channel == null) {
        await share([
          (bytes: bytes, name: name, mimeType: 'image/png'),
        ], text: text);
        return;
      }
      final outcome = await sender.send(
        channel: channel,
        holder: TicketHolder(name: badge.holderName, phone: badge.phone),
        text: text,
        attachment: (bytes: bytes, name: name, mimeType: 'image/png'),
      );
      switch (outcome) {
        case SendOutcome.opened:
          toast.info(l10n.badgeSendOpened);
        case SendOutcome.appMissing:
          toast.error(l10n.badgeSendAppMissing);
        case SendOutcome.failed:
          toast.error(l10n.badgePrintError);
      }
    } on Object catch (error) {
      if (mounted) setState(() => _error = _message(error));
    } finally {
      if (mounted) setState(() => _sending = null);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final job = widget.job;
    final active = _active;
    final skipped = job.badges.length - active.length;
    final sheets = switch (_output) {
      BadgeOutput.a6 => (active.length / 4).ceil(),
      BadgeOutput.cr80 => (active.length / 9).ceil(),
      BadgeOutput.image => 0,
    };
    final first = active.isEmpty ? null : active.first;
    return Padding(
      padding: EdgeInsets.only(
        left: TicketSurSpacing.md,
        right: TicketSurSpacing.md,
        bottom: MediaQuery.viewInsetsOf(context).bottom + TicketSurSpacing.md,
      ),
      child: SingleChildScrollView(
        key: const Key('badge-print-sheet'),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(l10n.badgePrintTitle, style: theme.textTheme.titleLarge),
            const SizedBox(height: TicketSurSpacing.xs),
            Text(
              l10n.badgePrintCount(active.length),
              key: const Key('badge-print-count'),
              style: theme.textTheme.bodyMedium,
            ),
            if (skipped > 0)
              Text(
                l10n.badgePrintSkipped(skipped),
                key: const Key('badge-print-skipped'),
                style: theme.textTheme.bodySmall,
              ),
            const SizedBox(height: TicketSurSpacing.md),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final (output, label, icon) in [
                  (
                    BadgeOutput.a6,
                    l10n.badgePrintFormatA6,
                    Icons.badge_rounded,
                  ),
                  (
                    BadgeOutput.cr80,
                    l10n.badgePrintFormatCr80,
                    Icons.credit_card_rounded,
                  ),
                  (
                    BadgeOutput.image,
                    l10n.badgePrintFormatImage,
                    Icons.smartphone_rounded,
                  ),
                ])
                  ChoiceChip(
                    key: Key('badge-print-${output.name}'),
                    avatar: Icon(icon, size: 18),
                    label: Text(label),
                    selected: _output == output,
                    onSelected: _busy
                        ? null
                        : (_) => setState(() {
                            _output = output;
                            _error = null;
                          }),
                  ),
              ],
            ),
            if (first != null) ...[
              const SizedBox(height: TicketSurSpacing.md),
              SizedBox(
                height: 220,
                child: ExcludeSemantics(
                  child: FittedBox(
                    key: const Key('badge-print-preview'),
                    child: _Preview(job: job, badge: first, output: _output),
                  ),
                ),
              ),
            ],
            const SizedBox(height: TicketSurSpacing.sm),
            Text(
              switch (_output) {
                BadgeOutput.a6 => l10n.badgePrintA6Info(sheets),
                BadgeOutput.cr80 => l10n.badgePrintCr80Info(sheets),
                BadgeOutput.image => l10n.badgePrintImageInfo,
              },
              key: const Key('badge-print-info'),
              style: theme.textTheme.bodyMedium,
            ),
            if (active.isEmpty) ...[
              const SizedBox(height: TicketSurSpacing.sm),
              Text(
                l10n.badgePrintNone,
                key: const Key('badge-print-none'),
                style: theme.textTheme.bodyMedium,
              ),
            ],
            if (_error case final error?) ...[
              const SizedBox(height: TicketSurSpacing.sm),
              Text(
                error,
                key: const Key('badge-print-error'),
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.error,
                ),
              ),
            ],
            const SizedBox(height: TicketSurSpacing.md),
            if (_output != BadgeOutput.image) ...[
              if (_progress case (final done, final total))
                Padding(
                  padding: const EdgeInsets.only(bottom: TicketSurSpacing.xs),
                  child: Text(
                    l10n.badgePrintProgress(done, total),
                    key: const Key('badge-print-progress'),
                    textAlign: TextAlign.center,
                    style: theme.textTheme.bodySmall,
                  ),
                ),
              TikeoPrimaryButton(
                key: const Key('badge-print-generate'),
                label: l10n.badgePrintGenerate,
                icon: Icons.picture_as_pdf_rounded,
                busy: _busy,
                onPressed: _busy || active.isEmpty
                    ? null
                    : () => unawaited(_pdf()),
              ),
            ] else
              for (final badge in active)
                _SendRow(
                  badge: badge,
                  busy: _sending == badge.id,
                  enabled: _sending == null,
                  onSend: (channel) => unawaited(_send(badge, channel)),
                ),
          ],
        ),
      ),
    );
  }
}

/// Aperçu du premier badge dans la sortie choisie (QR d'exemple).
class _Preview extends StatelessWidget {
  const new({required this.job, required this.badge, required this.output});

  final BadgePrintJob job;
  final AccessBadge badge;
  final BadgeOutput output;

  @override
  Widget build(BuildContext context) {
    final look = badgeLookOf(
      job.setup,
      badgeCategoryOf(job.setup, badge.categoryId),
    );
    final url = badge.photoUrl;
    final data = badgeArtDataOf(
      context.l10n,
      badge: badge,
      setup: job.setup,
      event: job.event,
      photo: url == null ? null : NetworkImage(url),
      logo: job.logo,
    );
    final format = output == BadgeOutput.cr80
        ? BadgeFormat.cr80
        : BadgeFormat.a6;
    final custom = switch (look.custom) {
      final design? => badgeCustomArtOf(design, format),
      null => null,
    };
    return switch (output) {
      BadgeOutput.image => BadgePhoneCard(
        design: look.design,
        custom: custom,
        fields: look.fields,
        data: data,
      ),
      _ => BadgeArtwork(
        design: look.design,
        custom: custom,
        format: format,
        fields: look.fields,
        data: data,
      ),
    };
  }
}

/// Envoi d'un badge en image : WhatsApp ou SMS s'il a un téléphone,
/// partage sinon (ou en plus).
class _SendRow extends StatelessWidget {
  const new({
    required this.badge,
    required this.busy,
    required this.enabled,
    required this.onSend,
  });

  final AccessBadge badge;
  final bool busy;
  final bool enabled;
  final void Function(DeliveryChannel? channel) onSend;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    Widget button(
      String key,
      String label,
      IconData icon,
      DeliveryChannel? c,
    ) => OutlinedButton.icon(
      key: Key('badge-send-${badge.id}-$key'),
      style: OutlinedButton.styleFrom(minimumSize: const Size(0, 44)),
      onPressed: enabled ? () => onSend(c) : null,
      icon: Icon(icon, size: 18),
      label: Text(label),
    );
    return Padding(
      key: Key('badge-send-${badge.id}'),
      padding: const EdgeInsets.only(bottom: TicketSurSpacing.sm),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              BadgeAvatar(badge: badge, width: 32),
              const SizedBox(width: TicketSurSpacing.sm),
              Expanded(
                child: Text(
                  badgeTitle(l10n, badge),
                  style: theme.textTheme.titleSmall,
                ),
              ),
              if (busy)
                const SizedBox.square(
                  dimension: 18,
                  child: CircularProgressIndicator(strokeWidth: 2),
                ),
            ],
          ),
          const SizedBox(height: TicketSurSpacing.xs),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              if (badge.phone != null) ...[
                button(
                  'whatsapp',
                  l10n.badgeSendWhatsapp,
                  Icons.chat_rounded,
                  DeliveryChannel.whatsapp,
                ),
                button(
                  'sms',
                  l10n.badgeSendSms,
                  Icons.sms_rounded,
                  DeliveryChannel.sms,
                ),
              ],
              button('share', l10n.badgeSendShare, Icons.share_rounded, null),
            ],
          ),
          if (badge.phone == null)
            Text(l10n.badgeSendNoPhone, style: theme.textTheme.bodySmall),
        ],
      ),
    );
  }
}
