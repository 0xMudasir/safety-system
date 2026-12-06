import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:safetysystem/app.dart';
import 'package:safetysystem/core/config/app_config.dart';
import 'package:safetysystem/core/database/database_key_store.dart';
import 'package:safetysystem/core/database/encrypted_database.dart';
import 'package:safetysystem/core/di/core_providers.dart';
import 'package:safetysystem/core/di/sync_providers.dart';
import 'package:safetysystem/features/account/presentation/account_controller.dart';
import 'package:safetysystem/features/onboarding/presentation/access_controller.dart';

/// Starts the app. The build settings are read first, so a missing one stops
/// the app at once instead of failing later. Then Firebase starts, from the
/// app files the team provides (DECISIONS D-026), the encrypted database is
/// opened, the journey trails past their 30 days are deleted (SRS 4.4), the
/// queue of operations for the backend starts (FR-48), the user's sign-in
/// stage is read from the phone, offline too (FR-53), and the phone's
/// permissions and settings are checked (FR-55), so the first screen is the
/// right one.
Future<void> bootstrap() async {
  final config = AppConfig.fromEnvironment();
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();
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
  await container.read(accessProvider.notifier).refresh();
  runApp(
    UncontrolledProviderScope(container: container, child: const PingoApp()),
  );
}
