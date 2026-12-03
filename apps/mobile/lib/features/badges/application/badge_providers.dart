import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show FutureProviderFamily;
import 'package:ticketsur/features/badges/application/badge_photo.dart';
import 'package:ticketsur/features/badges/domain/badge.dart';
import 'package:ticketsur/features/events/application/cover_picker.dart';

/// Dépôt des badges (Supabase au démarrage, faux en test).
final badgeRepositoryProvider = Provider<BadgeRepository>(
  (ref) => throw UnimplementedError(
    'badgeRepositoryProvider doit être surchargé dans ProviderScope.',
  ),
);

/// Réglages des badges d'un événement (catégories, quota).
final FutureProviderFamily<BadgeSetup, String> badgeSetupProvider =
    FutureProvider.autoDispose.family<BadgeSetup, String>(
      (ref, eventId) => ref.read(badgeRepositoryProvider).setup(eventId),
      retry: (retryCount, error) => null,
    );

/// Badges d'un événement.
final FutureProviderFamily<List<AccessBadge>, String> eventBadgesProvider =
    FutureProvider.autoDispose.family<List<AccessBadge>, String>(
      (ref, eventId) => ref.read(badgeRepositoryProvider).badges(eventId),
      retry: (retryCount, error) => null,
    );

/// Passages acceptés d'un badge.
final FutureProviderFamily<List<BadgePassage>, String> badgePassagesProvider =
    FutureProvider.autoDispose.family<List<BadgePassage>, String>(
      (ref, badgeId) => ref.read(badgeRepositoryProvider).passages(badgeId),
      retry: (retryCount, error) => null,
    );

/// Passages des badges d'un événement pour le tableau de bord (ADR 0068).
final FutureProviderFamily<BadgeStats, String> eventBadgeStatsProvider =
    FutureProvider.autoDispose.family<BadgeStats, String>(
      (ref, eventId) => ref.read(badgeRepositoryProvider).stats(eventId),
      retry: (retryCount, error) => null,
    );

/// Relit les réglages et les badges d'un événement après une modification.
void refreshBadges(WidgetRef ref, String eventId) {
  ref
    ..invalidate(badgeSetupProvider(eventId))
    ..invalidate(eventBadgesProvider(eventId));
}

/// Sélecteur de la photo d'un badge (image_picker en vrai, faux en test).
final badgePhotoPickerProvider = Provider<CoverPicker>(
  (ref) =>
      (source) => pickImage(source, maxDimension: 1600),
);

/// Découpe et compression de la photo (isolat en vrai, immédiat en test).
final badgePhotoPreparerProvider =
    Provider<Future<BadgePhoto> Function(Uint8List bytes, BadgeCrop crop)>(
      (ref) => prepareBadgePhoto,
    );
