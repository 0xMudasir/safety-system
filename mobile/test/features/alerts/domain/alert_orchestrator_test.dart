import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:safetysystem/core/domain/enums.dart';
import 'package:safetysystem/core/network/api_failure.dart';
import 'package:safetysystem/core/platform/location_source.dart';
import 'package:safetysystem/core/platform/sms_sender.dart';
import 'package:safetysystem/features/alerts/domain/alert_orchestrator.dart';
import 'package:safetysystem/features/alerts/domain/alert_sources.dart';
import 'package:safetysystem/features/alerts/domain/emergency_alert.dart';
import 'package:safetysystem/features/emergency/domain/incident.dart';

import '../../../support/counting_ids.dart';
import '../../../support/database_rows.dart';
import '../../../support/fake_alert_channels.dart';
import '../../../support/fake_clock.dart';
import '../../../support/fake_connectivity_monitor.dart';
import '../../../support/recording_alert_sync.dart';
import '../../../support/recording_local_alerts.dart';
import '../../../support/recording_logger.dart';

const _ali = AlertRecipient(
  trustedContactId: 'contact-1',
  phoneNumber: '+923001111111',
);
const _hina = AlertRecipient(
  trustedContactId: 'contact-2',
  phoneNumber: '+923002222222',
);
const _sara = AlertRecipient(
  trustedContactId: 'contact-3',
  phoneNumber: '+923003333333',
);

void main() {
  final incident = Incident(
    id: 'incident-1',
    trigger: IncidentTrigger.manual,
    startedAt: testTime,
  );

  late RecordingLocalAlerts local;
  late FakeConnectivityMonitor connectivity;
  late FakePushAlertChannel push;
  late FakeSmsAlertChannel sms;
  late RecordingAlertSync sync;
  late FakeClock clock;
  late RecordingLogger logger;
  late AlertOrchestrator orchestrator;

  setUp(() {
    local = RecordingLocalAlerts()..recipients = const [_ali, _hina, _sara];
    connectivity = FakeConnectivityMonitor(connected: true);
    push = FakePushAlertChannel();
    sms = FakeSmsAlertChannel();
    sync = RecordingAlertSync();
    clock = FakeClock(testTime);
    logger = RecordingLogger();
    orchestrator = AlertOrchestrator(
      local: local,
      connectivity: connectivity,
      push: push,
      sms: sms,
      sync: sync,
      ids: CountingIds('alert'),
      clock: clock,
      logger: logger,
    );
  });
  tearDown(() => connectivity.close());

  /// The push alert the phone keeps for [recipient] after one attempt.
  EmergencyAlert pushAlert(
    AlertRecipient recipient, {
    AlertStatus status = AlertStatus.successful,
  }) => EmergencyAlert(
    id: 'server-${recipient.trustedContactId}',
    incidentId: incident.id,
    trustedContactId: recipient.trustedContactId,
    channel: AlertChannel.push,
    status: status,
    attemptCount: 1,
    createdAt: testTime,
    lastAttemptAt: testTime,
  );

  /// The SMS alert the phone keeps for [recipient] under [id], before it is
  /// sent.
  EmergencyAlert pendingSms(AlertRecipient recipient, String id) =>
      EmergencyAlert(
        id: id,
        incidentId: incident.id,
        trustedContactId: recipient.trustedContactId,
        channel: AlertChannel.sms,
        status: AlertStatus.pending,
        attemptCount: 0,
        createdAt: testTime,
      );

  /// The SMS alert the phone keeps for [recipient] under [id], once sent or
  /// failed.
  EmergencyAlert smsAlert(
    AlertRecipient recipient,
    String id, {
    AlertStatus status = AlertStatus.successful,
    String? failureReason,
  }) => EmergencyAlert(
    id: id,
    incidentId: incident.id,
    trustedContactId: recipient.trustedContactId,
    channel: AlertChannel.sms,
    status: status,
    attemptCount: 1,
    createdAt: testTime,
    lastAttemptAt: testTime,
    failureReason: failureReason,
  );

  List<(LogLevel, String)> logsAt(LogLevel level) =>
      logger.entries.where((entry) => entry.$1 == level).toList();

  group('With internet (FR-22, BR-5)', () {
    test('FR-22 FR-26 one push request reaches all three selected contacts, '
        'and no SMS goes', () async {
      push.results = [
        pushedTo('contact-1'),
        pushedTo('contact-2'),
        pushedTo('contact-3'),
      ];

      await orchestrator.emergencyStarted(incident);

      final attempt = push.attempts.single;
      expect(
        (attempt.incident, attempt.attemptId, attempt.location),
        (incident, 'alert-1', null),
      );
      expect(attempt.reachedBySms, isEmpty);
      expect(local.saved, [
        pushAlert(_ali),
        pushAlert(_hina),
        pushAlert(_sara),
      ]);
      expect(sms.sentTo, isEmpty);
      expect(sync.queued, isEmpty);
      expect(logger.entries, [
        (LogLevel.info, 'All 3 emergency alerts were pushed'),
      ]);
    });

    test('FR-22 FR-26 FR-27 a contact the push failed for is retrying, gets '
        'an SMS, and the others none', () async {
      push.results = [
        pushedTo('contact-1'),
        pushedTo('contact-2', status: AlertStatus.failed),
        pushedTo('contact-3'),
      ];

      await orchestrator.emergencyStarted(incident);

      expect(sms.sentTo, [_hina]);
      expect(local.saved, [
        pushAlert(_ali),
        pushAlert(_hina, status: AlertStatus.retrying),
        pushAlert(_sara),
        pendingSms(_hina, 'alert-2'),
        smsAlert(_hina, 'alert-2'),
      ]);
    });

    test('FR-23 SEC-8 an SMS after a failed push that also fails is '
        'counted among the SMS tried', () async {
      push.results = [
        pushedTo('contact-1'),
        pushedTo('contact-2', status: AlertStatus.failed),
        pushedTo('contact-3'),
      ];
      sms.outcomeOf['contact-2'] = SmsOutcome.failed;

      await orchestrator.emergencyStarted(incident);

      expect(logger.entries, [
        (LogLevel.warn, '1 of 1 emergency alert SMS were not sent'),
      ]);
    });

    test('FR-22 a contact the push has not reached yet also gets an SMS, as '
        'does one missing from the answer', () async {
      push.results = [
        pushedTo('contact-1'),
        pushedTo('contact-2', status: AlertStatus.pending),
      ];

      await orchestrator.emergencyStarted(incident);

      expect(sms.sentTo, [_hina, _sara]);
      expect(local.kept['contact-3'], smsAlert(_sara, 'alert-3'));
    });

    test('FR-22 FR-42 when the backend can\'t be reached, every contact gets '
        'an SMS', () async {
      push.failure = ApiUnreachable(Exception('No route to host.'));

      await orchestrator.emergencyStarted(incident);

      expect(sms.sentTo, [_ali, _hina, _sara]);
      expect(local.kept.values, [
        smsAlert(_ali, 'alert-2'),
        smsAlert(_hina, 'alert-3'),
        smsAlert(_sara, 'alert-4'),
      ]);
      expect(logsAt(LogLevel.error).single.$2, contains('pushed'));
    });

    test('BR-6 an answer for a contact not selected on the phone is not kept, '
        'and gets no SMS', () async {
      local.recipients = const [_ali];
      push.results = [
        pushedTo('contact-1'),
        pushedTo('contact-9', status: AlertStatus.failed),
      ];

      await orchestrator.emergencyStarted(incident);

      expect(local.saved, [pushAlert(_ali)]);
      expect(sms.sentTo, isEmpty);
    });
  });

  group('The location in the push (FR-24)', () {
    setUp(() => push.results = [pushedTo('contact-1')]);

    test('FR-24 the push carries the latest location the phone has for the '
        'emergency', () async {
      final fix = LocationFix(
        latitude: 33.6844,
        longitude: 73.0479,
        accuracyMeters: 12,
        recordedAt: testTime,
      );
      local.location = fix;

      await orchestrator.emergencyStarted(incident);

      expect(push.attempts.single.location, fix);
    });

    test(
      "BR-14 a location the phone can't read doesn't hold the push back",
      () async {
        local.failLocation = true;

        await orchestrator.emergencyStarted(incident);

        expect(push.attempts.single.location, isNull);
        expect(logsAt(LogLevel.error), hasLength(1));
      },
    );
  });

  group('Without internet, by SMS (FR-23, BR-5)', () {
    setUp(() => connectivity.disconnect());

    test('FR-23 FR-27 each selected contact gets an SMS, kept as pending '
        'while it goes and then as sent', () async {
      local.recipients = const [_ali, _hina];
      sms.whileSending = (_) async => clock.advance(const Duration(seconds: 2));

      await orchestrator.emergencyStarted(incident);

      expect(push.attempts, isEmpty);
      expect(sms.sentTo, [_ali, _hina]);
      final sentAt = testTime.add(const Duration(seconds: 2));
      final secondAt = testTime.add(const Duration(seconds: 4));
      expect(local.saved, [
        pendingSms(_ali, 'alert-1'),
        EmergencyAlert(
          id: 'alert-1',
          incidentId: incident.id,
          trustedContactId: 'contact-1',
          channel: AlertChannel.sms,
          status: AlertStatus.successful,
          attemptCount: 1,
          createdAt: testTime,
          lastAttemptAt: sentAt,
        ),
        EmergencyAlert(
          id: 'alert-2',
          incidentId: incident.id,
          trustedContactId: 'contact-2',
          channel: AlertChannel.sms,
          status: AlertStatus.pending,
          attemptCount: 0,
          createdAt: sentAt,
        ),
        EmergencyAlert(
          id: 'alert-2',
          incidentId: incident.id,
          trustedContactId: 'contact-2',
          channel: AlertChannel.sms,
          status: AlertStatus.successful,
          attemptCount: 1,
          createdAt: sentAt,
          lastAttemptAt: secondAt,
        ),
      ]);
      expect(sync.queued, [local.saved[1], local.saved[3]]);
      expect(logger.entries, isEmpty);
    });

    test('BR-5 a connection the phone can\'t read counts as none, so the '
        'alerts go by SMS', () async {
      connectivity
        ..connect()
        ..failReads();

      await orchestrator.emergencyStarted(incident);

      expect(push.attempts, isEmpty);
      expect(sms.sentTo, [_ali, _hina, _sara]);
      expect(logsAt(LogLevel.error), hasLength(1));
    });

    test('FR-23 FR-25 FR-27 an SMS the phone could not send is kept as '
        'retrying, with why', () async {
      sms.outcomeOf['contact-1'] = SmsOutcome.failed;
      sms.outcomeOf['contact-2'] = SmsOutcome.cancelled;

      await orchestrator.emergencyStarted(incident);

      expect(local.kept.values, [
        smsAlert(
          _ali,
          'alert-1',
          status: AlertStatus.retrying,
          failureReason: SmsFailureReason.notSent,
        ),
        smsAlert(
          _hina,
          'alert-2',
          status: AlertStatus.retrying,
          failureReason: SmsFailureReason.cancelled,
        ),
        smsAlert(_sara, 'alert-3'),
      ]);
      expect(sync.queued, local.kept.values.toList());
      expect(logger.entries, [
        (LogLevel.warn, '2 of 3 emergency alert SMS were not sent'),
      ]);
    });

    test('API-19 BR-14 an SMS result that can\'t be queued for the backend '
        'is still kept, and the others go', () async {
      sync.fail = true;

      await orchestrator.emergencyStarted(incident);

      expect(sms.sentTo, [_ali, _hina, _sara]);
      expect(local.kept.values, [
        smsAlert(_ali, 'alert-1'),
        smsAlert(_hina, 'alert-2'),
        smsAlert(_sara, 'alert-3'),
      ]);
      expect(logger.entries, [
        for (var i = 0; i < 3; i++)
          (
            LogLevel.error,
            'An emergency alert SMS could not be queued for the backend',
          ),
      ]);
    });

    test('FR-26 an SMS that throws for one contact doesn\'t stop the '
        'others', () async {
      sms.failureOf['contact-1'] = Exception('SMS service gone.');

      await orchestrator.emergencyStarted(incident);

      expect(sms.sentTo, [_ali, _hina, _sara]);
      expect(local.kept.values, [
        smsAlert(
          _ali,
          'alert-1',
          status: AlertStatus.retrying,
          failureReason: SmsFailureReason.notSent,
        ),
        smsAlert(_hina, 'alert-2'),
        smsAlert(_sara, 'alert-3'),
      ]);
      expect(logsAt(LogLevel.error), hasLength(1));
      expect(logsAt(LogLevel.warn).single.$2, startsWith('1 of 3'));
    });

    test('FR-23 the SMS go one after another, as iOS shows one message at a '
        'time', () async {
      final firstAnswer = Completer<void>();
      sms.whileSending = (recipient) async {
        if (recipient == _ali) {
          await firstAnswer.future;
        }
      };

      final started = orchestrator.emergencyStarted(incident);
      await pumpEventQueue();
      expect(sms.sentTo, [_ali]);

      firstAnswer.complete();
      await started;
      expect(sms.sentTo, [_ali, _hina, _sara]);
    });

    test(
      'FR-23 when the phone can\'t tell if it can send SMS, it tries',
      () async {
        sms.availabilityFailure = Exception('No telephony state.');

        await orchestrator.emergencyStarted(incident);

        expect(sms.sentTo, [_ali, _hina, _sara]);
        expect(logsAt(LogLevel.error), hasLength(1));
      },
    );
  });

  group('With no channel, the alerts wait (BR-5, FR-25)', () {
    setUp(() => sms.available = false);

    test('BR-5 FR-23 without internet or SMS nothing is sent, and every alert '
        'waits as pending for a retry', () async {
      connectivity.disconnect();

      await orchestrator.emergencyStarted(incident);

      expect(push.attempts, isEmpty);
      expect(sms.sentTo, isEmpty);
      expect(local.saved, isEmpty);
      expect(logger.entries, [
        (
          LogLevel.warn,
          '3 of 3 emergency alerts wait for a retry: no channel is available',
        ),
      ]);
    });

    test('BR-5 FR-27 a contact the push failed for keeps the push, retrying, '
        'when no SMS can go', () async {
      push.results = [
        pushedTo('contact-1'),
        pushedTo('contact-2', status: AlertStatus.failed),
        pushedTo('contact-3'),
      ];

      await orchestrator.emergencyStarted(incident);

      expect(sms.sentTo, isEmpty);
      expect(
        local.kept['contact-2'],
        pushAlert(_hina, status: AlertStatus.retrying),
      );
      expect(logsAt(LogLevel.warn).single.$2, startsWith('1 of 3'));
    });

    test("FR-27 a push whose result the backend doesn't know yet stays "
        'pending', () async {
      push.results = [
        pushedTo('contact-1'),
        pushedTo('contact-2', status: AlertStatus.pending),
        pushedTo('contact-3'),
      ];

      await orchestrator.emergencyStarted(incident);

      expect(
        local.kept['contact-2'],
        pushAlert(_hina, status: AlertStatus.pending),
      );
    });
  });

  group('Who is alerted (FR-26, BR-6)', () {
    test('FR-22 FR-26 with no contact selected for SOS sharing, nothing is '
        'sent', () async {
      local.recipients = const [];

      await orchestrator.emergencyStarted(incident);

      expect(push.attempts, isEmpty);
      expect(sms.sentTo, isEmpty);
      expect(logsAt(LogLevel.warn), hasLength(1));
    });

    test('BR-14 an alert the phone can\'t keep is still sent', () async {
      connectivity.disconnect();
      local.failSaves = true;

      await orchestrator.emergencyStarted(incident);

      expect(sms.sentTo, [_ali, _hina, _sara]);
      expect(logsAt(LogLevel.error), hasLength(6));
    });

    test('SEC-8 the log never holds a contact\'s phone number', () async {
      push.failure = ApiUnreachable(Exception('No route to host.'));
      sms.outcomeOf['contact-1'] = SmsOutcome.failed;

      await orchestrator.emergencyStarted(incident);

      expect(logger.entries, isNotEmpty);
      for (final (_, message) in logger.entries) {
        expect(message, isNot(contains('+92')));
      }
    });
  });

  group('Retries (FR-25, BR-13)', () {
    /// What the phone kept for each contact before the retry.
    void keptBefore(List<EmergencyAlert> alerts) => local.saved.addAll(alerts);

    final tenSecondsLater = testTime.add(const Duration(seconds: 10));

    test('FR-25 BR-13 a retry alerts only the contacts not reached yet, and a '
        "push tried again counts the attempt on the backend's alert", () async {
      keptBefore([
        pushAlert(_ali),
        pushAlert(_hina, status: AlertStatus.retrying),
      ]);
      push.results = [
        pushedTo('contact-1'),
        pushedTo('contact-2'),
        pushedTo('contact-3'),
      ];
      clock.advance(const Duration(seconds: 10));

      expect(await orchestrator.retry(incident), isFalse);

      expect(local.saved.skip(2), [
        EmergencyAlert(
          id: 'server-contact-2',
          incidentId: incident.id,
          trustedContactId: 'contact-2',
          channel: AlertChannel.push,
          status: AlertStatus.successful,
          attemptCount: 2,
          createdAt: testTime,
          lastAttemptAt: tenSecondsLater,
        ),
        EmergencyAlert(
          id: 'server-contact-3',
          incidentId: incident.id,
          trustedContactId: 'contact-3',
          channel: AlertChannel.push,
          status: AlertStatus.successful,
          attemptCount: 1,
          createdAt: tenSecondsLater,
          lastAttemptAt: tenSecondsLater,
        ),
      ]);
      expect(sms.sentTo, isEmpty);
      expect(logger.entries, [
        (LogLevel.info, 'Retrying 2 emergency alerts'),
        (LogLevel.info, 'All 2 emergency alerts were pushed'),
      ]);
    });

    test('FR-25 the SMS alerts that reached their contacts go along with the '
        'push, so the backend pushes to none of them', () async {
      final sentToAli = smsAlert(_ali, 'sms-ali');
      keptBefore([
        sentToAli,
        smsAlert(_hina, 'sms-hina', status: AlertStatus.retrying),
      ]);
      push.results = [pushedTo('contact-2'), pushedTo('contact-3')];

      await orchestrator.retry(incident);

      expect(push.attempts.single.reachedBySms, [sentToAli]);
      expect(local.kept['contact-1'], sentToAli);
    });

    test('FR-25 BR-13 an SMS tried again keeps its ID, is pending while it '
        'goes, and counts the attempt', () async {
      connectivity.disconnect();
      local.recipients = const [_hina];
      final failedOnce = smsAlert(
        _hina,
        'sms-hina',
        status: AlertStatus.retrying,
        failureReason: SmsFailureReason.notSent,
      );
      keptBefore([failedOnce]);
      clock.advance(const Duration(seconds: 10));

      expect(await orchestrator.retry(incident), isFalse);

      final sent = EmergencyAlert(
        id: 'sms-hina',
        incidentId: incident.id,
        trustedContactId: 'contact-2',
        channel: AlertChannel.sms,
        status: AlertStatus.successful,
        attemptCount: 2,
        createdAt: testTime,
        lastAttemptAt: tenSecondsLater,
      );
      expect(local.saved.skip(1), [
        EmergencyAlert(
          id: 'sms-hina',
          incidentId: incident.id,
          trustedContactId: 'contact-2',
          channel: AlertChannel.sms,
          status: AlertStatus.pending,
          attemptCount: 1,
          createdAt: testTime,
          lastAttemptAt: testTime,
        ),
        sent,
      ]);
      expect(sync.queued, [sent]);
    });

    test('FR-25 BR-13 a push after an SMS that failed is a new alert, its '
        'attempts counted from one', () async {
      keptBefore([smsAlert(_hina, 'sms-hina', status: AlertStatus.retrying)]);
      local.recipients = const [_hina];
      push.results = [pushedTo('contact-2')];
      clock.advance(const Duration(seconds: 10));

      await orchestrator.retry(incident);

      expect(
        local.kept['contact-2'],
        EmergencyAlert(
          id: 'server-contact-2',
          incidentId: incident.id,
          trustedContactId: 'contact-2',
          channel: AlertChannel.push,
          status: AlertStatus.successful,
          attemptCount: 1,
          createdAt: tenSecondsLater,
          lastAttemptAt: tenSecondsLater,
        ),
      );
    });

    test('FR-25 an SMS after a push that failed is a new alert', () async {
      keptBefore([pushAlert(_hina, status: AlertStatus.retrying)]);
      local.recipients = const [_hina];
      push.failure = ApiUnreachable(Exception('No route to host.'));

      await orchestrator.retry(incident);

      expect(local.kept['contact-2'], smsAlert(_hina, 'alert-2'));
    });

    test('FR-25 FR-27 a retry that fails again leaves the contact retrying, '
        'and says a contact still waits', () async {
      connectivity.disconnect();
      local.recipients = const [_hina];
      keptBefore([smsAlert(_hina, 'sms-hina', status: AlertStatus.retrying)]);
      sms.outcomeOf['contact-2'] = SmsOutcome.failed;

      expect(await orchestrator.retry(incident), isTrue);

      expect(local.kept['contact-2']?.status, AlertStatus.retrying);
      expect(local.kept['contact-2']?.attemptCount, 2);
    });

    test('FR-25 BR-5 with no channel, a retry sends nothing and says the '
        'contacts still wait', () async {
      connectivity.disconnect();
      sms.available = false;

      expect(await orchestrator.retry(incident), isTrue);

      expect(sms.sentTo, isEmpty);
      expect(local.saved, isEmpty);
      expect(logsAt(LogLevel.warn).single.$2, startsWith('3 of 3'));
    });

    test(
      'FR-25 once every contact has been reached, a retry sends nothing',
      () async {
        keptBefore([
          pushAlert(_ali),
          smsAlert(_hina, 'sms-hina'),
          pushAlert(_sara),
        ]);

        expect(await orchestrator.retry(incident), isFalse);

        expect(push.attempts, isEmpty);
        expect(sms.sentTo, isEmpty);
        expect(logger.entries, isEmpty);
      },
    );

    test('FR-25 a retry while the first round goes waits for it, and alerts '
        'no contact twice', () async {
      connectivity.disconnect();
      final firstAnswer = Completer<void>();
      sms.whileSending = (recipient) async {
        if (recipient == _ali) {
          await firstAnswer.future;
        }
      };

      final started = orchestrator.emergencyStarted(incident);
      final retried = orchestrator.retry(incident);
      await pumpEventQueue();
      expect(sms.sentTo, [_ali]);

      firstAnswer.complete();
      await started;
      expect(await retried, isFalse);
      expect(sms.sentTo, [_ali, _hina, _sara]);
    });

    test('FR-25 a retry that fails is logged and says the contacts still '
        'wait, and the next round still runs', () async {
      local.failReads = true;
      expect(await orchestrator.retry(incident), isTrue);
      expect(logger.entries, [
        (LogLevel.error, 'The emergency alerts could not be retried'),
      ]);

      local.failReads = false;
      connectivity.disconnect();
      expect(await orchestrator.retry(incident), isFalse);
      expect(sms.sentTo, [_ali, _hina, _sara]);
    });

    test('FR-25 a first round that fails passes its error to M1, and the next '
        'round still runs', () async {
      local.failReads = true;
      await expectLater(
        orchestrator.emergencyStarted(incident),
        throwsException,
      );

      local.failReads = false;
      connectivity.disconnect();
      expect(await orchestrator.retry(incident), isFalse);
      expect(sms.sentTo, [_ali, _hina, _sara]);
    });
  });

  group('The end of the emergency (FR-25, FR-27)', () {
    test('FR-25 FR-27 the alerts still waiting for a retry are kept as '
        'failed, the SMS ones also for the backend, and one whose result '
        "isn't known stays pending", () async {
      final pendingForSara = pendingSms(_sara, 'sms-sara');
      local.saved.addAll([
        pushAlert(_ali, status: AlertStatus.retrying),
        smsAlert(
          _hina,
          'sms-hina',
          status: AlertStatus.retrying,
          failureReason: SmsFailureReason.notSent,
        ),
        pendingForSara,
      ]);

      await orchestrator.emergencyEnded(incident);

      final failedSms = smsAlert(
        _hina,
        'sms-hina',
        status: AlertStatus.failed,
        failureReason: SmsFailureReason.notSent,
      );
      expect(local.kept.values, [
        pushAlert(_ali, status: AlertStatus.failed),
        failedSms,
        pendingForSara,
      ]);
      expect(sync.queued, [failedSms]);
    });

    test('FR-25 no retry goes after the end', () async {
      await orchestrator.emergencyEnded(incident);

      expect(await orchestrator.retry(incident), isFalse);
      expect(push.attempts, isEmpty);
      expect(sms.sentTo, isEmpty);
    });

    test('FR-25 the end stops the SMS under way after the one being sent, '
        'and completes once that round has', () async {
      connectivity.disconnect();
      final firstAnswer = Completer<void>();
      sms.whileSending = (recipient) async {
        if (recipient == _ali) {
          await firstAnswer.future;
        }
      };
      final started = orchestrator.emergencyStarted(incident);
      await pumpEventQueue();

      var stopped = false;
      final ending = orchestrator
          .emergencyEnded(incident)
          .then((_) => stopped = true);
      await pumpEventQueue();
      expect(stopped, isFalse);

      firstAnswer.complete();
      await started;
      await ending;
      expect(sms.sentTo, [_ali]);
      expect(local.kept.keys, ['contact-1']);
      expect(logsAt(LogLevel.info), [
        (LogLevel.info, 'The emergency ended, so its alert SMS stopped'),
      ]);
    });

    test('FR-25 a retry under way at the end says no contact waits', () async {
      connectivity.disconnect();
      local.recipients = const [_ali];
      Future<void>? ending;
      sms.whileSending = (_) async {
        ending = orchestrator.emergencyEnded(incident);
      };
      sms.outcomeOf['contact-1'] = SmsOutcome.failed;

      expect(await orchestrator.retry(incident), isFalse);
      await ending;
      expect(local.kept['contact-1']?.status, AlertStatus.failed);
    });
  });
}
