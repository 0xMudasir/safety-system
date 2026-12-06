import 'package:flutter/services.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:safetysystem/core/platform/phone_access.dart';

/// [PhoneAccess] through permission_handler (DECISIONS A3.7). Android's
/// "Pause app activity if unused" is not covered by it, so the Kotlin code in
/// `MainActivity` answers for that one over [unusedAppSettingChannel].
final class PluginPhoneAccess implements PhoneAccess {
  const PluginPhoneAccess({required this._platform});

  /// Each SRS item that is only on Android (FR-50; CLAUDE.md §7).
  static const _androidOnly = {
    RequiredAccess.sms,
    RequiredAccess.batteryOptimization,
    RequiredAccess.pauseAppActivity,
  };

  final TargetPlatform _platform;

  @override
  Future<AccessStatus> statusOf(RequiredAccess access) async {
    if (!_appliesHere(access)) {
      return AccessStatus.notApplicable;
    }
    return switch (access) {
      RequiredAccess.pauseAppActivity => _unusedAppSettingStatus(),
      _ => _statusOf(await _permissionOf(access).status),
    };
  }

  @override
  Future<AccessStatus> request(RequiredAccess access) async {
    if (!_appliesHere(access)) {
      return AccessStatus.notApplicable;
    }
    switch (access) {
      case RequiredAccess.pauseAppActivity:
        await openSettings(access);
        return _unusedAppSettingStatus();
      case RequiredAccess.location:
        // "Allow all the time" can only be asked for once the app may use
        // location while it is open; from Android 11 the phone answers by
        // opening its settings (FR-50).
        final whileInUse = await Permission.locationWhenInUse.request();
        if (!whileInUse.isGranted) {
          return _statusOf(whileInUse);
        }
        return _statusOf(await Permission.locationAlways.request());
      case _:
        return _statusOf(await _permissionOf(access).request());
    }
  }

  @override
  Future<void> openSettings(RequiredAccess access) async {
    if (access == RequiredAccess.pauseAppActivity) {
      await unusedAppSettingChannel.invokeMethod<void>(
        UnusedAppSettingMethod.openSettings,
      );
      return;
    }
    await openAppSettings();
  }

  bool _appliesHere(RequiredAccess access) =>
      _platform == TargetPlatform.android || !_androidOnly.contains(access);

  Future<AccessStatus> _unusedAppSettingStatus() async {
    final isOff = await unusedAppSettingChannel.invokeMethod<bool>(
      UnusedAppSettingMethod.isOff,
    );
    return switch (isOff) {
      null => AccessStatus.notApplicable,
      true => AccessStatus.granted,
      false => AccessStatus.denied,
    };
  }

  static Permission _permissionOf(RequiredAccess access) => switch (access) {
    RequiredAccess.location => Permission.locationAlways,
    RequiredAccess.contacts => Permission.contacts,
    RequiredAccess.sms => Permission.sms,
    RequiredAccess.notifications => Permission.notification,
    RequiredAccess.microphone => Permission.microphone,
    RequiredAccess.batteryOptimization => Permission.ignoreBatteryOptimizations,
    RequiredAccess.pauseAppActivity => throw ArgumentError.value(
      access,
      'access',
      'is answered by the Kotlin code, not permission_handler',
    ),
  };

  /// iOS's limited contacts access still lets the user pick their trusted
  /// contacts, so it counts as allowed.
  static AccessStatus _statusOf(PermissionStatus status) => switch (status) {
    PermissionStatus.granted ||
    PermissionStatus.limited => AccessStatus.granted,
    PermissionStatus.permanentlyDenied ||
    PermissionStatus.restricted => AccessStatus.permanentlyDenied,
    PermissionStatus.denied ||
    PermissionStatus.provisional => AccessStatus.denied,
  };
}

/// The Kotlin code for Android's "Pause app activity if unused" (FR-50), which
/// permission_handler doesn't cover (DECISIONS A3.7).
const unusedAppSettingChannel = MethodChannel(
  'com.fyp.safetysystem/unused_app_setting',
);

/// The methods on [unusedAppSettingChannel].
abstract final class UnusedAppSettingMethod {
  /// Whether the setting is off: true or false, or null before Android 11,
  /// which has no such setting.
  static const isOff = 'isOff';

  /// Opens the app's page in the phone's settings, where the switch is.
  static const openSettings = 'openSettings';
}
