import 'package:flutter/foundation.dart';

/// The names of the build settings, as written in `env/*.json`.
abstract final class ConfigKey {
  static const apiBaseUrl = 'API_BASE_URL';
}

/// The settings compiled into a build with `--dart-define-from-file=env/<name>.json`.
/// Addresses and keys come only from here, never from code (CLAUDE.md §5).
final class AppConfig {
  const AppConfig({required this.apiBaseUrl});

  /// Reads the settings of this build. A missing or invalid one stops the app at
  /// start-up, before anything else runs.
  factory AppConfig.fromEnvironment() => AppConfig.parse(const {
    ConfigKey.apiBaseUrl: String.fromEnvironment(ConfigKey.apiBaseUrl),
  }, isRelease: kReleaseMode);

  /// Checks [values], keyed by [ConfigKey]. A release build talks to the backend
  /// only over HTTPS (SEC-4); a development build may use plain HTTP, so the
  /// emulator can reach a backend on the same computer.
  factory AppConfig.parse(
    Map<String, String> values, {
    required bool isRelease,
  }) {
    final apiBaseUrl = _webAddress(
      values[ConfigKey.apiBaseUrl],
      isRelease: isRelease,
    );
    if (apiBaseUrl == null) {
      throw const ConfigException([ConfigKey.apiBaseUrl]);
    }
    return AppConfig(apiBaseUrl: apiBaseUrl);
  }

  /// The backend's REST API, ending in `/api/v1` (SRS 5.3).
  final Uri apiBaseUrl;
}

/// A build setting is missing or invalid; the app can't start without it.
final class ConfigException implements Exception {
  const ConfigException(this.keys);

  /// The settings that are missing or invalid.
  final List<String> keys;

  @override
  String toString() =>
      'ConfigException: missing or invalid build settings: ${keys.join(', ')}. '
      'Pass them with --dart-define-from-file=env/dev.json (see env/dev.example.json).';
}

const _secureScheme = 'https';
const _plainScheme = 'http';

Uri? _webAddress(String? value, {required bool isRelease}) {
  final address = Uri.tryParse(value ?? '');
  if (address == null || address.host.isEmpty) {
    return null;
  }
  final schemeAllowed =
      address.isScheme(_secureScheme) ||
      (!isRelease && address.isScheme(_plainScheme));
  return schemeAllowed ? address : null;
}
