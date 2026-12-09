import 'dart:async';

import 'package:safetysystem/core/constants.dart';
import 'package:safetysystem/core/logging/app_logger.dart';
import 'package:safetysystem/core/platform/background_location.dart';
import 'package:safetysystem/core/platform/ongoing_notice.dart';
import 'package:safetysystem/core/time/timer_starter.dart';
import 'package:safetysystem/features/emergency/domain/emergency_service.dart';
import 'package:safetysystem/features/emergency/domain/emergency_state.dart';
import 'package:safetysystem/features/emergency/domain/incident.dart';

/// Shares the user's location with their contacts while their emergency goes
/// on, and only then (FR-24, SEC-6, PRV-3): a reading every 15 s after the
/// one at its start (DECISIONS A5.7), one at a time, while the phone's
/// background location keeps the app running in the background or closed
/// (ADR-13, D-043). Once the emergency ends no reading starts, and one under
/// way keeps nothing ([EmergencyService.recordLocation]).
final class EmergencyLocationSharing {
  EmergencyLocationSharing({
    required this._emergencies,
    required this._background,
    required this._notice,
    required this._timers,
    required this._logger,
  });

  final EmergencyService _emergencies;
  final BackgroundLocation _background;

  /// The notification, in the user's language at the time it starts.
  final OngoingNotice Function() _notice;
  final TimerStarter _timers;
  final AppLogger _logger;

  bool _following = false;
  Incident? _incident;
  Timer? _next;
  Future<void>? _reading;

  /// Follows [emergency]: shares the location while one goes on, and stops
  /// when there is none. The first call also stops background location left
  /// on, for example when the app was stopped as the emergency ended.
  void follow(EmergencyState emergency) {
    final incident = switch (emergency) {
      EmergencyActive(:final incident) => incident,
      NoEmergency() || SafetyCheckPending() => null,
    };
    if (_following && incident?.id == _incident?.id) {
      return;
    }
    _following = true;
    _cancelNext();
    _incident = incident;
    if (incident == null) {
      unawaited(_stopBackground());
    } else {
      unawaited(_startBackground());
      _readLater(incident);
    }
  }

  /// When the app closes: no reading starts after it. Background location
  /// stays as it is, since the emergency goes on.
  void dispose() {
    _cancelNext();
    _incident = null;
  }

  void _readLater(Incident incident) {
    _next = _timers(
      AppConstants.emergencyLocationInterval,
      () => _read(incident),
    );
  }

  void _read(Incident incident) {
    _readLater(incident);
    _reading ??= _emergencies
        .recordLocation(incident)
        .whenComplete(() => _reading = null);
  }

  void _cancelNext() {
    _next?.cancel();
    _next = null;
  }

  Future<void> _startBackground() async {
    if (!_background.isAvailable) {
      return;
    }
    try {
      await _background.start(_notice());
      _logger.info('Location in the background started');
    } on BackgroundLocationFailure catch (failure, stackTrace) {
      // The location is still shared while the app runs.
      _logger.error(
        'Location in the background could not start',
        failure,
        stackTrace,
      );
    }
  }

  Future<void> _stopBackground() async {
    if (!_background.isAvailable) {
      return;
    }
    try {
      await _background.stop();
    } on BackgroundLocationFailure catch (failure, stackTrace) {
      _logger.error(
        'Location in the background could not stop',
        failure,
        stackTrace,
      );
    }
  }
}
