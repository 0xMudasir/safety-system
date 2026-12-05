import 'package:flutter/foundation.dart';
import 'package:safetysystem/core/domain/enums.dart';

/// The phone and app details the backend keeps for the user (API-03), which
/// administrators see (API-27).
final class DeviceDetails {
  const DeviceDetails({required this.platform, required this.appVersion});

  /// This phone's details; [appVersion] comes from the build settings.
  factory DeviceDetails.current({required String appVersion}) => DeviceDetails(
    platform: _platformOf(defaultTargetPlatform),
    appVersion: appVersion,
  );

  final DevicePlatform platform;
  final String appVersion;

  static DevicePlatform _platformOf(TargetPlatform platform) =>
      switch (platform) {
        TargetPlatform.android => DevicePlatform.android,
        TargetPlatform.iOS => DevicePlatform.ios,
        _ => throw UnsupportedError('PINGO runs on Android and iOS only.'),
      };
}
