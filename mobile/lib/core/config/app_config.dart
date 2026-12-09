import 'package:flutter/foundation.dart';

/// The names of the build settings, as written in `env/*.json`.
abstract final class ConfigKey {
  static const apiBaseUrl = 'API_BASE_URL';
  static const mapboxAccessToken = 'MAPBOX_ACCESS_TOKEN';

  /// The app's version and build number. The Flutter tool sets them from
  /// `version:` in pubspec.yaml, so they are not in `env/*.json`.
  static const buildName = 'FLUTTER_BUILD_NAME';
  static const buildNumber = 'FLUTTER_BUILD_NUMBER';
}

/// The settings compiled into a build with `--dart-define-from-file=env/<name>.json`.
/// Addresses and keys come only from here, never from code (CLAUDE.md §5).
final class AppConfig {
  const AppConfig({
    required this.apiBaseUrl,
    required this.mapboxAccessToken,
    required this.appVersion,
  });

  /// Reads the settings of this build. A missing or invalid one stops the app at
  /// start-up, before anything else runs.
  factory AppConfig.fromEnvironment() => AppConfig.parse(const {
    ConfigKey.apiBaseUrl: String.fromEnvironment(ConfigKey.apiBaseUrl),
    ConfigKey.mapboxAccessToken: String.fromEnvironment(
      ConfigKey.mapboxAccessToken,
    ),
    ConfigKey.buildName: String.fromEnvironment(ConfigKey.buildName),
    ConfigKey.buildNumber: String.fromEnvironment(ConfigKey.buildNumber),
  }, isRelease: kReleaseMode);

  /// Checks [values], keyed by [ConfigKey]. A release build talks to the backend
  /// only over HTTPS (SEC-4); a development build may use plain HTTP, so the
  /// emulator can reach a backend on the same computer. Only a public Mapbox
  /// token is accepted: whatever is built into the app can be read from it.
  factory AppConfig.parse(
    Map<String, String> values, {
    required bool isRelease,
  }) {
    final apiBaseUrl = _webAddress(
      values[ConfigKey.apiBaseUrl],
      isRelease: isRelease,
    );
    final mapboxAccessToken = _publicMapboxToken(
      values[ConfigKey.mapboxAccessToken],
    );
    final buildName = values[ConfigKey.buildName] ?? '';
    final buildNumber = values[ConfigKey.buildNumber] ?? '';
    final missing = [
      if (apiBaseUrl == null) ConfigKey.apiBaseUrl,
      if (mapboxAccessToken == null) ConfigKey.mapboxAccessToken,
      if (buildName.isEmpty) ConfigKey.buildName,
      if (buildNumber.isEmpty) ConfigKey.buildNumber,
    ];
    if (apiBaseUrl == null || mapboxAccessToken == null || missing.isNotEmpty) {
      throw ConfigException(missing);
    }
    return AppConfig(
      apiBaseUrl: apiBaseUrl,
      mapboxAccessToken: mapboxAccessToken,
      appVersion: '$buildName+$buildNumber',
    );
  }

  /// The backend's REST API, ending in `/api/v1` (SRS 5.3).
  final Uri apiBaseUrl;

  /// Mapbox's public access token (`pk.`), for the map and routes (SRS 5.2).
  final String mapboxAccessToken;

  /// The app's version, such as `0.1.0+1`, which the backend keeps for the
  /// user's phone (API-03).
  final String appVersion;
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

/// Mapbox's public tokens start with this; secret ones with `sk.`.
const _publicMapboxTokenPrefix = 'pk.';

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

String? _publicMapboxToken(String? value) {
  final token = value ?? '';
  final isPublic =
      token.startsWith(_publicMapboxTokenPrefix) &&
      token.length > _publicMapboxTokenPrefix.length;
  return isPublic ? token : null;
}
