import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

/// What the ongoing notification says while power-button SOS is on, in the
/// user's language: Android shows it from the platform code, which has no
/// texts of its own.
final class PowerButtonNotice {
  const PowerButtonNotice({
    required this.title,
    required this.text,
    required this.channelName,
    required this.channelDescription,
  });

  final String title;
  final String text;
  final String channelName;
  final String channelDescription;

  @override
  bool operator ==(Object other) =>
      other is PowerButtonNotice &&
      other.title == title &&
      other.text == text &&
      other.channelName == channelName &&
      other.channelDescription == channelDescription;

  @override
  int get hashCode => Object.hash(title, text, channelName, channelDescription);
}

/// The phone refused to turn power-button SOS on, or has no code for it.
final class PowerButtonFailure implements Exception {
  const PowerButtonFailure(this.cause);

  final Object cause;

  @override
  String toString() => 'PowerButtonFailure: $cause';
}

/// The phone's power button, for power-button SOS (FR-2, HI-2). Android
/// reports it to apps only as the screen turning on or off (DECISIONS A5.9);
/// iOS doesn't report it at all, so there it is never available (CLAUDE.md
/// §7). The switch is kept by the phone itself, not synced, and off until the
/// user turns it on (team, D-037).
abstract interface class PowerButton {
  /// Whether this phone can report the power button.
  bool get isAvailable;

  /// Whether power-button SOS is on.
  Future<bool> isOn();

  /// Turns it on: the phone keeps listening, with [notice] showing, also
  /// with the app closed and after a restart. Throws [PowerButtonFailure].
  Future<void> turnOn(PowerButtonNotice notice);

  /// Listens again if it is on, for example after the app was stopped, with
  /// [notice] in the user's current language. Throws [PowerButtonFailure].
  Future<void> keepListening(PowerButtonNotice notice);

  Future<void> turnOff();

  /// Each press while it is on, as the time since the phone started.
  Stream<Duration> get presses;
}

/// [PowerButton] over the app's own Kotlin code, `PowerButtonChannel.kt`,
/// reached through [powerButtonChannel] and [powerButtonPressChannel].
final class PlatformPowerButton implements PowerButton {
  const PlatformPowerButton();

  @override
  bool get isAvailable => defaultTargetPlatform == TargetPlatform.android;

  @override
  Future<bool> isOn() async =>
      await _call<bool>(PowerButtonMethod.isOn) ?? false;

  @override
  Future<void> turnOn(PowerButtonNotice notice) =>
      _call<void>(PowerButtonMethod.turnOn, _argumentsOf(notice));

  @override
  Future<void> keepListening(PowerButtonNotice notice) =>
      _call<void>(PowerButtonMethod.keepListening, _argumentsOf(notice));

  @override
  Future<void> turnOff() => _call<void>(PowerButtonMethod.turnOff);

  @override
  Stream<Duration> get presses => powerButtonPressChannel
      .receiveBroadcastStream()
      .map((sinceStart) => Duration(milliseconds: sinceStart as int));

  Future<T?> _call<T>(String method, [Map<String, String>? arguments]) async {
    try {
      return await powerButtonChannel.invokeMethod<T>(method, arguments);
    } on PlatformException catch (error) {
      throw PowerButtonFailure(error);
    } on MissingPluginException catch (error) {
      throw PowerButtonFailure(error);
    }
  }

  Map<String, String> _argumentsOf(PowerButtonNotice notice) => {
    PowerButtonArgument.title: notice.title,
    PowerButtonArgument.text: notice.text,
    PowerButtonArgument.channelName: notice.channelName,
    PowerButtonArgument.channelDescription: notice.channelDescription,
  };
}

/// The switch of power-button SOS (FR-2).
const powerButtonChannel = MethodChannel('com.fyp.safetysystem/power_button');

/// Each press of the power button while power-button SOS is on.
const powerButtonPressChannel = EventChannel(
  'com.fyp.safetysystem/power_button/presses',
);

/// The methods on [powerButtonChannel].
abstract final class PowerButtonMethod {
  static const isOn = 'isOn';
  static const turnOn = 'turnOn';
  static const keepListening = 'keepListening';
  static const turnOff = 'turnOff';
}

/// The arguments of [PowerButtonMethod.turnOn] and
/// [PowerButtonMethod.keepListening]: the [PowerButtonNotice].
abstract final class PowerButtonArgument {
  static const title = 'title';
  static const text = 'text';
  static const channelName = 'channelName';
  static const channelDescription = 'channelDescription';
}
