import 'dart:async';

import 'package:safetysystem/core/constants.dart';
import 'package:safetysystem/core/logging/app_logger.dart';
import 'package:safetysystem/core/platform/ongoing_notice.dart';
import 'package:safetysystem/core/platform/power_button.dart';
import 'package:safetysystem/features/emergency/domain/press_pattern.dart';

/// Power-button SOS on this phone (FR-2, UC-03, DECISIONS A5.9, D-037): the
/// switch the phone keeps, and the presses matched against the pattern. The
/// phone's failures are logged here; the user's own changes of the switch
/// also throw [PowerButtonFailure], for SCR-27 to show.
final class PowerButtonSosService {
  PowerButtonSosService({required this._button, required this._logger});

  final PowerButton _button;
  final AppLogger _logger;

  /// Whether this phone can report the power button: Android, not iOS
  /// (CLAUDE.md §7).
  bool get isAvailable => _button.isAvailable;

  /// At start-up: whether it is on, or null when the phone can't say (UC-03
  /// E1). While it is on, the phone listens again with [notice], as the app
  /// may have been stopped or updated.
  Future<bool?> start(OngoingNotice notice) async {
    if (!isAvailable) {
      return null;
    }
    final bool on;
    try {
      on = await _button.isOn();
    } on PowerButtonFailure catch (failure, stackTrace) {
      _logger.error('Power-button SOS could not be read', failure, stackTrace);
      return null;
    }
    if (on) {
      await keepListening(notice);
    }
    return on;
  }

  /// Throws [PowerButtonFailure], and it stays off.
  Future<void> turnOn(OngoingNotice notice) async {
    await _button.turnOn(notice);
    _logger.info('Power-button SOS turned on');
  }

  /// Throws [PowerButtonFailure], and it stays on.
  Future<void> turnOff() async {
    await _button.turnOff();
    _logger.info('Power-button SOS turned off');
  }

  /// Listens again with [notice], for example in a new language. A failure
  /// is only logged: the presses are still heard while the app runs.
  Future<void> keepListening(OngoingNotice notice) async {
    try {
      await _button.keepListening(notice);
    } on PowerButtonFailure catch (failure, stackTrace) {
      _logger.error(
        'Power-button SOS could not keep listening',
        failure,
        stackTrace,
      );
    }
  }

  /// At sign-out: turns it off, so a phone no one is signed in on keeps no
  /// notification and starts no emergency. Returns whether it is off now; a
  /// failure is logged.
  Future<bool> turnOffAtSignOut() async {
    if (!isAvailable) {
      return false;
    }
    try {
      await turnOff();
      return true;
    } on PowerButtonFailure catch (failure, stackTrace) {
      _logger.error(
        'Power-button SOS could not be turned off at sign-out',
        failure,
        stackTrace,
      );
      return false;
    }
  }

  /// Hears the presses (UC-03 step 2). Each time they match the pattern
  /// (step 3), [startEmergency] runs (step 4), if [mayStart] allows it: the
  /// user is signed in and onboarding is done (UC-03 preconditions).
  /// Presses that don't match start nothing (UC-03 E2).
  StreamSubscription<Duration> listen({
    required bool Function() mayStart,
    required Future<void> Function() startEmergency,
  }) {
    final pattern = PressPattern(
      presses: AppConstants.powerButtonSosPresses,
      window: AppConstants.powerButtonSosWindow,
    );
    return _button.presses.listen(
      (sinceStart) {
        if (!pattern.add(sinceStart)) {
          return;
        }
        if (mayStart()) {
          unawaited(startEmergency());
        } else {
          _logger.warn(
            'Power-button SOS pattern ignored: not signed in or onboarded',
          );
        }
      },
      onError: (Object error, StackTrace stackTrace) => _logger.error(
        'Power-button SOS stopped hearing presses',
        error,
        stackTrace,
      ),
    );
  }
}
