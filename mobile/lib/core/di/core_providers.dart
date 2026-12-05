import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:safetysystem/core/config/app_config.dart';
import 'package:safetysystem/core/database/app_database.dart';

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
