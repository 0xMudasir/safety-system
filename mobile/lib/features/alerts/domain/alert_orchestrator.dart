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

/// M4's side of a started emergency: alerts each trusted contact the user
/// selected for SOS sharing, and no one else (FR-22, FR-23, FR-26, BR-5,
/// BR-6).
///
/// With internet, one push request reaches them all through the backend.
/// Without it, or for the contacts the push didn't reach, the phone sends
/// each of them an SMS when it can. When neither channel can go, the alerts
/// wait, shown as pending, for the retries (FR-25, step C4).
///
/// Each contact's alert is kept on the phone as it changes, so the Emergency
/// active screen shows it (FR-27), and each SMS result is queued for the
/// backend (API-19). A failure for one contact never stops the others
/// (FR-26), and an alert that can't be kept or queued is still sent (BR-14).
final class AlertOrchestrator implements EmergencyCommunicator {
  const AlertOrchestrator({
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

  @override
  Future<void> emergencyStarted(Incident incident) async {
    final recipients = await _local.recipientsOf(incident.id);
    if (recipients.isEmpty) {
      _logger.warn('No contact is selected for SOS sharing to alert');
      return;
    }
    final notReached = await _connectivity.isConnectedOrAssumeOffline(_logger)
        ? await _pushTo(incident, recipients)
        : recipients;
    if (notReached.isEmpty) {
      _logger.info('All ${recipients.length} emergency alerts were pushed');
      return;
    }
    if (!await _smsIsAvailable()) {
      _logger.warn(
        '${notReached.length} of ${recipients.length} emergency alerts wait '
        'for a retry: no channel is available',
      );
      return;
    }
    await _smsTo(incident, notReached);
  }

  /// Pushes the alert to [recipients], with the latest location the phone
  /// has, and keeps each one's result. Returns the recipients it didn't
  /// reach: all of them when the backend can't be reached.
  Future<List<AlertRecipient>> _pushTo(
    Incident incident,
    List<AlertRecipient> recipients,
  ) async {
    final List<PushAlertResult> results;
    try {
      results = await _push.send(
        incident,
        attemptId: _ids.newId(),
        location: await _latestLocationOf(incident),
      );
    } on Exception catch (error, stackTrace) {
      _logger.error(
        'The emergency alerts could not be pushed',
        error,
        stackTrace,
      );
      return recipients;
    }
    final attemptedAt = _clock.now();
    final resultOf = {
      for (final result in results) result.trustedContactId: result,
    };
    final notReached = <AlertRecipient>[];
    for (final recipient in recipients) {
      final result = resultOf[recipient.trustedContactId];
      if (result != null) {
        await _keep(
          EmergencyAlert(
            id: result.alertId,
            incidentId: incident.id,
            trustedContactId: recipient.trustedContactId,
            channel: AlertChannel.push,
            status: result.status,
            attemptCount: 1,
            createdAt: attemptedAt,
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
  /// send at a time (CLAUDE.md §7).
  Future<void> _smsTo(
    Incident incident,
    List<AlertRecipient> recipients,
  ) async {
    var notSent = 0;
    for (final recipient in recipients) {
      if (!await _smsToOne(incident, recipient)) {
        notSent++;
      }
    }
    if (notSent > 0) {
      _logger.warn(
        '$notSent of ${recipients.length} emergency alert SMS were not sent',
      );
    }
  }

  /// Keeps the alert as pending while the SMS goes, then keeps its result and
  /// queues it for the backend. Returns whether it was sent.
  Future<bool> _smsToOne(Incident incident, AlertRecipient recipient) async {
    final createdAt = _clock.now();
    final pending = EmergencyAlert(
      id: _ids.newId(),
      incidentId: incident.id,
      trustedContactId: recipient.trustedContactId,
      channel: AlertChannel.sms,
      status: AlertStatus.pending,
      attemptCount: 0,
      createdAt: createdAt,
    );
    await _keep(pending);
    final outcome = await _sendSms(incident, recipient);
    final result = EmergencyAlert(
      id: pending.id,
      incidentId: pending.incidentId,
      trustedContactId: pending.trustedContactId,
      channel: pending.channel,
      status: outcome == SmsOutcome.sent
          ? AlertStatus.successful
          : AlertStatus.failed,
      attemptCount: 1,
      createdAt: createdAt,
      lastAttemptAt: _clock.now(),
      failureReason: switch (outcome) {
        SmsOutcome.sent => null,
        SmsOutcome.failed => SmsFailureReason.notSent,
        SmsOutcome.cancelled => SmsFailureReason.cancelled,
      },
    );
    await _keep(result);
    await runIsolated(
      _logger,
      () => _sync.smsAlertChanged(result),
      'An emergency alert SMS could not be queued for the backend',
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

  Future<void> _keep(EmergencyAlert alert) => runIsolated(
    _logger,
    () => _local.save(alert),
    'An emergency alert could not be kept on the phone',
  );
}
