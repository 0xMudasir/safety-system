import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:safetysystem/core/domain/enums.dart';
import 'package:safetysystem/features/account/domain/account_stage.dart';
import 'package:safetysystem/features/account/presentation/account_controller.dart';
import 'package:safetysystem/features/emergency/domain/emergency_overview.dart';
import 'package:safetysystem/features/emergency/domain/emergency_service.dart';
import 'package:safetysystem/features/emergency/domain/emergency_state.dart';
import 'package:safetysystem/features/emergency/emergency_providers.dart';

/// The signed-in user's [EmergencyState]. The router shows SCR-13 Emergency
/// active while an emergency is going on (UC-02).
class EmergencyController extends Notifier<EmergencyState> {
  Future<void>? _activation;
  Future<void>? _ending;

  @override
  EmergencyState build() {
    ref.listen(
      accountProvider,
      (_, stage) => stage == AccountStage.signedIn
          ? unawaited(restore())
          : state = const NoEmergency(),
    );
    return const NoEmergency();
  }

  EmergencyService get _service => ref.read(emergencyServiceProvider);

  /// Reads the emergency kept on the phone; does nothing while no one is
  /// signed in. The app's start-up awaits it, so an emergency that was going
  /// on is the first screen again (REL-2).
  Future<void> restore() async {
    if (ref.read(accountProvider) != AccountStage.signedIn) {
      return;
    }
    state = await _service.current();
  }

  /// The SOS button, held for 2 seconds (FR-1). Pressing again while an
  /// emergency is starting or going on starts no other.
  Future<void> activateSos() =>
      _activation ??= _activate(IncidentTrigger.manual)
          .whenComplete(() => _activation = null);

  /// "I'm safe", confirmed on SCR-15 (FR-1, UC-02 7b): the emergency ends,
  /// then the contacts are told. Confirming again while it is ending ends
  /// nothing more.
  Future<void> endEmergency() =>
      _ending ??= _end().whenComplete(() => _ending = null);

  Future<void> _activate(IncidentTrigger trigger) async {
    if (state is EmergencyActive) {
      return;
    }
    final active = await _service.start(trigger);
    state = active;
    unawaited(_service.followUp(active.incident));
  }

  Future<void> _end() async {
    final current = state;
    if (current is! EmergencyActive) {
      return;
    }
    await _service.end(current.incident);
    state = const NoEmergency();
    unawaited(_service.tellContactsSafe());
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
    NoEmergency() => const Stream.empty(),
  },
);
