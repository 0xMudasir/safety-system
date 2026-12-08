import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:safetysystem/core/constants.dart';
import 'package:safetysystem/core/di/core_providers.dart';
import 'package:safetysystem/core/domain/enums.dart';
import 'package:safetysystem/features/account/domain/account_stage.dart';
import 'package:safetysystem/features/account/presentation/account_controller.dart';
import 'package:safetysystem/features/emergency/domain/emergency_overview.dart';
import 'package:safetysystem/features/emergency/domain/emergency_service.dart';
import 'package:safetysystem/features/emergency/domain/emergency_state.dart';
import 'package:safetysystem/features/emergency/domain/press_pattern.dart';
import 'package:safetysystem/features/emergency/domain/safety_check_service.dart';
import 'package:safetysystem/features/emergency/emergency_providers.dart';

/// The signed-in user's [EmergencyState]. The router shows SCR-12 Safety check
/// while a check waits for an answer, and SCR-13 Emergency active while an
/// emergency is going on (UC-02, UC-07). An emergency started by the discreet
/// SOS shows only once the user comes back to the app (FR-3).
class EmergencyController extends Notifier<EmergencyState> {
  final _discreetTaps = PressPattern(
    presses: AppConstants.discreetSosTaps,
    window: AppConstants.discreetSosWindow,
  );
  Future<void>? _activation;
  Future<void>? _ending;
  Future<void>? _checkStart;
  Future<void>? _checkAnswer;
  Timer? _deadline;

  @override
  EmergencyState build() {
    final shown = ref.read(appForegroundProvider).shown.listen((_) => _show());
    ref
      ..listen(accountProvider, (_, stage) {
        if (stage == AccountStage.signedIn) {
          unawaited(restore());
        } else {
          _stopDeadline();
          state = const NoEmergency();
        }
      })
      ..onDispose(() {
        _stopDeadline();
        unawaited(shown.cancel());
      });
    return const NoEmergency();
  }

  EmergencyService get _service => ref.read(emergencyServiceProvider);

  SafetyCheckService get _checks => ref.read(safetyCheckServiceProvider);

  /// Reads the emergency, or else the safety check, kept on the phone; does
  /// nothing while no one is signed in. The app's start-up awaits it, so
  /// either is the first screen again (REL-2). A check whose time ran out
  /// while the app was closed escalates at once (FR-6).
  Future<void> restore() async {
    if (ref.read(accountProvider) != AccountStage.signedIn) {
      return;
    }
    final emergency = await _service.current();
    if (emergency is EmergencyActive) {
      state = emergency;
      return;
    }
    final pending = await _checks.current();
    if (pending == null) {
      state = emergency;
    } else {
      _await(pending);
    }
  }

  /// The SOS button, held for 2 seconds (FR-1). Pressing again while an
  /// emergency is starting or going on starts no other, and shows a quiet
  /// one. While a safety check starts or waits, it answers the check with
  /// "I need help".
  Future<void> activateSos() => _start(IncidentTrigger.manual);

  /// The power-button SOS pattern (FR-2, UC-03): the same workflow as the
  /// SOS button.
  Future<void> activateHardwareSos() => _start(IncidentTrigger.hardware);

  /// One tap of the discreet SOS, on the greeting on Home (FR-3, UC-02 2a).
  /// A quick triple tap starts the same workflow as the SOS button, quietly:
  /// the user stays where they are. Fewer or slower taps start nothing, and
  /// tapping again changes nothing.
  Future<void> discreetTap() async {
    final at = ref.read(clockProvider).now();
    if (_discreetTaps.add(Duration(microseconds: at.microsecondsSinceEpoch))) {
      await _start(IncidentTrigger.discreet);
    }
  }

  /// "I'm safe", confirmed on SCR-15 (FR-1, UC-02 7b): the emergency ends,
  /// then the contacts are told. Confirming again while it is ending ends
  /// nothing more.
  Future<void> endEmergency() =>
      _ending ??= _end().whenComplete(() => _ending = null);

  /// Asks the user if they are safe, for [reason]: journey monitoring and
  /// risk detection call it (BR-1, FR-4, FR-19). Nothing starts while an
  /// emergency or another check is going on.
  Future<void> startSafetyCheck(RiskEventReason reason, {String? journeyId}) =>
      _checkStart ??= _startCheck(
        reason,
        journeyId,
      ).whenComplete(() => _checkStart = null);

  /// "I'm safe" on SCR-12: the check closes, and monitoring goes on (FR-5).
  Future<void> confirmSafe() => _answer((pending) async {
    await _checks.confirmSafe(pending.check);
    return const NoEmergency();
  });

  /// "I need help" on SCR-12: the emergency starts (FR-5).
  Future<void> requestHelp() =>
      _answer((pending) => _checks.requestHelp(pending.check));

  Future<void> _start(IncidentTrigger trigger) async {
    await (_activation ??= _activate(trigger)
        .whenComplete(() => _activation = null));
    if (trigger != IncidentTrigger.discreet) {
      _show();
    }
  }

  /// Shows a quiet emergency on SCR-13 (FR-3).
  void _show() {
    if (state case final EmergencyActive active when active.quiet) {
      state = active.shown();
    }
  }

  Future<void> _activate(IncidentTrigger trigger) async {
    await _checkStart;
    switch (state) {
      case EmergencyActive():
        return;
      case SafetyCheckPending():
        return requestHelp();
      case NoEmergency():
        final active = await _service.start(trigger);
        state = active;
        unawaited(_service.followUp(active.incident));
    }
  }

  Future<void> _end() async {
    final current = state;
    if (current is! EmergencyActive) {
      return;
    }
    final ended = await _service.end(current.incident);
    state = const NoEmergency();
    unawaited(_service.followUpEnd(ended));
  }

  Future<void> _startCheck(RiskEventReason reason, String? journeyId) async {
    if (state is! NoEmergency || _activation != null) {
      return;
    }
    _await(await _checks.start(reason, journeyId: journeyId));
  }

  /// Shows [pending] and escalates it when its time runs out (FR-6). The
  /// timer keeps running while the app is in the background.
  void _await(SafetyCheckPending pending) {
    state = pending;
    _stopDeadline();
    _deadline = ref.read(timerStarterProvider)(
      _checks.timeLeft(pending),
      () => unawaited(_answer((pending) => _checks.expire(pending.check))),
    );
  }

  /// Closes the check with the first answer: the user's, or the timer's. Any
  /// other answer that comes while it closes does nothing more.
  Future<void> _answer(
    Future<EmergencyState> Function(SafetyCheckPending pending) close,
  ) => _checkAnswer ??= _close(close).whenComplete(() => _checkAnswer = null);

  Future<void> _close(
    Future<EmergencyState> Function(SafetyCheckPending pending) close,
  ) async {
    final current = state;
    if (current is! SafetyCheckPending) {
      return;
    }
    _stopDeadline();
    final next = await close(current);
    state = next;
    if (next is EmergencyActive) {
      unawaited(_service.followUp(next.incident));
    }
  }

  void _stopDeadline() {
    _deadline?.cancel();
    _deadline = null;
  }
}

final emergencyProvider = NotifierProvider<EmergencyController, EmergencyState>(
  EmergencyController.new,
);

/// What SCR-13 shows about the emergency going on, kept up to date (USE-2,
/// FR-27). Nothing while no emergency is going on.
final emergencyOverviewProvider = StreamProvider.autoDispose<EmergencyOverview>(
  (ref) => switch (ref.watch(emergencyProvider)) {
    EmergencyActive(:final incident) =>
      ref.watch(emergencyServiceProvider).watchOverview(incident.id),
    NoEmergency() || SafetyCheckPending() => const Stream.empty(),
  },
);
