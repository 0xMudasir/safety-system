import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:safetysystem/core/database/app_database.dart';
import 'package:safetysystem/core/domain/enums.dart';
import 'package:safetysystem/features/emergency/data/incident_store.dart';
import 'package:safetysystem/features/emergency/data/safety_check_store.dart';
import 'package:safetysystem/features/emergency/domain/incident.dart';
import 'package:safetysystem/features/emergency/domain/safety_check.dart';

import '../../../support/database_rows.dart';

SafetyCheck _check(
  String id, {
  DateTime? occurredAt,
  RiskEventReason reason = RiskEventReason.riskThreshold,
  String? journeyId,
}) => SafetyCheck(
  id: id,
  reason: reason,
  journeyId: journeyId,
  occurredAt: occurredAt ?? testTime,
);

void main() {
  late AppDatabase database;
  late SafetyCheckStore store;

  setUp(() {
    database = AppDatabase(NativeDatabase.memory());
    store = SafetyCheckStore(database);
  });
  tearDown(() => database.close());

  group('SafetyCheckStore (REL-2, SRS 4.4 RiskEvent)', () {
    test(
      'REL-2 a check waiting for an answer reads back the same, in UTC',
      () async {
        await database.into(database.journeys).insert(aJourney());
        final check = _check(
          'check-1',
          reason: RiskEventReason.routeDeviation,
          journeyId: 'journey-1',
        );

        await store.save(testUserId, check);

        expect(await store.pending(testUserId), check);
        final row = await database.select(database.riskEvents).getSingle();
        expect(row.userId, testUserId);
        expect(row.outcome, SafetyCheckOutcome.pending);
        expect(row.occurredAt.isUtc, isTrue);
      },
    );

    test('FR-5 FR-6 a closed check replaces the one waiting, and is no '
        'longer waiting', () async {
      await IncidentStore(database).save(
        testUserId,
        Incident(
          id: 'incident-1',
          trigger: IncidentTrigger.safetyCheck,
          startedAt: testTime,
        ),
      );
      final answeredAt = testTime.add(const Duration(seconds: 20));
      await store.save(testUserId, _check('check-1'));

      await store.save(
        testUserId,
        _check('check-1').closedAs(
          SafetyCheckOutcome.help,
          respondedAt: answeredAt,
          incidentId: 'incident-1',
        ),
      );

      expect(await store.pending(testUserId), isNull);
      final row = await database.select(database.riskEvents).getSingle();
      expect(row.outcome, SafetyCheckOutcome.help);
      expect(row.respondedAt, answeredAt);
      expect(row.incidentId, 'incident-1');
    });

    test('REL-2 the check waiting is the newest one', () async {
      await store.save(testUserId, _check('check-1'));
      final later = _check(
        'check-2',
        occurredAt: testTime.add(const Duration(minutes: 5)),
      );
      await store.save(testUserId, later);

      expect(await store.pending(testUserId), later);
    });

    test('SEC-1 another user has no check waiting here', () async {
      await store.save(testUserId, _check('check-1'));

      expect(await store.pending('user-2'), isNull);
    });

    test("BR-2 the response time is the user's own", () async {
      await database
          .into(database.users)
          .insert(aUser(safetyCheckTimeoutSeconds: 90));

      expect(await store.responseTime(testUserId), const Duration(seconds: 90));
    });

    test(
      'BR-2 without a profile on the phone there is no response time',
      () async {
        expect(await store.responseTime(testUserId), isNull);
      },
    );
  });
}
