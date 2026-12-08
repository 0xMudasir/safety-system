import 'package:safetysystem/core/domain/enums.dart';
import 'package:safetysystem/core/ids/id_generator.dart';
import 'package:safetysystem/core/logging/app_logger.dart';
import 'package:safetysystem/core/logging/run_isolated.dart';
import 'package:safetysystem/core/platform/connectivity_monitor.dart';
import 'package:safetysystem/core/platform/location_source.dart';
import 'package:safetysystem/core/platform/sms_sender.dart';
import 'package:safetysystem/core/time/clock.dart';
import 'package:safetysystem/features/alerts/domain/alert_sources.dart';
import 'package:safetysystem/features/alerts/domain/emergency_alert.dart';
import 'package:safetysystem/features/emergency/domain/emergency_sources.dart';
import 'package:safetysystem/features/emergency/domain/incident.dart';

/// M4's side of an emergency: alerts each trusted contact the user selected
/// for SOS sharing, and no one else (FR-22, FR-23, FR-26, BR-5, BR-6), and
/// alerts again those it hasn't reached yet (FR-25).
///
/// With internet, one push request reaches them all through the backend.
/// Without it, or for the contacts the push didn't reach, the phone sends
/// each of them an SMS when it can. When neither channel can go, the alerts
/// wait, shown as pending, for the next [retry].
///
/// Each contact's alert is kept on the phone as it changes, so the Emergency
/// active screen shows it (FR-27), and each SMS result is queued for the
/// backend (API-19). A failure for one contact never stops the others
/// (FR-26), and an alert that can't be kept or queued is still sent (BR-14).
///
/// One round of alerts runs at a time, so two never reach the same contact
/// at once (FR-25), and none starts or goes on once the emergency has ended.
final class AlertOrchestrator implements EmergencyCommunicator {
  AlertOrchestrator({
    required this._local,
    required this._connectivity,
    required this._push,
    required this._sms,
    required this._sync,
    required this._ids,
    required this._clock,
    required this._logger,
  });

  final LocalAlerts _local;
  final ConnectivityMonitor _connectivity;
  final PushAlertChannel _push;
  final SmsAlertChannel _sms;
  final AlertSync _sync;
  final IdGenerator _ids;
  final Clock _clock;
  final AppLogger _logger;

  /// The emergencies that have ended since the app started.
  final _ended = <String>{};

  /// Completes when the round under way, if any, has finished.
  Future<void> _lastRound = Future<void>.value();

  @override
  Future<void> emergencyStarted(Incident incident) => _afterLastRound(() async {
    final recipients = await _local.recipientsOf(incident.id);
    if (recipients.isEmpty) {
      _logger.warn('No contact is selected for SOS sharing to alert');
      return;
    }
    await _alert(incident, recipients, kept: const {});
  });

  /// Alerts again each selected contact the alert hasn't reached yet, by the
  /// channel that can go now (FR-25). A contact it has reached is never
  /// alerted twice. Returns whether any contact still waits. A round that
  /// fails is logged, and its contacts count as waiting, so the retries go
  /// on.
  Future<bool> retry(Incident incident) => _afterLastRound(() async {
    try {
      return await _retryRound(incident);
    } on Exception catch (error, stackTrace) {
      _logger.error(
        'The emergency alerts could not be retried',
        error,
        stackTrace,
      );
      return true;
    }
  });

  Future<bool> _retryRound(Incident incident) async {
    if (_hasEnded(incident)) {
      return false;
    }
    final kept = {
      for (final alert in await _local.alertsOf(incident.id))
        alert.trustedContactId: alert,
    };
    final owed = [
      for (final recipient in await _local.recipientsOf(incident.id))
        if (kept[recipient.trustedContactId]?.status != AlertStatus.successful)
          recipient,
    ];
    if (owed.isEmpty) {
      return false;
    }
    _logger.info('Retrying ${owed.length} emergency alerts');
    final notReached = await _alert(incident, owed, kept: kept);
    return notReached.isNotEmpty && !_hasEnded(incident);
  }

  /// Stops the alerts: no round starts or goes on, and once the one under
  /// way has finished, each alert still waiting for a retry is kept as
  /// failed (FR-25, FR-27). One whose result isn't known stays pending.
  @override
  Future<void> emergencyEnded(Incident incident) {
    _ended.add(incident.id);
    return _afterLastRound(() async {
      for (final alert in await _local.alertsOf(incident.id)) {
        if (alert.status == AlertStatus.retrying) {
          await _keepResult(
            EmergencyAlert(
              id: alert.id,
              incidentId: alert.incidentId,
              trustedContactId: alert.trustedContactId,
              channel: alert.channel,
              status: AlertStatus.failed,
              attemptCount: alert.attemptCount,
              createdAt: alert.createdAt,
              lastAttemptAt: alert.lastAttemptAt,
              failureReason: alert.failureReason,
            ),
          );
        }
      }
    });
  }

  /// Runs [round] once the round before it has finished. A round that fails
  /// passes its error to its caller and doesn't stop the next.
  Future<T> _afterLastRound<T>(Future<T> Function() round) {
    final result = _lastRound.then((_) => round());
    _lastRound = result.then<void>((_) {}, onError: (Object _) {});
    return result;
  }

  bool _hasEnded(Incident incident) => _ended.contains(incident.id);

  /// Alerts [owed] by push when online, then by SMS those the push didn't
  /// reach. [kept] holds each contact's alert so far. Returns the contacts
  /// still not reached.
  Future<List<AlertRecipient>> _alert(
    Incident incident,
    List<AlertRecipient> owed, {
    required Map<String, EmergencyAlert> kept,
  }) async {
    final notReached = await _connectivity.isConnectedOrAssumeOffline(_logger)
        ? await _pushTo(incident, owed, kept: kept)
        : owed;
    if (notReached.isEmpty) {
      _logger.info('All ${owed.length} emergency alerts were pushed');
      return const [];
    }
    if (!await _smsIsAvailable()) {
      _logger.warn(
        '${notReached.length} of ${owed.length} emergency alerts wait '
        'for a retry: no channel is available',
      );
      return notReached;
    }
    return _smsTo(incident, notReached, kept: kept);
  }

  /// Pushes the alert to [owed], with the latest location the phone has, and
  /// keeps each one's result. The SMS alerts that reached their contacts go
  /// along, so the backend pushes to none of them (FR-25). Returns the
  /// contacts it didn't reach: all of them when the backend can't be reached.
  Future<List<AlertRecipient>> _pushTo(
    Incident incident,
    List<AlertRecipient> owed, {
    required Map<String, EmergencyAlert> kept,
  }) async {
    final List<PushAlertResult> results;
    try {
      results = await _push.send(
        incident,
        attemptId: _ids.newId(),
        location: await _latestLocationOf(incident),
        reachedBySms: [
          for (final alert in kept.values)
            if (alert.channel == AlertChannel.sms &&
                alert.status == AlertStatus.successful)
              alert,
        ],
      );
    } on Exception catch (error, stackTrace) {
      _logger.error(
        'The emergency alerts could not be pushed',
        error,
        stackTrace,
      );
      return owed;
    }
    final attemptedAt = _clock.now();
    final resultOf = {
      for (final result in results) result.trustedContactId: result,
    };
    final notReached = <AlertRecipient>[];
    for (final recipient in owed) {
      final result = resultOf[recipient.trustedContactId];
      if (result != null) {
        final earlier = kept[recipient.trustedContactId];
        final again = earlier != null && earlier.id == result.alertId;
        await _keep(
          EmergencyAlert(
            id: result.alertId,
            incidentId: incident.id,
            trustedContactId: recipient.trustedContactId,
            channel: AlertChannel.push,
            status: _afterAttempt(result.status),
            attemptCount: again ? earlier.attemptCount + 1 : 1,
            createdAt: again ? earlier.createdAt : attemptedAt,
            lastAttemptAt: attemptedAt,
          ),
        );
      }
      if (result?.status != AlertStatus.successful) {
        notReached.add(recipient);
      }
    }
    return notReached;
  }

  /// A location the phone can't read never holds the alert back (BR-14).
  Future<LocationFix?> _latestLocationOf(Incident incident) async {
    try {
      return await _local.latestLocationOf(incident.id);
    } on Exception catch (error, stackTrace) {
      _logger.error(
        'The location for the emergency alerts could not be read',
        error,
        stackTrace,
      );
      return null;
    }
  }

  /// Sends the SMS one after another, as iOS can show only one message to
  /// send at a time (CLAUDE.md §7), and stops once the emergency has ended.
  /// Returns the contacts it didn't reach.
  Future<List<AlertRecipient>> _smsTo(
    Incident incident,
    List<AlertRecipient> recipients, {
    required Map<String, EmergencyAlert> kept,
  }) async {
    final notSent = <AlertRecipient>[];
    for (var index = 0; index < recipients.length; index++) {
      if (_hasEnded(incident)) {
        _logger.info('The emergency ended, so its alert SMS stopped');
        return [...notSent, ...recipients.sublist(index)];
      }
      if (!await _smsToOne(incident, recipients[index], kept: kept)) {
        notSent.add(recipients[index]);
      }
    }
    if (notSent.isNotEmpty) {
      _logger.warn(
        '${notSent.length} of ${recipients.length} emergency alert SMS were '
        'not sent',
      );
    }
    return notSent;
  }

  /// Keeps the alert as pending while the SMS goes, then keeps its result and
  /// queues it for the backend. An SMS tried again keeps its ID, so the
  /// backend counts the attempts of one alert (BR-13). Returns whether it
  /// was sent.
  Future<bool> _smsToOne(
    Incident incident,
    AlertRecipient recipient, {
    required Map<String, EmergencyAlert> kept,
  }) async {
    final earlier = kept[recipient.trustedContactId];
    final previous = earlier?.channel == AlertChannel.sms ? earlier : null;
    final pending = EmergencyAlert(
      id: previous?.id ?? _ids.newId(),
      incidentId: incident.id,
      trustedContactId: recipient.trustedContactId,
      channel: AlertChannel.sms,
      status: AlertStatus.pending,
      attemptCount: previous?.attemptCount ?? 0,
      createdAt: previous?.createdAt ?? _clock.now(),
      lastAttemptAt: previous?.lastAttemptAt,
    );
    await _keep(pending);
    final outcome = await _sendSms(incident, recipient);
    await _keepResult(
      EmergencyAlert(
        id: pending.id,
        incidentId: pending.incidentId,
        trustedContactId: pending.trustedContactId,
        channel: pending.channel,
        status: _afterAttempt(
          outcome == SmsOutcome.sent
              ? AlertStatus.successful
              : AlertStatus.failed,
        ),
        attemptCount: pending.attemptCount + 1,
        createdAt: pending.createdAt,
        lastAttemptAt: _clock.now(),
        failureReason: switch (outcome) {
          SmsOutcome.sent => null,
          SmsOutcome.failed => SmsFailureReason.notSent,
          SmsOutcome.cancelled => SmsFailureReason.cancelled,
        },
      ),
    );
    return outcome == SmsOutcome.sent;
  }

  Future<SmsOutcome> _sendSms(
    Incident incident,
    AlertRecipient recipient,
  ) async {
    try {
      return await _sms.send(incident, recipient);
    } on Exception catch (error, stackTrace) {
      _logger.error('An emergency alert SMS failed', error, stackTrace);
      return SmsOutcome.failed;
    }
  }

  /// When the phone can't tell, it tries: a failed SMS is kept and retried,
  /// while one held back might never go.
  Future<bool> _smsIsAvailable() async {
    try {
      return await _sms.isAvailable();
    } on Exception catch (error, stackTrace) {
      _logger.error(
        'The phone could not tell if it can send SMS',
        error,
        stackTrace,
      );
      return true;
    }
  }

  /// Keeps [alert], and queues it for the backend when it is an SMS alert:
  /// the backend has its own record of each push.
  Future<void> _keepResult(EmergencyAlert alert) async {
    await _keep(alert);
    if (alert.channel == AlertChannel.sms) {
      await runIsolated(
        _logger,
        () => _sync.smsAlertChanged(alert),
        'An emergency alert SMS could not be queued for the backend',
      );
    }
  }

  Future<void> _keep(EmergencyAlert alert) => runIsolated(
    _logger,
    () => _local.save(alert),
    'An emergency alert could not be kept on the phone',
  );
}

/// While the emergency is active, a failed attempt is tried again, so the
/// alert is retrying; it is failed only once the retries stop (FR-25, FR-27).
AlertStatus _afterAttempt(AlertStatus status) =>
    status == AlertStatus.failed ? AlertStatus.retrying : status;
