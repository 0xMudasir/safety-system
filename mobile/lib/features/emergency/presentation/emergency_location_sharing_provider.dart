import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:safetysystem/core/di/core_providers.dart';
import 'package:safetysystem/features/emergency/domain/emergency_location_sharing.dart';
import 'package:safetysystem/features/emergency/emergency_providers.dart';
import 'package:safetysystem/features/emergency/presentation/background_location_notice.dart';
import 'package:safetysystem/features/emergency/presentation/emergency_controller.dart';

/// Shares the location of the emergency going on, every 15 s, also with the
/// app in the background or closed (FR-24, A5.7, D-043). It follows the
/// emergency from the moment it is first read: `bootstrap.dart` reads it
/// once the emergency kept on the phone is restored.
final emergencyLocationSharingProvider = Provider<EmergencyLocationSharing>((
  ref,
) {
  final sharing = EmergencyLocationSharing(
    emergencies: ref.watch(emergencyServiceProvider),
    background: ref.watch(backgroundLocationProvider),
    notice: () => ref.read(backgroundLocationNoticeProvider),
    timers: ref.watch(timerStarterProvider),
    logger: ref.watch(appLoggerProvider),
  );
  ref
    ..onDispose(sharing.dispose)
    ..listen(
      emergencyProvider,
      (_, emergency) => sharing.follow(emergency),
      fireImmediately: true,
    );
  return sharing;
});
