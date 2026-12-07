import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:safetysystem/core/domain/enums.dart';
import 'package:safetysystem/features/account/domain/account_stage.dart';
import 'package:safetysystem/features/account/presentation/account_controller.dart';
import 'package:safetysystem/features/emergency/domain/emergency_service.dart';
import 'package:safetysystem/features/emergency/domain/emergency_state.dart';
import 'package:safetysystem/features/emergency/emergency_providers.dart';

/// The signed-in user's [EmergencyState]. The router shows SCR-13 Emergency
/// active while an emergency is going on (UC-02).
class EmergencyController extends Notifier<EmergencyState> {
  Future<void>? _activation;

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

  Future<void> _activate(IncidentTrigger trigger) async {
    if (state is EmergencyActive) {
      return;
    }
    final active = await _service.start(trigger);
    state = active;
    unawaited(_service.followUp(active.incident));
  }
}

final emergencyProvider = NotifierProvider<EmergencyController, EmergencyState>(
  EmergencyController.new,
);
