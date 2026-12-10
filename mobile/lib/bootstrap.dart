import 'dart:async';

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:mapbox_maps_flutter/mapbox_maps_flutter.dart';
import 'package:safetysystem/app.dart';
import 'package:safetysystem/core/config/app_config.dart';
import 'package:safetysystem/core/database/database_key_store.dart';
import 'package:safetysystem/core/database/encrypted_database.dart';
import 'package:safetysystem/core/di/core_providers.dart';
import 'package:safetysystem/core/di/sync_providers.dart';
import 'package:safetysystem/features/account/presentation/account_controller.dart';
import 'package:safetysystem/features/alerts/presentation/alert_opener.dart';
import 'package:safetysystem/features/alerts/presentation/alert_retry_controller.dart';
import 'package:safetysystem/features/emergency/presentation/emergency_controller.dart';
import 'package:safetysystem/features/emergency/presentation/emergency_location_sharing_provider.dart';
import 'package:safetysystem/features/emergency/presentation/power_button_sos_controller.dart';
import 'package:safetysystem/features/journey/presentation/active_journey_controller.dart';
import 'package:safetysystem/features/journey/presentation/journey_tracking_provider.dart';
import 'package:safetysystem/features/onboarding/presentation/access_controller.dart';
import 'package:safetysystem/features/push/background_push.dart';
import 'package:safetysystem/features/push/presentation/push_controller.dart';

/// Starts the app. The build settings are read first, so a missing one stops
/// the app at once instead of failing later, and Mapbox gets the public token
/// (SRS 5.2). The date and time formats of
/// every language are loaded, because Flutter loads them only once a screen
/// shows, and an alert SMS may be written without one (CI-5). Then Firebase
/// starts, from the app files the team provides (DECISIONS D-026), the
/// encrypted database is opened, the journey trails past their 30 days are
/// deleted (SRS 4.4), the queue of operations for the backend starts
/// (FR-48), the user's sign-in stage is read from the phone, offline too
/// (FR-53), then any emergency going on (REL-2), whose alerts are retried
/// (FR-25) and whose location is shared (FR-24) from then on, and any
/// journey going on, whose location is tracked (FR-15, FR-20), the phone's
/// permissions and settings are checked (FR-55), so the first screen is the
/// right one, and the phone registers for the signed-in user's pushes
/// (SI-2).
Future<void> bootstrap() async {
  final config = AppConfig.fromEnvironment();
  WidgetsFlutterBinding.ensureInitialized();
  MapboxOptions.setAccessToken(config.mapboxAccessToken);
  await initializeDateFormatting();
  await Firebase.initializeApp();
  FirebaseMessaging.onBackgroundMessage(showBackgroundPush);
  final database = await openEncryptedDatabase(
    file: await appDatabaseFile(),
    keyStore: const SecureDatabaseKeyStore(),
  );
  final container = ProviderContainer(
    overrides: [
      appConfigProvider.overrideWithValue(config),
      appDatabaseProvider.overrideWithValue(database),
    ],
  );
  await database.deleteExpiredJourneyLocations(
    container.read(clockProvider).now(),
  );
  await container.read(syncQueueProvider).start();
  await container.read(accountProvider.notifier).restore();
  await container.read(emergencyProvider.notifier).restore();
  await container.read(activeJourneyProvider.notifier).restore();
  container
    ..read(alertRetryProvider)
    ..read(emergencyLocationSharingProvider)
    ..read(journeyTrackingProvider);
  await container.read(accessProvider.notifier).refresh();
  unawaited(container.read(pushProvider.notifier).start());
  unawaited(container.read(powerButtonSosProvider.notifier).start());
  runApp(
    UncontrolledProviderScope(container: container, child: const PingoApp()),
  );
  unawaited(container.read(alertOpenerProvider.notifier).start());
}
