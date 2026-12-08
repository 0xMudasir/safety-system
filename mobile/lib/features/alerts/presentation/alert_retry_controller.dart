import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:safetysystem/core/di/core_providers.dart';
import 'package:safetysystem/core/di/sync_providers.dart';
import 'package:safetysystem/core/platform/connectivity_monitor.dart';
import 'package:safetysystem/core/sync/retry_wait.dart';
import 'package:safetysystem/features/alerts/alerts_providers.dart';
import 'package:safetysystem/features/emergency/domain/emergency_state.dart';
import 'package:safetysystem/features/emergency/domain/incident.dart';
import 'package:safetysystem/features/emergency/presentation/emergency_controller.dart';

/// Retries the alerts of the emergency going on until each selected contact
/// has been reached, or the emergency ends (FR-25): 5 s after it starts, or
/// after the app restarts with it, then twice as long after each round that
/// leaves a contact waiting, at most 5 min, with no limit (DECISIONS A5.8),
/// and at once when the connection comes back (FR-48).
///
/// Its state is whether a contact still waits after the last round, so
/// SCR-13 can say what the user can do meanwhile (USE-6).
class AlertRetryController extends Notifier<bool> {
  Incident? _incident;
  Timer? _nextRetry;
  StreamSubscription<bool>? _connectivityChanges;
  bool? _connected;
  int _failedRounds = 0;

  @override
  bool build() {
    ref
      ..onDispose(_stop)
      ..listen(
        emergencyProvider,
        (_, emergency) => _follow(emergency),
        fireImmediately: true,
      );
    return false;
  }

  void _follow(EmergencyState emergency) {
    final incident = switch (emergency) {
      EmergencyActive(:final incident) => incident,
      NoEmergency() || SafetyCheckPending() => null,
    };
    if (incident?.id == _incident?.id) {
      return;
    }
    final wasFollowing = _incident != null;
    _stop();
    if (wasFollowing) {
      state = false;
    }
    if (incident != null) {
      _start(incident);
    }
  }

  void _start(Incident incident) {
    _incident = incident;
    _failedRounds = 0;
    _connected = null;
    _connectivityChanges = ref
        .read(connectivityMonitorProvider)
        .readableChanges(ref.read(appLoggerProvider))
        .listen((connected) => _onConnectivityChanged(incident, connected));
    unawaited(_readConnection(incident));
    _retryLater(incident);
  }

  Future<void> _readConnection(Incident incident) async {
    final connected = await ref
        .read(connectivityMonitorProvider)
        .isConnectedOrAssumeOffline(ref.read(appLoggerProvider));
    if (_incident?.id == incident.id) {
      _connected ??= connected;
    }
  }

  void _onConnectivityChanged(Incident incident, bool connected) {
    final reconnected = connected && _connected == false;
    _connected = connected;
    if (reconnected) {
      unawaited(_retry(incident));
    }
  }

  void _retryLater(Incident incident) {
    _nextRetry?.cancel();
    _nextRetry = ref.read(timerStarterProvider)(
      retryWait(_failedRounds + 1),
      () => unawaited(_retry(incident)),
    );
  }

  Future<void> _retry(Incident incident) async {
    _nextRetry?.cancel();
    final waiting = await ref.read(alertOrchestratorProvider).retry(incident);
    if (!ref.mounted || _incident?.id != incident.id) {
      return;
    }
    state = waiting;
    if (waiting) {
      _failedRounds++;
      _retryLater(incident);
    }
  }

  void _stop() {
    _nextRetry?.cancel();
    _nextRetry = null;
    unawaited(_connectivityChanges?.cancel());
    _connectivityChanges = null;
    _incident = null;
  }
}

/// Whether a contact selected for SOS sharing still waits for the alert of
/// the emergency going on (FR-25).
final alertRetryProvider = NotifierProvider<AlertRetryController, bool>(
  AlertRetryController.new,
);
