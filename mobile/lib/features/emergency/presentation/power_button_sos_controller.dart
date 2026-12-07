import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:safetysystem/core/routing/app_stage.dart';
import 'package:safetysystem/features/account/domain/account_stage.dart';
import 'package:safetysystem/features/account/presentation/account_controller.dart';
import 'package:safetysystem/features/emergency/domain/power_button_sos_service.dart';
import 'package:safetysystem/features/emergency/emergency_providers.dart';
import 'package:safetysystem/features/emergency/presentation/emergency_controller.dart';
import 'package:safetysystem/features/emergency/presentation/power_button_notice.dart';

/// Power-button SOS (FR-2, UC-03): whether its switch on SCR-27 is on, as
/// this phone keeps it; null until it is read, and on a phone that can't
/// report the power button (iOS, CLAUDE.md §7). While it is on, pressing the
/// power button in the pattern starts the emergency like the SOS button, also
/// with the app closed and the phone locked (DECISIONS A5.9, D-037).
class PowerButtonSosController extends Notifier<bool?> {
  StreamSubscription<Duration>? _presses;
  Future<void>? _change;

  @override
  bool? build() {
    ref
      ..listen(accountProvider, (previous, stage) {
        if (previous == AccountStage.signedIn &&
            stage != AccountStage.signedIn) {
          unawaited(_turnOffAtSignOut());
        }
      })
      ..listen(powerButtonNoticeProvider, (_, notice) {
        if (state ?? false) {
          unawaited(_service.keepListening(notice));
        }
      })
      ..onDispose(_stopHearing);
    return null;
  }

  PowerButtonSosService get _service => ref.read(powerButtonSosServiceProvider);

  /// At start-up: reads the switch, and hears the presses while it is on.
  Future<void> start() async {
    final on = await _service.start(ref.read(powerButtonNoticeProvider));
    if (on != null) {
      _show(on: on);
    }
  }

  /// The switch on SCR-27. Throws `PowerButtonFailure`, and it stays off.
  Future<void> turnOn() => _oneAtATime(() async {
    await _service.turnOn(ref.read(powerButtonNoticeProvider));
    _show(on: true);
  });

  /// The switch on SCR-27. Throws `PowerButtonFailure`, and it stays on.
  Future<void> turnOff() => _oneAtATime(() async {
    await _service.turnOff();
    _show(on: false);
  });

  /// One change at a time: one asked for while another is made does nothing
  /// more.
  Future<void> _oneAtATime(Future<void> Function() change) =>
      _change ??= change().whenComplete(() => _change = null);

  Future<void> _turnOffAtSignOut() async {
    if (await _service.turnOffAtSignOut()) {
      _show(on: false);
    }
  }

  void _show({required bool on}) {
    state = on;
    if (on) {
      _presses ??= _service.listen(
        mayStart: () => _startsEmergencyIn(ref.read(appStageProvider)),
        startEmergency: () =>
            ref.read(emergencyProvider.notifier).activateHardwareSos(),
      );
    } else {
      _stopHearing();
    }
  }

  void _stopHearing() {
    unawaited(_presses?.cancel());
    _presses = null;
  }

  /// Signed in with onboarding done (UC-03 preconditions). While the app is
  /// blocked (FR-55) the emergency still starts, as an emergency goes on with
  /// the functions that still work (D-037); while a safety check waits, the
  /// pattern answers it with "I need help", as the SOS button does.
  static bool _startsEmergencyIn(AppStage stage) => switch (stage) {
    AppStage.ready ||
    AppStage.blocked ||
    AppStage.safetyCheck ||
    AppStage.emergency => true,
    AppStage.signedOut ||
    AppStage.emailNotVerified ||
    AppStage.profileMissing ||
    AppStage.checking ||
    AppStage.onboarding => false,
  };
}

final powerButtonSosProvider =
    NotifierProvider<PowerButtonSosController, bool?>(
      PowerButtonSosController.new,
    );
