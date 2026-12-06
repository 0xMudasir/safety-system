import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:safetysystem/core/platform/phone_access.dart';
import 'package:safetysystem/core/platform/plugin_phone_access.dart';

const _permissionChannel = MethodChannel(
  'flutter.baseflow.com/permissions/methods',
);

/// A status as permission_handler sends it over the channel: its place in
/// the enum (denied 0, granted 1, restricted 2, limited 3, permanentlyDenied
/// 4, provisional 5).
int _wire(PermissionStatus status) => status.index;

/// The phone behind permission_handler and the Kotlin code: what each
/// permission is, what a request answers, and every call made.
final class _Phone {
  _Phone() {
    final messenger =
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    messenger
      ..setMockMethodCallHandler(_permissionChannel, _permissionCall)
      ..setMockMethodCallHandler(unusedAppSettingChannel, _unusedAppCall);
  }

  final statuses = <Permission, PermissionStatus>{};
  final answers = <Permission, PermissionStatus>{};
  final requests = <List<Permission>>[];
  final calls = <String>[];

  /// The Kotlin code's answer: null before Android 11.
  bool? pauseAppActivityOff = true;

  Future<Object?> _permissionCall(MethodCall call) async {
    calls.add(call.method);
    switch (call.method) {
      case 'checkPermissionStatus':
        final permission = Permission.byValue(call.arguments as int);
        return _wire(statuses[permission] ?? PermissionStatus.denied);
      case 'requestPermissions':
        final asked = [
          for (final value in call.arguments as List<Object?>)
            Permission.byValue(value! as int),
        ];
        requests.add(asked);
        return {
          for (final permission in asked)
            permission.value: _wire(
              answers[permission] ?? PermissionStatus.granted,
            ),
        };
      case 'openAppSettings':
        return true;
    }
    return null;
  }

  Future<Object?> _unusedAppCall(MethodCall call) async {
    calls.add(call.method);
    return call.method == UnusedAppSettingMethod.isOff
        ? pauseAppActivityOff
        : null;
  }

  void close() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
      ..setMockMethodCallHandler(_permissionChannel, null)
      ..setMockMethodCallHandler(unusedAppSettingChannel, null);
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late _Phone phone;

  setUp(() => phone = _Phone());
  tearDown(() => phone.close());

  const android = PluginPhoneAccess(platform: TargetPlatform.android);
  const iPhone = PluginPhoneAccess(platform: TargetPlatform.iOS);

  group('PluginPhoneAccess (FR-50, SEC-5)', () {
    test('FR-50 each permission is read from the phone', () async {
      phone.statuses
        ..[Permission.locationAlways] = PermissionStatus.granted
        ..[Permission.contacts] = PermissionStatus.limited
        ..[Permission.sms] = PermissionStatus.permanentlyDenied
        ..[Permission.notification] = PermissionStatus.provisional
        ..[Permission.microphone] = PermissionStatus.restricted
        ..[Permission.ignoreBatteryOptimizations] = PermissionStatus.denied;

      expect(
        {
          for (final access in RequiredAccess.values)
            access: await android.statusOf(access),
        },
        {
          RequiredAccess.location: AccessStatus.granted,
          RequiredAccess.contacts: AccessStatus.granted,
          RequiredAccess.sms: AccessStatus.permanentlyDenied,
          RequiredAccess.notifications: AccessStatus.denied,
          RequiredAccess.microphone: AccessStatus.permanentlyDenied,
          RequiredAccess.batteryOptimization: AccessStatus.denied,
          RequiredAccess.pauseAppActivity: AccessStatus.granted,
        },
      );
    });

    test('FR-50 location asks while the app is in use first, then all the '
        'time', () async {
      expect(
        await android.request(RequiredAccess.location),
        AccessStatus.granted,
      );

      expect(phone.requests, [
        [Permission.locationWhenInUse],
        [Permission.locationAlways],
      ]);
    });

    test('FR-50 when location is refused while in use, all the time is not '
        'asked for', () async {
      phone.answers[Permission.locationWhenInUse] = PermissionStatus.denied;

      expect(
        await android.request(RequiredAccess.location),
        AccessStatus.denied,
      );

      expect(phone.requests, [
        [Permission.locationWhenInUse],
      ]);
    });

    test('FR-50 every other permission is asked for itself', () async {
      phone.answers[Permission.microphone] = PermissionStatus.permanentlyDenied;

      expect(
        await android.request(RequiredAccess.microphone),
        AccessStatus.permanentlyDenied,
      );
      expect(
        await android.request(RequiredAccess.batteryOptimization),
        AccessStatus.granted,
      );

      expect(phone.requests, [
        [Permission.microphone],
        [Permission.ignoreBatteryOptimizations],
      ]);
    });

    test('FR-50 "Pause app activity if unused" comes from the Kotlin code, '
        'and Android 10 has no such setting', () async {
      expect(
        await android.statusOf(RequiredAccess.pauseAppActivity),
        AccessStatus.granted,
      );

      phone.pauseAppActivityOff = false;
      expect(
        await android.statusOf(RequiredAccess.pauseAppActivity),
        AccessStatus.denied,
      );

      phone.pauseAppActivityOff = null;
      expect(
        await android.statusOf(RequiredAccess.pauseAppActivity),
        AccessStatus.notApplicable,
      );
    });

    test('FR-50 turning off "Pause app activity if unused" opens the page '
        'with its switch, then reads it again', () async {
      phone.pauseAppActivityOff = false;

      expect(
        await android.request(RequiredAccess.pauseAppActivity),
        AccessStatus.denied,
      );

      expect(phone.calls, [
        UnusedAppSettingMethod.openSettings,
        UnusedAppSettingMethod.isOff,
      ]);
      expect(phone.requests, isEmpty);
    });

    test('UC-14 E2 the phone settings open on the app\'s page, through the '
        'Kotlin code for "Pause app activity if unused"', () async {
      await android.openSettings(RequiredAccess.location);
      await android.openSettings(RequiredAccess.pauseAppActivity);

      expect(phone.calls, [
        'openAppSettings',
        UnusedAppSettingMethod.openSettings,
      ]);
    });

    test('CLAUDE.md 7 an iPhone has no SMS, battery optimization or "Pause '
        'app activity if unused", and is never asked for them', () async {
      for (final access in [
        RequiredAccess.sms,
        RequiredAccess.batteryOptimization,
        RequiredAccess.pauseAppActivity,
      ]) {
        expect(await iPhone.statusOf(access), AccessStatus.notApplicable);
        expect(await iPhone.request(access), AccessStatus.notApplicable);
      }
      expect(phone.calls, isEmpty);

      phone.statuses[Permission.locationAlways] = PermissionStatus.granted;
      expect(
        await iPhone.statusOf(RequiredAccess.location),
        AccessStatus.granted,
      );
    });
  });
}
