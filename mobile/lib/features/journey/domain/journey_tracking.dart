import 'dart:async';

import 'package:safetysystem/core/constants.dart';
import 'package:safetysystem/core/platform/background_location_keeper.dart';
import 'package:safetysystem/core/time/timer_starter.dart';
import 'package:safetysystem/features/journey/domain/journey_service.dart';

/// Tracks the user's location while their journey goes on, and only then
/// (FR-15, UC-06): a reading at its start and every 15 s after (DECISIONS
/// A5.6, PER-2), one at a time, kept on the phone only (FR-20). The phone's
/// background location keeps the app running in the background or closed
/// and the phone locked, with an ongoing notification (ADR-13, UI-5,
/// D-046). Once the journey ends no reading starts, and one under way keeps
/// nothing ([JourneyService.recordLocation]).
final class JourneyTracking {
  JourneyTracking({
    required this._journeys,
    required this._background,
    required this._timers,
  });

  final JourneyService _journeys;
  final BackgroundLocationKeeper _background;
  final TimerStarter _timers;

  Timer? _next;
  Future<void>? _reading;

  /// Follows the journey going on, [journeyId], each time it changes: tracks
  /// it while one goes on, and stops when there is none (null).
  void follow(String? journeyId) {
    _cancelNext();
    _background.need(BackgroundLocationNeed.journey, needed: journeyId != null);
    if (journeyId != null) {
      _read(journeyId);
    }
  }

  /// When the app closes: no reading starts after it. Background location
  /// stays as it is, since the journey goes on.
  void dispose() => _cancelNext();

  void _read(String journeyId) {
    _next = _timers(
      AppConstants.journeyLocationInterval,
      () => _read(journeyId),
    );
    _reading ??= _journeys
        .recordLocation(journeyId)
        .whenComplete(() => _reading = null);
  }

  void _cancelNext() {
    _next?.cancel();
    _next = null;
  }
}
