import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ticketsur/app/app_locale.dart';
import 'package:ticketsur/design_system/ticketsur_colors.dart';
import 'package:ticketsur/design_system/ticketsur_motion.dart';
import 'package:ticketsur/design_system/ticketsur_spacing.dart';
import 'package:ticketsur/design_system/ticketsur_theme.dart';
import 'package:ticketsur/design_system/verdict_colors.dart';
import 'package:ticketsur/features/badges/domain/badge.dart' show badgeColor;
import 'package:ticketsur/features/badges/presentation/badge_widgets.dart'
    show badgeValidityLabel;
import 'package:ticketsur/features/events/domain/event_setup.dart'
    show EntryPolicy;
import 'package:ticketsur/features/scanner/application/scan_providers.dart';
import 'package:ticketsur/features/scanner/domain/scan_verdict.dart';
import 'package:ticketsur/features/scanner/presentation/verdict_copy.dart';
import 'package:ticketsur/l10n/l10n.dart';

/// Écran plein page d'un verdict serveur (S23 à S26).
///
/// Trois signaux redondants portent le sens — couleur, icône, mot — pour
/// rester lisibles en plein soleil et pour les agents daltoniens. Le verdict
/// est annoncé à TalkBack dès son affichage.
class ScanVerdictView extends StatelessWidget {
  const new({
    required this.verdict,
    required this.onNext,
    this.onRetry,
    this.eventUtcOffset = Duration.zero,
    super.key,
  });

  final ScanVerdict verdict;

  /// Réarme le scanner pour le ticket suivant.
  final VoidCallback onNext;

  /// Rejoue la MÊME requête (même `request_id`) pour un état indéterminé.
  final VoidCallback? onRetry;

  /// Décalage UTC du fuseau de l'événement, pour afficher les heures.
  final Duration eventUtcOffset;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final kind = verdict.kind;
    final colors = context.verdictColors;
    final background = colors.background(kind);
    final foreground = colors.foreground(kind);
    final textTheme = Theme.of(context).textTheme;
    // Encart des détails : éclairci sous un texte foncé, assombri sous un
    // texte clair, pour que le contraste ne baisse jamais.
    final card = foreground.computeLuminance() > 0.5
        ? const Color(0x24000000)
        : const Color(0x3DFFFFFF);

    final isBadge = verdict.isBadge;
    final badge = verdict.badge;
    final title = verdictTitle(l10n, kind, badge: isBadge);
    final reason = verdictReason(l10n, verdict.result, badge: isBadge);
    // Badge d'accès (B9, B10) : identité dans une carte, puis le passage du
    // jour, la révocation ou la période de validité.
    final showPhoto = verdict.result == ScanResult.accepted;
    final identity = badge == null
        ? const <String>[]
        : [_badgeName(l10n, badge), ?_badgeJob(badge), ?badge.category];
    final details = isBadge
        ? _badgeDetails(l10n, kind)
        : <String>[
            if (verdict.holderName case final name?) l10n.verdictHolder(name),
            ?_passLine(l10n),
            ?_firstPassage(l10n),
            if (verdict.publicReference case final reference?)
              [l10n.verdictReference(reference), ?verdict.category].join(' · '),
            if (kind == VerdictKind.indeterminate)
              l10n.verdictIndeterminateAdvice,
          ];
    final iconSize = badge == null ? 148.0 : 88.0;

    return Material(
      color: background,
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(TicketSurSpacing.lg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: Semantics(
                  liveRegion: true,
                  container: true,
                  label: [title, reason, ...identity, ...details].join('. '),
                  child: ExcludeSemantics(
                    child: Center(
                      child: SingleChildScrollView(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            _PopIn(
                              child: Container(
                                width: iconSize,
                                height: iconSize,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: card,
                                  border: Border.all(
                                    color: foreground,
                                    width: 4,
                                  ),
                                ),
                                child: Icon(
                                  _icon(kind),
                                  size: iconSize * 0.65,
                                  color: foreground,
                                ),
                              ),
                            ),
                            const SizedBox(height: TicketSurSpacing.lg),
                            Text(
                              title,
                              key: const Key('verdict-title'),
                              textAlign: TextAlign.center,
                              style: textTheme.headlineLarge?.copyWith(
                                color: foreground,
                              ),
                            ),
                            const SizedBox(height: TicketSurSpacing.sm),
                            Text(
                              reason,
                              key: const Key('verdict-reason'),
                              textAlign: TextAlign.center,
                              style: textTheme.titleLarge?.copyWith(
                                color: foreground,
                              ),
                            ),
                            if (badge != null) ...[
                              const SizedBox(height: TicketSurSpacing.lg),
                              _BadgeIdentityCard(
                                badge: badge,
                                name: _badgeName(l10n, badge),
                                job: _badgeJob(badge),
                                showPhoto: showPhoto,
                              ),
                            ],
                            if (details.isNotEmpty) ...[
                              const SizedBox(height: TicketSurSpacing.lg),
                              DecoratedBox(
                                key: const Key('verdict-details'),
                                decoration: BoxDecoration(
                                  color: card,
                                  borderRadius: BorderRadius.circular(
                                    TicketSurRadii.md,
                                  ),
                                ),
                                child: Padding(
                                  padding: const EdgeInsets.all(
                                    TicketSurSpacing.md,
                                  ),
                                  child: Column(
                                    children: [
                                      for (final (i, line)
                                          in details.indexed) ...[
                                        if (i > 0)
                                          const SizedBox(
                                            height: TicketSurSpacing.xs,
                                          ),
                                        Text(
                                          line,
                                          textAlign: TextAlign.center,
                                          style: textTheme.titleMedium
                                              ?.copyWith(color: foreground),
                                        ),
                                      ],
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              if (kind == VerdictKind.indeterminate && onRetry != null) ...[
                _VerdictButton(
                  key: const Key('verdict-retry'),
                  label: l10n.verdictRetry,
                  onPressed: onRetry!,
                  foreground: foreground,
                  background: background,
                  filled: true,
                ),
                const SizedBox(height: TicketSurSpacing.sm),
              ],
              _VerdictButton(
                key: const Key('verdict-next'),
                label: l10n.verdictNextScan,
                onPressed: onNext,
                foreground: foreground,
                background: background,
                filled: kind != VerdictKind.indeterminate || onRetry == null,
              ),
            ],
          ),
        ),
      ),
    );
  }

  static String _badgeName(AppLocalizations l10n, BadgeScan badge) =>
      badge.holderName ??
      (badge.number == null
          ? l10n.historyBadge
          : l10n.badgeUnnamed(badge.number!));

  static String? _badgeJob(BadgeScan badge) {
    final job = [?badge.jobTitle, ?badge.company].join(' · ');
    return job.isEmpty ? null : job;
  }

  /// Lignes d'un verdict de badge : passage du jour, révocation (date,
  /// motif, consigne) ou période de validité, puis la référence.
  List<String> _badgeDetails(AppLocalizations l10n, VerdictKind kind) {
    final badge = verdict.badge;
    final result = verdict.result;
    final checkpoint = verdict.checkpointLabel;
    final from = badge?.validFrom;
    final until = badge?.validUntil;
    return [
      if (badge?.passage case final passage? when result == ScanResult.accepted)
        switch (checkpoint) {
          final checkpoint? => l10n.verdictBadgePassageAt(passage, checkpoint),
          null => l10n.verdictBadgePassage(passage),
        },
      if (result == ScanResult.revoked) ...[
        if (badge?.revokedAt case final at?)
          l10n.verdictBadgeRevokedAt(
            DateFormat.MMMd(appLocaleTag)
                .format(at.toUtc().add(eventUtcOffset)),
            formatEventTime(at, eventUtcOffset: eventUtcOffset),
          ),
        if (badge?.revokedReason case final reason?)
          l10n.verdictBadgeRevokedReason(reason),
        l10n.verdictBadgeRevokedAdvice,
      ],
      if (result == ScanResult.expired) ...[
        if (from != null && until != null)
          badgeValidityLabel(l10n, from, until),
        l10n.verdictBadgeExpiredAdvice,
      ],
      if (badge?.publicReference case final reference?)
        switch (badge!.number) {
          final number? => l10n.verdictBadgeReference(reference, number),
          null => l10n.verdictReference(reference),
        },
      if (kind == VerdictKind.indeterminate) l10n.verdictIndeterminateAdvice,
    ];
  }

  /// Compteur d'un pass : « Entrée 2 sur 3 », « Pass journalier · jour 2 »…
  String? _passLine(AppLocalizations l10n) {
    final entries = verdict.entries;
    if (entries == null) return null;
    final accepted = verdict.result == ScanResult.accepted;
    return switch (entries.policy) {
      EntryPolicy.perDay =>
        accepted
            ? l10n.verdictPassDay(entries.used)
            : l10n.verdictPassDayUsed(entries.used),
      EntryPolicy.limited when entries.max != null =>
        accepted
            ? (entries.exhausted
                  ? l10n.verdictPassLastEntry(entries.used, entries.max!)
                  : l10n.verdictPassEntry(entries.used, entries.max!))
            : l10n.verdictPassExhausted(entries.max!),
      _ => null,
    };
  }

  String? _firstPassage(AppLocalizations l10n) {
    final first = verdict.firstValidatedAt;
    if (first == null || verdict.result != ScanResult.alreadyUsed) return null;
    final time = formatEventTime(first, eventUtcOffset: eventUtcOffset);
    final checkpoint = verdict.checkpointLabel;
    // Pass : heure de la DERNIÈRE entrée (aujourd'hui pour un journalier).
    return switch (verdict.entries?.policy) {
      EntryPolicy.perDay =>
        checkpoint == null
            ? l10n.verdictEnteredToday(time)
            : l10n.verdictEnteredTodayAt(time, checkpoint),
      EntryPolicy.limited =>
        checkpoint == null
            ? l10n.verdictLastEntry(time)
            : l10n.verdictLastEntryAt(time, checkpoint),
      _ =>
        checkpoint == null
            ? l10n.verdictFirstPassage(time)
            : l10n.verdictFirstPassageAt(time, checkpoint),
    };
  }

  static IconData _icon(VerdictKind kind) => switch (kind) {
    VerdictKind.admitted => Icons.check_circle_rounded,
    VerdictKind.refused => Icons.cancel_rounded,
    VerdictKind.indeterminate => Icons.schedule_rounded,
    VerdictKind.verifying => Icons.hourglass_top_rounded,
  };
}

/// Carte d'identité d'un badge lu (B9, B10) : bandeau de la catégorie, grande
/// photo à comparer (badge accepté), nom, fonction et société. Couleurs fixes
/// (carte blanche, texte Nuit), lisibles sur tous les fonds de verdict.
class _BadgeIdentityCard extends StatelessWidget {
  const new({
    required this.badge,
    required this.name,
    required this.job,
    required this.showPhoto,
  });

  final BadgeScan badge;
  final String name;
  final String? job;
  final bool showPhoto;

  static const Color _ink = TicketSurColors.navy;
  static const Color _muted = Color(0xFF3D4F66);

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final textTheme = Theme.of(context).textTheme;
    final color = badgeColor(badge.color ?? '#374151');
    final onBand = _contrast(TicketSurColors.white, color) >= 4.5
        ? TicketSurColors.white
        : _ink;
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 380),
      child: DecoratedBox(
        key: const Key('verdict-badge'),
        decoration: BoxDecoration(
          color: TicketSurColors.white,
          borderRadius: BorderRadius.circular(TicketSurRadii.lg),
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(TicketSurRadii.lg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              ColoredBox(
                color: color,
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: TicketSurSpacing.md,
                    vertical: TicketSurSpacing.sm,
                  ),
                  child: Text(
                    (badge.category ?? l10n.badgeCategoryUnknown).toUpperCase(),
                    key: const Key('verdict-badge-category'),
                    textAlign: TextAlign.center,
                    style: textTheme.titleMedium?.copyWith(
                      color: onBand,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 1.2,
                    ),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(TicketSurSpacing.md),
                child: Column(
                  children: [
                    if (showPhoto) ...[
                      _BadgeScanPhoto(path: badge.photoPath, color: color),
                      const SizedBox(height: TicketSurSpacing.xs),
                      Text(
                        l10n.verdictBadgeCompare,
                        textAlign: TextAlign.center,
                        style: textTheme.bodySmall?.copyWith(color: _muted),
                      ),
                      const SizedBox(height: TicketSurSpacing.sm),
                    ],
                    Text(
                      name,
                      key: const Key('verdict-badge-name'),
                      textAlign: TextAlign.center,
                      style: textTheme.headlineSmall?.copyWith(
                        color: _ink,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    if (job != null) ...[
                      const SizedBox(height: TicketSurSpacing.xxs),
                      Text(
                        job!,
                        key: const Key('verdict-badge-job'),
                        textAlign: TextAlign.center,
                        style: textTheme.titleMedium?.copyWith(color: _muted),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  static double _contrast(Color a, Color b) {
    final la = a.computeLuminance();
    final lb = b.computeLuminance();
    final (hi, lo) = la > lb ? (la, lb) : (lb, la);
    return (hi + 0.05) / (lo + 0.05);
  }
}

/// Photo du titulaire, en grand (portrait 3:4), lue par une adresse signée.
/// Jamais dans le cache disque des images (donnée personnelle).
class _BadgeScanPhoto extends ConsumerWidget {
  const new({required this.path, required this.color});

  final String? path;
  final Color color;

  static const double _width = 168;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final radius = BorderRadius.circular(TicketSurRadii.md);
    Widget placeholder(IconData icon, String? text) => ColoredBox(
      color: const Color(0xFFEEF2F7),
      child: Center(
        child: Padding(
          padding: const EdgeInsets.all(TicketSurSpacing.sm),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 48, color: _BadgeIdentityCard._muted),
              if (text != null) ...[
                const SizedBox(height: TicketSurSpacing.xs),
                Text(
                  text,
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodySmall
                      ?.copyWith(color: _BadgeIdentityCard._ink),
                ),
              ],
            ],
          ),
        ),
      ),
    );
    final Widget content;
    if (path case final path?) {
      content = switch (ref.watch(badgeScanPhotoProvider(path))) {
        AsyncData(value: final url?) => Image(
          key: const Key('verdict-badge-photo-image'),
          image: NetworkImage(url),
          fit: BoxFit.cover,
          errorBuilder: (context, error, stack) => placeholder(
            Icons.broken_image_rounded,
            l10n.verdictBadgePhotoUnavailable,
          ),
        ),
        AsyncLoading() => placeholder(Icons.hourglass_top_rounded, null),
        _ => placeholder(
          Icons.broken_image_rounded,
          l10n.verdictBadgePhotoUnavailable,
        ),
      };
    } else {
      content = placeholder(
        Icons.no_photography_rounded,
        l10n.verdictBadgeNoPhoto,
      );
    }
    return Container(
      key: const Key('verdict-badge-photo'),
      width: _width,
      height: _width / 3 * 4,
      decoration: BoxDecoration(
        borderRadius: radius,
        border: Border.all(color: color, width: 3),
      ),
      child: ClipRRect(borderRadius: radius, child: content),
    );
  }
}

/// Écran neutre affiché entre le décodage du QR et la réponse serveur.
/// Aucune couleur de verdict : l'agent ne doit rien anticiper.
class ScanVerifyingView extends StatelessWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.verdictColors;
    final foreground = colors.foreground(VerdictKind.verifying);
    final textTheme = Theme.of(context).textTheme;
    return Material(
      color: colors.background(VerdictKind.verifying),
      child: Semantics(
        liveRegion: true,
        label: '${l10n.verdictVerifying} ${l10n.verdictVerifyingHint}',
        child: ExcludeSemantics(
          child: Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                SizedBox.square(
                  dimension: 56,
                  child: CircularProgressIndicator(
                    strokeWidth: 5,
                    color: foreground,
                  ),
                ),
                const SizedBox(height: TicketSurSpacing.lg),
                Text(
                  l10n.verdictVerifying,
                  style: textTheme.headlineMedium?.copyWith(color: foreground),
                ),
                const SizedBox(height: TicketSurSpacing.xs),
                Text(
                  l10n.verdictVerifyingHint,
                  style: textTheme.titleMedium?.copyWith(color: foreground),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _VerdictButton extends StatelessWidget {
  const new({
    required this.label,
    required this.onPressed,
    required this.foreground,
    required this.background,
    required this.filled,
    super.key,
  });

  final String label;
  final VoidCallback onPressed;
  final Color foreground;
  final Color background;
  final bool filled;

  @override
  Widget build(BuildContext context) {
    const size = Size.fromHeight(kScannerActionHeight);
    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(TicketSurRadii.md),
    );
    final textStyle = Theme.of(context).textTheme.titleMedium;
    // Bouton plein = couleurs inversées du verdict : le contraste reste celui
    // de la paire texte/fond déjà vérifiée.
    return filled
        ? FilledButton(
            onPressed: onPressed,
            style: FilledButton.styleFrom(
              minimumSize: size,
              shape: shape,
              backgroundColor: foreground,
              foregroundColor: background,
              textStyle: textStyle,
            ),
            child: Text(label),
          )
        : OutlinedButton(
            onPressed: onPressed,
            style: OutlinedButton.styleFrom(
              minimumSize: size,
              shape: shape,
              foregroundColor: foreground,
              side: BorderSide(color: foreground, width: 2),
              textStyle: textStyle,
            ),
            child: Text(label),
          );
  }
}

/// Petit rebond de l'icône du verdict (180 ms). La couleur plein écran et le
/// mot s'affichent sans attendre : l'animation ne retarde jamais le verdict.
class _PopIn extends StatelessWidget {
  const new({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    if (TicketSurMotion.reduced(context)) return child;
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0.6, end: 1),
      duration: const Duration(milliseconds: 180),
      curve: Curves.easeOutBack,
      builder: (context, scale, child) =>
          Transform.scale(scale: scale, child: child),
      child: child,
    );
  }
}
