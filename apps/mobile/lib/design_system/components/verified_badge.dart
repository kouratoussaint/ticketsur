import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:ticketsur/design_system/ticketsur_spacing.dart';
import 'package:ticketsur/design_system/tikeo_tints.dart';
import 'package:ticketsur/l10n/l10n.dart';

/// Badge « Structure vérifiée » (ADR 0059) : coche à côté du nom d'une
/// structure ; un appui explique ce que le badge garantit.
class VerifiedBadge extends StatelessWidget {
  const new({this.size = 20, super.key});

  final double size;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Semantics(
      button: true,
      label: l10n.verifiedBadgeLabel,
      child: Tooltip(
        message: l10n.verifiedBadgeLabel,
        child: InkResponse(
          radius: size,
          onTap: () => unawaited(showVerifiedInfo(context)),
          child: Padding(
            padding: const EdgeInsets.all(2),
            child: Icon(
              Icons.verified_rounded,
              size: size,
              color: context.tints.blue.icon,
              semanticLabel: l10n.verifiedBadgeLabel,
            ),
          ),
        ),
      ),
    );
  }
}

/// Ce que signifie le badge.
Future<void> showVerifiedInfo(BuildContext context) =>
    showModalBottomSheet<void>(
      context: context,
      useRootNavigator: true,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (context) {
        final l10n = context.l10n;
        final textTheme = Theme.of(context).textTheme;
        return SafeArea(
          child: SingleChildScrollView(
            key: const Key('verified-info'),
            padding: const EdgeInsets.fromLTRB(
              TicketSurSpacing.lg,
              0,
              TicketSurSpacing.lg,
              TicketSurSpacing.lg,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(
                      Icons.verified_rounded,
                      color: context.tints.blue.icon,
                      size: 28,
                    ),
                    const SizedBox(width: TicketSurSpacing.sm),
                    Expanded(
                      child: Text(
                        l10n.verifiedBadgeLabel,
                        style: textTheme.titleMedium,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: TicketSurSpacing.sm),
                Text(l10n.verifiedInfoBody, style: textTheme.bodyMedium),
              ],
            ),
          ),
        );
      },
    );
