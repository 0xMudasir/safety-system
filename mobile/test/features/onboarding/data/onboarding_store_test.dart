import 'package:drift/drift.dart' hide isNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:safetysystem/core/database/app_database.dart';
import 'package:safetysystem/core/domain/enums.dart';
import 'package:safetysystem/features/onboarding/data/onboarding_store.dart';

import '../../../support/database_rows.dart';

void main() {
  late AppDatabase database;
  late OnboardingStore store;

  setUp(() {
    database = AppDatabase(NativeDatabase.memory());
    store = OnboardingStore(database);
  });
  tearDown(() => database.close());

  group('OnboardingStore (FR-50, FR-55, SRS 4.4 Consent)', () {
    test('FR-50 onboarding is done once confirmed on this phone, for that '
        'user only', () async {
      expect(await store.isConfirmed(testUserId), isFalse);

      await store.confirm(testUserId, testTime);

      expect(await store.isConfirmed(testUserId), isTrue);
      expect(await store.isConfirmed('user-2'), isFalse);
      final row = await database.select(database.consents).getSingle();
      expect(row.onboardingConfirmedAt, testTime);
    });

    test(
      'FR-57 confirming keeps the backup choice, which is off until made',
      () async {
        expect(await store.profileBackupEnabled(testUserId), isFalse);
        await database
            .into(database.consents)
            .insert(
              ConsentsCompanion.insert(
                userId: testUserId,
                profileBackupEnabled: const Value(true),
              ),
            );

        await store.confirm(testUserId, testTime);

        expect(await store.profileBackupEnabled(testUserId), isTrue);
        expect(await store.isConfirmed(testUserId), isTrue);
      },
    );

    test('FR-55 an emergency not ended yet is going on', () async {
      await database.into(database.incidents).insert(anIncident());
      expect(await store.hasSafetyActivity(testUserId), isTrue);
      expect(await store.hasSafetyActivity('user-2'), isFalse);

      await database
          .update(database.incidents)
          .write(IncidentsCompanion(endedAt: Value(testTime)));
      expect(await store.hasSafetyActivity(testUserId), isFalse);
    });

    test('FR-55 an active journey is going on', () async {
      await database.into(database.journeys).insert(aJourney());
      expect(await store.hasSafetyActivity(testUserId), isTrue);

      await database
          .update(database.journeys)
          .write(
            JourneysCompanion(
              status: const Value(JourneyStatus.ended),
              endedAt: Value(testTime),
            ),
          );
      expect(await store.hasSafetyActivity(testUserId), isFalse);
    });

    test('FR-55 each write to the emergencies or journeys is reported, and '
        'no other', () async {
      var changes = 0;
      final subscription = store.safetyActivityChanges().listen(
        (_) => changes++,
      );
      addTearDown(subscription.cancel);

      await database.into(database.incidents).insert(anIncident());
      await database.into(database.journeys).insert(aJourney());
      await store.confirm(testUserId, testTime);
      await pumpEventQueue();

      expect(changes, 2);
    });
  });
}
