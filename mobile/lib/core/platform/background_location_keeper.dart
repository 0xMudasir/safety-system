import 'dart:async';

import 'package:safetysystem/core/logging/app_logger.dart';
import 'package:safetysystem/core/platform/background_location.dart';
import 'package:safetysystem/core/platform/ongoing_notice.dart';

/// What needs the phone's location in the background (ADR-13).
enum BackgroundLocationNeed {
  /// The location shared during an emergency (FR-24, D-043).
  emergency,

  /// The location tracked during a journey (FR-15, D-046).
  journey,
}

/// Keeps [BackgroundLocation] on while anything needs it, and off once
/// nothing does, so ending an emergency never stops a journey's tracking, or
/// the other way round (DECISIONS D-046). Needs told in the same moment are
/// settled together, so the app starting with a journey doesn't stop and
/// start it again. The first settling also stops it when nothing needs it,
/// for example when the app was stopped as the last need ended.
final class BackgroundLocationKeeper {
  BackgroundLocationKeeper({
    required this._background,
    required this._notice,
    required this._logger,
  });

  final BackgroundLocation _background;

  /// The notification, in the user's language at the time it starts.
  final OngoingNotice Function() _notice;
  final AppLogger _logger;

  final _needs = <BackgroundLocationNeed>{};

  /// Whether the phone was last asked to keep it on; null before the first
  /// settling, and after a start the phone refused, so the next is tried.
  bool? _on;
  Future<void> _settling = Future.value();

  /// Whether [need] needs it now.
  void need(BackgroundLocationNeed need, {required bool needed}) {
    if (needed) {
      _needs.add(need);
    } else {
      _needs.remove(need);
    }
    _settling = _settling.then((_) => _settle());
  }

  Future<void> _settle() async {
    final wanted = _needs.isNotEmpty;
    if (!_background.isAvailable || wanted == _on) {
      return;
    }
    _on = wanted;
    if (wanted) {
      await _start();
    } else {
      await _stop();
    }
  }

  Future<void> _start() async {
    try {
      await _background.start(_notice());
      _logger.info('Location in the background started');
    } on BackgroundLocationFailure catch (failure, stackTrace) {
      // The location is still read while the app runs.
      _on = null;
      _logger.error(
        'Location in the background could not start',
        failure,
        stackTrace,
      );
    }
  }

  Future<void> _stop() async {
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
