import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:safetysystem/core/config/app_config.dart';
import 'package:safetysystem/core/database/app_database.dart';
import 'package:safetysystem/core/ids/id_generator.dart';
import 'package:safetysystem/core/logging/app_logger.dart';
import 'package:safetysystem/core/platform/app_foreground.dart';
import 'package:safetysystem/core/platform/device_details.dart';
import 'package:safetysystem/core/platform/phone_access.dart';
import 'package:safetysystem/core/platform/plugin_phone_access.dart';
import 'package:safetysystem/core/time/clock.dart';

/// The build settings. The app's start-up (bootstrap.dart) overrides this with
/// the values it read; tests override it with their own.
final appConfigProvider = Provider<AppConfig>(
  (ref) => throw StateError(
    'appConfigProvider is set at start-up; it was not overridden.',
  ),
);

/// The encrypted local database. The app's start-up opens it and overrides
/// this; tests override it with an in-memory one.
final appDatabaseProvider = Provider<AppDatabase>(
  (ref) => throw StateError(
    'appDatabaseProvider is set at start-up; it was not overridden.',
  ),
);

final clockProvider = Provider<Clock>((ref) => const SystemClock());

final appLoggerProvider = Provider<AppLogger>(
  (ref) => const DeveloperAppLogger(),
);

/// Makes the IDs of the records the phone creates (BR-13).
final idGeneratorProvider = Provider<IdGenerator>(
  (ref) => const UuidIdGenerator(),
);

/// This phone's platform and the app's version, which the backend keeps for
/// the user (API-03).
final deviceDetailsProvider = Provider<DeviceDetails>(
  (ref) => DeviceDetails.current(
    appVersion: ref.watch(appConfigProvider).appVersion,
  ),
);

/// The phone's permissions and settings the app needs (FR-50, SEC-5).
final phoneAccessProvider = Provider<PhoneAccess>(
  (ref) => PluginPhoneAccess(platform: defaultTargetPlatform),
);

/// Tells when the user comes back to the app (FR-55).
final appForegroundProvider = Provider<AppForeground>((ref) {
  final foreground = LifecycleAppForeground();
  ref.onDispose(foreground.dispose);
  return foreground;
});
