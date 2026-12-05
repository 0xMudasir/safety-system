import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:safetysystem/app.dart';
import 'package:safetysystem/core/config/app_config.dart';
import 'package:safetysystem/core/di/core_providers.dart';

/// Starts the app. The build settings are read first, so a missing one stops
/// the app at once instead of failing later.
// TODO(F1): initialize Firebase once the team's app files are added.
void bootstrap() {
  final config = AppConfig.fromEnvironment();
  runApp(
    ProviderScope(
      overrides: [appConfigProvider.overrideWithValue(config)],
      child: const PingoApp(),
    ),
  );
}
