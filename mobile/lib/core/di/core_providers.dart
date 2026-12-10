import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:safetysystem/core/config/app_config.dart';
import 'package:safetysystem/core/database/app_database.dart';
import 'package:safetysystem/core/ids/id_generator.dart';
import 'package:safetysystem/core/logging/app_logger.dart';
import 'package:safetysystem/core/platform/app_foreground.dart';
import 'package:safetysystem/core/platform/background_location.dart';
import 'package:safetysystem/core/platform/device_details.dart';
import 'package:safetysystem/core/platform/local_notifications.dart';
import 'package:safetysystem/core/platform/location_source.dart';
import 'package:safetysystem/core/platform/map_view.dart';
import 'package:safetysystem/core/platform/mapbox_map_view.dart';
import 'package:safetysystem/core/platform/phone_access.dart';
import 'package:safetysystem/core/platform/phone_contacts.dart';
import 'package:safetysystem/core/platform/plugin_phone_access.dart';
import 'package:safetysystem/core/platform/power_button.dart';
import 'package:safetysystem/core/platform/push_messaging.dart';
import 'package:safetysystem/core/platform/sms_sender.dart';
import 'package:safetysystem/core/time/clock.dart';
import 'package:safetysystem/core/time/timer_starter.dart';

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

/// Timers that wait in real time; tests override it to control time.
final timerStarterProvider = Provider<TimerStarter>((ref) => Timer.new);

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

/// The phone's push service (SI-2).
final pushMessagingProvider = Provider<PushMessaging>(
  (ref) => FirebasePushMessaging(logger: ref.watch(appLoggerProvider)),
);

/// Shows notifications on the phone (DECISIONS A3.10).
final localNotificationsProvider = Provider<LocalNotifications>(
  (ref) => PluginLocalNotifications(),
);

/// Sends SMS from the phone (DEP-5, DECISIONS A3.16).
final smsSenderProvider = Provider<SmsSender>(
  (ref) => PlatformSmsSender(logger: ref.watch(appLoggerProvider)),
);

/// The people in the phone's contacts (DECISIONS A3.9).
final phoneContactsProvider = Provider<PhoneContacts>(
  (ref) => const PluginPhoneContacts(),
);

final locationSourceProvider = Provider<LocationSource>(
  (ref) => GeolocatorLocationSource(logger: ref.watch(appLoggerProvider)),
);

/// The app's maps: Mapbox (SRS 5.2).
final mapViewProvider = Provider<MapViewBuilder>((ref) {
  final logger = ref.watch(appLoggerProvider);
  return (scene) => MapboxMapView(scene: scene, logger: logger);
});

/// Keeps the app running with the location while an emergency or a journey
/// goes on and the app is in the background or closed (FR-15, FR-24, D-043).
/// Started and stopped only through `backgroundLocationKeeperProvider`.
final backgroundLocationProvider = Provider<BackgroundLocation>(
  (ref) => const PlatformBackgroundLocation(),
);

/// The phone's power button, for power-button SOS (FR-2, DECISIONS A5.9).
final powerButtonProvider = Provider<PowerButton>(
  (ref) => const PlatformPowerButton(),
);
