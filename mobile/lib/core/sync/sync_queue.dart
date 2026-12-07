import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:safetysystem/core/domain/enums.dart';
import 'package:safetysystem/core/logging/app_logger.dart';
import 'package:safetysystem/core/network/api_request.dart';
import 'package:safetysystem/core/platform/connectivity_monitor.dart';
import 'package:safetysystem/core/sync/queue_processor.dart';
import 'package:safetysystem/core/sync/queued_operation_store.dart';
import 'package:safetysystem/core/time/clock.dart';

/// Starts a timer; tests pass their own to control time.
typedef TimerStarter = Timer Function(Duration wait, void Function() onEnd);

/// The app's queue of operations for the backend (FR-44, FR-45, FR-48).
///
/// Features queue every change for the backend here, online or not. The queue
/// sends it at once when the phone is connected, keeps it while it is not,
/// and sends everything when the connection comes back, emergency first.
/// Sending never runs twice at the same time.
final class SyncQueue {
  SyncQueue({
    required this._store,
    required this._processor,
    required this._connectivity,
    required this._clock,
    required this._logger,
    this._startTimer = Timer.new,
  });

  final QueuedOperationStore _store;
  final QueueProcessor _processor;
  final ConnectivityMonitor _connectivity;
  final Clock _clock;
  final AppLogger _logger;
  final TimerStarter _startTimer;

  StreamSubscription<bool>? _connectivityChanges;
  Timer? _nextAttempt;
  Future<void>? _sending;
  bool _sendAgain = false;
  bool _resumeAll = false;
  bool _connected = false;

  /// Called once at start-up. Sending starts in the background, beginning
  /// with the operations left from the last run, including any whose sending
  /// was interrupted (REL-2).
  Future<void> start() async {
    _connected = await _connectivity.isConnected();
    _connectivityChanges = _connectivity.changes.listen(_onConnectivityChanged);
    _resumeAll = true;
    unawaited(_sendDue());
  }

  /// Queues [request], which changes the record [id], and starts sending it
  /// when the phone is connected. Returns once it is saved; throws
  /// [QueueSaveFailure] when it can't be (FR-44).
  Future<void> enqueue({
    required String id,
    required OperationType type,
    required OperationPriority priority,
    required ApiRequest request,
  }) async {
    await _store.enqueue(
      id: id,
      type: type,
      priority: priority,
      request: request,
      now: _clock.now(),
    );
    unawaited(_sendDue());
  }

  /// Whether an operation for the record [id] is still waiting to be sent,
  /// for example a removal made offline.
  Future<bool> isQueued(String id) => _store.contains(id);

  /// Completes when the queue has stopped sending.
  @visibleForTesting
  Future<void> get idle => _sending ?? Future<void>.value();

  Future<void> dispose() async {
    _nextAttempt?.cancel();
    await _connectivityChanges?.cancel();
  }

  /// When the connection comes back, everything queued is sent at once,
  /// whatever it was waiting for (FR-48).
  void _onConnectivityChanged(bool connected) {
    final reconnected = connected && !_connected;
    _connected = connected;
    if (reconnected) {
      _resumeAll = true;
      unawaited(_sendDue());
    }
  }

  /// Sends what is due, unless sending is already under way, in which case
  /// that run goes round once more.
  Future<void> _sendDue() {
    final sending = _sending;
    if (sending != null) {
      _sendAgain = true;
      return sending;
    }
    return _sending = _sendWhileDue().whenComplete(() => _sending = null);
  }

  Future<void> _sendWhileDue() async {
    try {
      do {
        _sendAgain = false;
        if (_resumeAll) {
          _resumeAll = false;
          await _store.resumeAll(_clock.now());
        }
        if (!_connected) {
          return;
        }
        await _processor.processDue();
      } while (_sendAgain);
      await _scheduleNextAttempt();
    } on Exception catch (error, stackTrace) {
      _logger.error('Sending the queued operations failed.', error, stackTrace);
    }
  }

  /// Wakes the queue when the operation at its head may be tried again.
  Future<void> _scheduleNextAttempt() async {
    _nextAttempt?.cancel();
    final next = await _store.next();
    if (next == null) {
      return;
    }
    final wait = next.nextAttemptAt.difference(_clock.now());
    _nextAttempt = _startTimer(
      wait.isNegative ? Duration.zero : wait,
      () => unawaited(_sendDue()),
    );
  }
}
