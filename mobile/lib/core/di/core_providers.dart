import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:safetysystem/core/config/app_config.dart';

/// The build settings. The app's start-up (bootstrap.dart) overrides this with
/// the values it read; tests override it with their own.
final appConfigProvider = Provider<AppConfig>(
  (ref) => throw StateError(
    'appConfigProvider is set at start-up; it was not overridden.',
  ),
);
