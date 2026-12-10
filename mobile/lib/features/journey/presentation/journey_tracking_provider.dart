import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:safetysystem/core/di/background_location_providers.dart';
import 'package:safetysystem/core/di/core_providers.dart';
import 'package:safetysystem/features/emergency/presentation/emergency_controller.dart';
import 'package:safetysystem/features/journey/domain/journey_tracking.dart';
import 'package:safetysystem/features/journey/journey_providers.dart';
import 'package:safetysystem/features/journey/presentation/active_journey_controller.dart';
import 'package:safetysystem/features/journey/presentation/journey_progress_controller.dart';

/// Tracks and monitors the journey going on, every 15 s, also with the app in
/// the background or closed (FR-15 to FR-19, A5.6, D-046, D-047); its
/// anomalies start safety checks on the emergency controller. It follows the
/// journey from the moment it is first read: `bootstrap.dart` reads it once
/// the journey kept on the phone is restored.
final journeyTrackingProvider = Provider<JourneyTracking>((ref) {
  final tracking = JourneyTracking(
    journeys: ref.watch(journeyServiceProvider),
    background: ref.watch(backgroundLocationKeeperProvider),
    timers: ref.watch(timerStarterProvider),
    startSafetyCheck: (reason, {required journeyId}) => ref
        .read(emergencyProvider.notifier)
        .startSafetyCheck(reason, journeyId: journeyId),
    showProgress: ref.read(journeyProgressProvider.notifier).show,
    logger: ref.watch(appLoggerProvider),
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
