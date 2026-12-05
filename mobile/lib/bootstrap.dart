import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:safetysystem/app.dart';
import 'package:safetysystem/core/config/app_config.dart';
import 'package:safetysystem/core/database/database_key_store.dart';
import 'package:safetysystem/core/database/encrypted_database.dart';
import 'package:safetysystem/core/di/core_providers.dart';
import 'package:safetysystem/core/di/sync_providers.dart';

/// Starts the app. The build settings are read first, so a missing one stops
/// the app at once instead of failing later. Then the encrypted database is
/// opened, the journey trails past their 30 days are deleted (SRS 4.4), and
/// the queue of operations for the backend starts (FR-48).
// TODO(F1): initialize Firebase once the team's app files are added.
Future<void> bootstrap() async {
  final config = AppConfig.fromEnvironment();
  WidgetsFlutterBinding.ensureInitialized();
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
  runApp(
    UncontrolledProviderScope(container: container, child: const PingoApp()),
  );
}
