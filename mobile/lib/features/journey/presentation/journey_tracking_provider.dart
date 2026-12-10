import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:safetysystem/core/di/background_location_providers.dart';
import 'package:safetysystem/core/di/core_providers.dart';
import 'package:safetysystem/features/journey/domain/journey_tracking.dart';
import 'package:safetysystem/features/journey/journey_providers.dart';
import 'package:safetysystem/features/journey/presentation/active_journey_controller.dart';

/// Tracks the location of the journey going on, every 15 s, also with the
/// app in the background or closed (FR-15, A5.6, D-046). It follows the
/// journey from the moment it is first read: `bootstrap.dart` reads it once
/// the journey kept on the phone is restored.
final journeyTrackingProvider = Provider<JourneyTracking>((ref) {
  final tracking = JourneyTracking(
    journeys: ref.watch(journeyServiceProvider),
    background: ref.watch(backgroundLocationKeeperProvider),
    timers: ref.watch(timerStarterProvider),
  );
  ref
    ..onDispose(tracking.dispose)
    ..listen(
      activeJourneyProvider,
      (_, journeyId) => tracking.follow(journeyId),
      fireImmediately: true,
    );
  return tracking;
});
