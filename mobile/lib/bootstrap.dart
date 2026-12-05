import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:safetysystem/app.dart';
import 'package:safetysystem/core/config/app_config.dart';
import 'package:safetysystem/core/database/database_key_store.dart';
import 'package:safetysystem/core/database/encrypted_database.dart';
import 'package:safetysystem/core/di/core_providers.dart';

/// Starts the app. The build settings are read first, so a missing one stops
/// the app at once instead of failing later. Then the encrypted database is
/// opened, and the journey trails past their 30 days are deleted (SRS 4.4).
// TODO(F1): initialize Firebase once the team's app files are added.
Future<void> bootstrap() async {
  final config = AppConfig.fromEnvironment();
  WidgetsFlutterBinding.ensureInitialized();
  final database = await openEncryptedDatabase(
    file: await appDatabaseFile(),
    keyStore: const SecureDatabaseKeyStore(),
  );
  await database.deleteExpiredJourneyLocations(DateTime.now().toUtc());
  runApp(
    ProviderScope(
      overrides: [
        appConfigProvider.overrideWithValue(config),
        appDatabaseProvider.overrideWithValue(database),
      ],
      child: const PingoApp(),
    ),
  );
}
