import 'dart:async';

import 'package:safetysystem/core/constants.dart';
import 'package:safetysystem/core/domain/enums.dart';
import 'package:safetysystem/core/logging/app_logger.dart';
import 'package:safetysystem/core/logging/run_isolated.dart';
import 'package:safetysystem/core/platform/background_location_keeper.dart';
import 'package:safetysystem/core/time/timer_starter.dart';
import 'package:safetysystem/features/journey/domain/journey_monitor.dart';
import 'package:safetysystem/features/journey/domain/journey_progress.dart';
import 'package:safetysystem/features/journey/domain/journey_service.dart';

/// Starts a safety check for an anomaly of the journey [journeyId] (FR-19,
/// BR-1). None starts while an emergency or another check goes on.
typedef SafetyCheckStarter = Future<void> Function(
  RiskEventReason reason, {
  required String journeyId,
});

/// Tracks and monitors the user's journey while it goes on, and only then
/// (FR-15 to FR-19, UC-06): a reading at its start and every 15 s after
/// (DECISIONS A5.6, PER-2), one at a time, kept on the phone only (FR-20).
/// Each place kept is checked against the route at once (PER-3), and each
/// reading, with or without a place, updates the arrival time and checks for
/// a delay ([JourneyMonitor]); an anomaly starts a safety check. The phone's
/// background location keeps the app running in the background or closed
/// and the phone locked, with an ongoing notification (ADR-13, UI-5, D-046).
/// Once the journey ends no reading starts, and one under way keeps nothing
/// and checks nothing.
final class JourneyTracking {
  JourneyTracking({
    required this._journeys,
    required this._background,
    required this._timers,
    required this._startSafetyCheck,
    required this._showProgress,
    required this._logger,
  });

  final JourneyService _journeys;
  final BackgroundLocationKeeper _background;
  final TimerStarter _timers;
  final SafetyCheckStarter _startSafetyCheck;

  /// Where the user is on the journey; null when there is none.
  final void Function(JourneyProgress? progress) _showProgress;
  final AppLogger _logger;

  Timer? _next;
  Future<void>? _reading;

  /// The monitoring of the journey followed; null when there is none.
  Future<JourneyMonitor?>? _monitor;

  /// Follows the journey going on, [journeyId], each time it changes: tracks
  /// it while one goes on, and stops when there is none (null).
  void follow(String? journeyId) {
    _cancelNext();
    if (_monitor != null) {
      // The journey followed until now shows no progress any more.
      _showProgress(null);
    }
    final monitoring = _monitor = journeyId == null
        ? null
        : _journeys.monitorOf(journeyId);
    _background.need(BackgroundLocationNeed.journey, needed: journeyId != null);
    if (journeyId != null && monitoring != null) {
      unawaited(_showKnownProgress(monitoring));
      _read(journeyId);
    }
  }

  /// When the app closes: no reading starts after it, and one under way
  /// checks nothing. Background location stays as it is, since the journey
  /// goes on.
  void dispose() {
    _cancelNext();
    _monitor = null;
  }

  void _read(String journeyId) {
    _next = _timers(
      AppConstants.journeyLocationInterval,
      () => _read(journeyId),
    );
    final monitoring = _monitor;
    if (monitoring != null) {
      _reading ??= _readAndCheck(
        journeyId,
        monitoring,
      ).whenComplete(() => _reading = null);
    }
  }

  /// Shows where the user was at the last place kept, as soon as the
  /// journey is read, so SCR-11 doesn't wait for the first reading; unless
  /// the journey changed meanwhile.
  Future<void> _showKnownProgress(Future<JourneyMonitor?> monitoring) async {
    final monitor = await monitoring;
    if (monitor != null && identical(monitoring, _monitor)) {
      _showProgress(monitor.progress);
    }
  }

  /// One reading, then the monitoring of what it found (UC-06 steps 2 to 8),
  /// unless the journey changed meanwhile. The monitoring is read from the
  /// phone before the reading is kept, so it never counts that reading twice.
  Future<void> _readAndCheck(
    String journeyId,
    Future<JourneyMonitor?> monitoring,
  ) async {
    final monitor = await monitoring;
    final place = await _journeys.recordLocation(journeyId);
    if (monitor == null || !identical(monitoring, _monitor)) {
      return;
    }
    final reason = monitor.evaluate(place);
    _showProgress(monitor.progress);
    if (reason != null) {
      await runIsolated(
        _logger,
        () => _startSafetyCheck(reason, journeyId: journeyId),
        'The safety check of a journey could not start',
      );
    }
  }

  void _cancelNext() {
    _next?.cancel();
    _next = null;
  }
}
