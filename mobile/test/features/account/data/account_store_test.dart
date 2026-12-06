import 'package:drift/drift.dart' hide isNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:safetysystem/core/database/app_database.dart';
import 'package:safetysystem/core/domain/enums.dart';
import 'package:safetysystem/core/l10n/app_language.dart';
import 'package:safetysystem/features/account/data/account_store.dart';
import 'package:safetysystem/features/account/domain/account.dart';

import '../../../support/database_rows.dart';
import '../../../support/fake_account_backend.dart';
import '../../../support/fake_clock.dart';

final _profile = AccountProfile(
  id: 'uid-1',
  name: 'Ayesha Khan',
  email: 'ayesha.khan@example.com',
  phoneNumber: '+923001234567',
  language: AppLanguage.urdu,
  platform: DevicePlatform.android,
  appVersion: '0.1.0+1',
  registeredAt: DateTime.utc(2026, 12, 1),
);

void main() {
  late AppDatabase database;
  late FakeClock clock;
  late AccountStore store;

  setUp(() {
    database = AppDatabase(NativeDatabase.memory());
    clock = FakeClock(testTime);
    store = AccountStore(database: database, clock: clock);
  });
  tearDown(() => database.close());

  group('AccountStore (FR-53, SRS 4.4 User and Consent)', () {
    test('FR-53 keeps the account on the phone, active since the backend '
        'answered', () async {
      await store.save(
        _profile,
        AccountSnapshot(
          profile: _profile,
          preferences: testPreferences,
          consent: null,
        ),
      );

      final user = await database.select(database.users).getSingle();
      expect(user.id, 'uid-1');
      expect(user.name, 'Ayesha Khan');
      expect(user.email, 'ayesha.khan@example.com');
      expect(user.phoneNumber, '+923001234567');
      expect(user.accountStatus, AccountStatus.active);
      expect(user.language, AppLanguage.urdu);
      expect(user.safetyCheckTimeoutSeconds, 60);
      expect(user.routeDeviationMeters, 100);
      expect(user.delayThresholdMinutes, 10);
      expect(user.lowBatteryPercent, 15);
      expect(user.platform, DevicePlatform.android);
      expect(user.appVersion, '0.1.0+1');
      expect(user.registeredAt, DateTime.utc(2026, 12, 1));
      expect(user.lastActiveAt, testTime);
      expect(await database.select(database.consents).get(), isEmpty);
    });

    test(
      'FR-53 knows whether the signed-in user has a profile on the phone',
      () async {
        expect(await store.hasProfile('uid-1'), isFalse);

        await store.save(
          _profile,
          AccountSnapshot(
            profile: _profile,
            preferences: testPreferences,
            consent: null,
          ),
        );

        expect(await store.hasProfile('uid-1'), isTrue);
        expect(await store.hasProfile('uid-2'), isFalse);
      },
    );

    test(
      'API-02 a later answer replaces the account and keeps the backup choice',
      () async {
        await store.save(
          _profile,
          AccountSnapshot(
            profile: _profile,
            preferences: testPreferences,
            consent: null,
          ),
        );
        clock.advance(const Duration(days: 1));
        final renamed = AccountProfile(
          id: _profile.id,
          name: 'Ayesha K.',
          email: _profile.email,
          phoneNumber: _profile.phoneNumber,
          language: AppLanguage.english,
          platform: _profile.platform,
          appVersion: '0.2.0+2',
          registeredAt: _profile.registeredAt,
        );

        await store.save(
          renamed,
          AccountSnapshot(
            profile: renamed,
            preferences: testPreferences,
            consent: AccountConsent(
              onboardingConfirmedAt: testTime,
              profileBackupEnabled: true,
            ),
          ),
        );

        final user = await database.select(database.users).getSingle();
        expect(user.name, 'Ayesha K.');
        expect(user.language, AppLanguage.english);
        expect(user.appVersion, '0.2.0+2');
        expect(user.lastActiveAt, testTime.add(const Duration(days: 1)));
        final consent = await database.select(database.consents).getSingle();
        expect(consent.userId, 'uid-1');
        expect(consent.profileBackupEnabled, isTrue);
      },
    );

    test('FR-50 D-029 signing in on a new phone leaves onboarding to do there, '
        'and on this phone keeps it done', () async {
      final confirmedElsewhere = AccountSnapshot(
        profile: _profile,
        preferences: testPreferences,
        consent: AccountConsent(
          onboardingConfirmedAt: testTime,
          profileBackupEnabled: false,
        ),
      );

      await store.save(_profile, confirmedElsewhere);
      final onNewPhone = await database.select(database.consents).getSingle();
      expect(onNewPhone.onboardingConfirmedAt, isNull);

      final confirmedHere = testTime.add(const Duration(hours: 1));
      await database
          .update(database.consents)
          .write(
            ConsentsCompanion(onboardingConfirmedAt: Value(confirmedHere)),
          );
      await store.save(_profile, confirmedElsewhere);
      final signedInAgain = await database
          .select(database.consents)
          .getSingle();
      expect(signedInAgain.onboardingConfirmedAt, confirmedHere);
    });
  });
}
