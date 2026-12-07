import 'package:drift/native.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:safetysystem/core/database/app_database.dart';
import 'package:safetysystem/core/domain/enums.dart';
import 'package:safetysystem/core/l10n/app_language.dart';
import 'package:safetysystem/core/l10n/generated/app_localizations.dart';
import 'package:safetysystem/core/platform/local_notifications.dart';
import 'package:safetysystem/features/emergency/data/safety_check_store.dart';
import 'package:safetysystem/features/emergency/domain/emergency_state.dart';
import 'package:safetysystem/features/emergency/domain/safety_check.dart';
import 'package:safetysystem/features/emergency/domain/safety_check_service.dart';
import 'package:safetysystem/features/emergency/domain/safety_check_sources.dart';
import 'package:safetysystem/features/emergency/presentation/safety_check_notification.dart';

import '../../../support/account_harness.dart';
import '../../../support/counting_ids.dart';
import '../../../support/database_rows.dart';
import '../../../support/recording_incident_sync.dart';
import '../../../support/recording_logger.dart';

/// SQLite's answer when storage is full (SQLITE_FULL).
final _diskFull = SqliteException(
  extendedResultCode: 13,
  message: 'database or disk is full',
);

/// A phone whose storage is full: nothing can be saved or read (FR-37).
final class _FullStorage implements LocalSafetyChecks {
  @override
  Future<void> save(String userId, SafetyCheck check) async => throw _diskFull;

  @override
  Future<SafetyCheck?> pending(String userId) async => throw _diskFull;

  @override
  Future<Duration?> responseTime(String userId) async => throw _diskFull;
}

/// The plugin's answer when the phone refuses a notification.
final _refused = PlatformException(code: 'notifications_refused');

/// Notifications the phone refuses to show or take away.
final class _BrokenNotice implements SafetyCheckNotice {
  @override
  Future<void> show(SafetyCheckPending pending) async => throw _refused;

  @override
  Future<void> clear(SafetyCheck check) async => throw _refused;
}

/// Notes, for each check queued, how many incidents were queued before it.
final class _OrderedSync implements SafetyCheckSync {
  _OrderedSync(this._incidents);

  final RecordingIncidentSync _incidents;
  final incidentsBefore = <(SafetyCheckOutcome, int)>[];

  @override
  Future<void> putRiskEvent(SafetyCheck check) async =>
      incidentsBefore.add((check.outcome, _incidents.incidents.length));
}

void main() {
  late AccountHarness harness;
  late SafetyCheckService service;
  late String userId;

  setUp(() {
    harness = AccountHarness();
    harness.auth.addAccount(email: testEmail, password: testPassword);
    harness.auth.restoreSignIn(testEmail);
    service = harness.safetyChecks;
    userId = harness.auth.currentUser!.id;
  });
  tearDown(() => harness.close());

  SafetyCheckService serviceWith({
    LocalSafetyChecks? local,
    SafetyCheckSync? sync,
    SafetyCheckNotice? notice,
  }) => SafetyCheckService(
    auth: harness.auth,
    local: local ?? SafetyCheckStore(harness.database),
    sync: sync ?? harness.safetyCheckSync,
    notice:
        notice ??
        SafetyCheckNotification(
          harness.notifications,
          lookupAppLocalizations(AppLanguage.english.locale),
        ),
    emergencies: harness.emergency,
    ids: CountingIds('check'),
    clock: harness.clock,
    logger: harness.logger,
  );

  Future<void> keepProfile({int responseSeconds = 60}) => harness.database
      .into(harness.database.users)
      .insert(aUser(id: userId, safetyCheckTimeoutSeconds: responseSeconds));

  Future<RiskEventRow> savedCheck() =>
      harness.database.select(harness.database.riskEvents).getSingle();

  List<String> errors() => [
    for (final (level, message) in harness.logger.entries)
      if (level == LogLevel.error) message,
  ];

  group('Starting (FR-4, FR-5, FR-19, BR-2)', () {
    test("FR-5 BR-2 a check waits for the user's answer for their own "
        'response time', () async {
      await keepProfile(responseSeconds: 90);

      final pending = await service.start(RiskEventReason.riskThreshold);

      final check = SafetyCheck(
        id: 'check-1',
        reason: RiskEventReason.riskThreshold,
        occurredAt: testTime,
      );
      expect(
        pending,
        SafetyCheckPending(
          check: check,
          deadline: testTime.add(const Duration(seconds: 90)),
        ),
      );
      expect(harness.safetyCheckSync.riskEvents, [check]);
      expect((await savedCheck()).outcome, SafetyCheckOutcome.pending);
    });

    test('FR-5 the check is shown as a notification too', () async {
      await keepProfile();

      await service.start(RiskEventReason.routeDeviation);

      final notification = harness.notifications.shown.single;
      expect(notification.id, notificationIdFor('check-1'));
      expect(notification.channel, NotificationChannel.safetyChecks);
      expect(notification.title, 'Are you safe?');
      expect(
        notification.body,
        "You've left your planned route. Open PINGO to answer, or help is "
        'sent automatically.',
      );
    });

    test('FR-19 a check for a journey anomaly names its journey', () async {
      await harness.database.into(harness.database.journeys).insert(aJourney());

      final pending = await service.start(
        RiskEventReason.journeyDelay,
        journeyId: 'journey-1',
      );

      expect(pending.check.journeyId, 'journey-1');
      expect((await savedCheck()).journeyId, 'journey-1');
    });

    test('BR-2 without a profile on the phone, the check gives the default '
        '60 seconds, and a warning is logged', () async {
      final pending = await service.start(RiskEventReason.riskThreshold);

      expect(pending.deadline, testTime.add(const Duration(seconds: 60)));
      expect(
        harness.logger.entries,
        contains((LogLevel.warn, 'No safety check response time on the phone')),
      );
    });

    test("BR-14 when the response time can't be read, the check still runs "
        'with the default, and the error is logged', () async {
      final pending = await serviceWith(local: _FullStorage())
          .start(RiskEventReason.riskThreshold);

      expect(pending.deadline, testTime.add(const Duration(seconds: 60)));
      expect(
        errors(),
        contains('The safety check response time could not be read'),
      );
    });

    test('SEC-1 no check runs while no one is signed in', () async {
      await harness.auth.signOut();

      await expectLater(
        service.start(RiskEventReason.riskThreshold),
        throwsStateError,
      );
      await expectLater(service.current(), throwsStateError);
    });
  });

  group('Waiting (FR-6, REL-2)', () {
    test(
      'REL-2 the check waiting is read again, with the same deadline',
      () async {
        await keepProfile();
        final started = await service.start(RiskEventReason.riskThreshold);
        harness.clock.advance(const Duration(seconds: 30));

        expect(await service.current(), started);
      },
    );

    test('REL-2 with no check waiting, there is none to read', () async {
      expect(await service.current(), isNull);

      final started = await service.start(RiskEventReason.riskThreshold);
      await service.confirmSafe(started.check);

      expect(await service.current(), isNull);
    });

    test('FR-6 the time left counts down to zero, never below', () async {
      await keepProfile();
      final pending = await service.start(RiskEventReason.riskThreshold);

      expect(service.timeLeft(pending), const Duration(seconds: 60));
      harness.clock.advance(const Duration(seconds: 20));
      expect(service.timeLeft(pending), const Duration(seconds: 40));
      harness.clock.advance(const Duration(minutes: 5));
      expect(service.timeLeft(pending), Duration.zero);
    });
  });

  group('Answering (FR-5, FR-6, PER-4, CLAUDE.md §4.5)', () {
    test("FR-5 \"I'm safe\" records the answer and its time, takes the "
        'notification away and starts no emergency', () async {
      final pending = await service.start(RiskEventReason.riskThreshold);
      harness.clock.advance(const Duration(seconds: 15));
      final answeredAt = harness.clock.now();

      await service.confirmSafe(pending.check);

      final closed = pending.check.closedAs(
        SafetyCheckOutcome.safe,
        respondedAt: answeredAt,
      );
      expect(harness.safetyCheckSync.riskEvents.last, closed);
      final saved = await savedCheck();
      expect(saved.outcome, SafetyCheckOutcome.safe);
      expect(saved.respondedAt, answeredAt);
      expect(harness.notifications.cancelled, [notificationIdFor('check-1')]);
      expect(harness.incidentSync.incidents, isEmpty);
      expect(
        harness.logger.entries,
        contains((LogLevel.info, 'Safety check answered: safe')),
      );
    });

    test('FR-5 "I need help" starts the emergency and links the check to it, '
        'with the answer time', () async {
      final pending = await service.start(RiskEventReason.riskThreshold);
      harness.clock.advance(const Duration(seconds: 15));
      final answeredAt = harness.clock.now();

      final active = await service.requestHelp(pending.check);

      expect(active.incident.trigger, IncidentTrigger.safetyCheck);
      expect(harness.incidentSync.incidents.single, active.incident);
      expect(
        harness.safetyCheckSync.riskEvents.last,
        pending.check.closedAs(
          SafetyCheckOutcome.help,
          respondedAt: answeredAt,
          incidentId: active.incident.id,
        ),
      );
      expect((await savedCheck()).incidentId, active.incident.id);
      expect(harness.notifications.cancelled, [notificationIdFor('check-1')]);
    });

    test('FR-6 with no answer in time, the emergency starts and the check is '
        'closed with no answer time', () async {
      final pending = await service.start(RiskEventReason.riskThreshold);
      harness.clock.advance(const Duration(seconds: 60));

      final active = await service.expire(pending.check);

      expect(active.incident.trigger, IncidentTrigger.safetyCheck);
      expect(
        harness.safetyCheckSync.riskEvents.last,
        pending.check.closedAs(
          SafetyCheckOutcome.noResponse,
          incidentId: active.incident.id,
        ),
      );
      expect(
        harness.logger.entries,
        contains((LogLevel.info, 'Safety check escalated: noResponse')),
      );
    });

    test('PER-4 CLAUDE.md §4.5 the emergency is queued before the check that '
        'led to it', () async {
      final ordered = _OrderedSync(harness.incidentSync);
      final checks = serviceWith(sync: ordered);
      final pending = await checks.start(RiskEventReason.riskThreshold);

      await checks.expire(pending.check);

      expect(ordered.incidentsBefore, [
        (SafetyCheckOutcome.pending, 0),
        (SafetyCheckOutcome.noResponse, 1),
      ]);
    });
  });

  group('Failures (BR-14, FR-37)', () {
    test("FR-37 BR-14 a check that can't be saved still runs: it is queued "
        'and shown, and the failure is logged', () async {
      final checks = serviceWith(local: _FullStorage());

      final pending = await checks.start(RiskEventReason.riskThreshold);

      expect(harness.safetyCheckSync.riskEvents, [pending.check]);
      expect(harness.notifications.shown, hasLength(1));
      expect(errors(), contains('A safety check could not be saved'));
    });

    test("BR-14 a check that can't be queued is still kept and shown, and the "
        'failure is logged', () async {
      harness.safetyCheckSync.failing = true;

      await service.start(RiskEventReason.riskThreshold);

      expect(await service.current(), isNotNull);
      expect(harness.notifications.shown, hasLength(1));
      expect(
        errors(),
        contains('A safety check could not be queued for the backend'),
      );
    });

    test("BR-14 a notification that can't be shown or taken away doesn't "
        'stop the check', () async {
      final checks = serviceWith(notice: _BrokenNotice());

      final pending = await checks.start(RiskEventReason.riskThreshold);
      await checks.confirmSafe(pending.check);

      expect((await savedCheck()).outcome, SafetyCheckOutcome.safe);
      expect(errors(), [
        'A safety check could not be shown as a notification',
        'The notification of a safety check could not be taken away',
      ]);
    });
  });
}
