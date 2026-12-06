import 'package:drift/drift.dart' hide isNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:safetysystem/core/database/app_database.dart';
import 'package:safetysystem/core/platform/phone_access.dart';
import 'package:safetysystem/core/sync/queued_operation_store.dart';
import 'package:safetysystem/features/onboarding/data/onboarding_store.dart';
import 'package:safetysystem/features/onboarding/domain/onboarding_service.dart';

import '../../../support/database_rows.dart';
import '../../../support/fake_auth_service.dart';
import '../../../support/fake_clock.dart';
import '../../../support/fake_phone_access.dart';
import '../../../support/recording_consent_backend.dart';

void main() {
  late AppDatabase database;
  late FakePhoneAccess phone;
  late FakeAuthService auth;
  late OnboardingStore store;
  late RecordingConsentBackend consent;
  late OnboardingService service;
  late String userId;

  OnboardingService serviceOver(FakePhoneAccess phone) => OnboardingService(
    phone: phone,
    auth: auth,
    local: store,
    consent: consent,
    clock: FakeClock(testTime),
  );

  setUp(() {
    database = AppDatabase(NativeDatabase.memory());
    phone = FakePhoneAccess(initially: AccessStatus.denied);
    auth = FakeAuthService();
    userId = auth
        .addAccount(email: 'ayesha@example.com', password: 'secret')
        .id;
    auth.restoreSignIn('ayesha@example.com');
    store = OnboardingStore(database);
    consent = RecordingConsentBackend();
    service = serviceOver(phone);
  });
  tearDown(() => database.close());

  group('OnboardingService (FR-50, FR-55, UC-14)', () {
    test('FR-50 the check lists every item this phone has', () async {
      final iPhone = FakePhoneAccess(
        notOnThisPhone: {
          RequiredAccess.sms,
          RequiredAccess.batteryOptimization,
          RequiredAccess.pauseAppActivity,
        },
      );

      final check = await serviceOver(iPhone).check();

      expect(check.items, [
        RequiredAccess.location,
        RequiredAccess.contacts,
        RequiredAccess.notifications,
        RequiredAccess.microphone,
      ]);
      expect(check.allDone, isTrue);
      expect(check.onboardingConfirmed, isFalse);
      expect(check.safetyActivityRunning, isFalse);
    });

    test('FR-55 the check reads the confirmation on this phone and whether '
        'an emergency is going on', () async {
      await store.confirm(userId, testTime);
      await database
          .into(database.incidents)
          .insert(anIncident().copyWith(userId: Value(userId)));

      final check = await service.check();

      expect(check.onboardingConfirmed, isTrue);
      expect(check.safetyActivityRunning, isTrue);
    });

    test('SEC-1 the check needs a signed-in user', () async {
      await auth.signOut();

      expect(service.check, throwsStateError);
    });

    test('FR-50 Allow asks the phone and returns its answer', () async {
      expect(
        await service.allow(RequiredAccess.contacts),
        AccessStatus.granted,
      );

      expect(phone.requested, [RequiredAccess.contacts]);
      expect(phone.settingsOpened, isEmpty);
    });

    test('UC-14 E2 after a refusal, Allow opens the phone settings instead of '
        'asking again', () async {
      phone.answers[RequiredAccess.sms] = AccessStatus.denied;

      expect(await service.allow(RequiredAccess.sms), AccessStatus.denied);
      expect(phone.settingsOpened, isEmpty);
      expect(await service.allow(RequiredAccess.sms), AccessStatus.denied);

      expect(phone.requested, [RequiredAccess.sms]);
      expect(phone.settingsOpened, [RequiredAccess.sms]);
    });

    test('UC-14 E2 where the phone no longer asks, its settings open at '
        'once', () async {
      phone.answers[RequiredAccess.microphone] = AccessStatus.permanentlyDenied;

      expect(
        await service.allow(RequiredAccess.microphone),
        AccessStatus.permanentlyDenied,
      );

      expect(phone.settingsOpened, [RequiredAccess.microphone]);
    });

    test(
      'FR-55 Open phone settings on SCR-08 opens them for the item',
      () async {
        await service.openSettings(RequiredAccess.location);

        expect(phone.settingsOpened, [RequiredAccess.location]);
        expect(phone.requested, isEmpty);
      },
    );

    test('FR-50 API-05 Continue records the confirmation on this phone and '
        'sends it with the backup choice', () async {
      for (final access in RequiredAccess.values) {
        phone.set(access, AccessStatus.granted);
      }
      await database
          .into(database.consents)
          .insert(
            ConsentsCompanion.insert(
              userId: userId,
              profileBackupEnabled: const Value(true),
            ),
          );

      expect(await service.confirm(), isTrue);

      final (sentFor, sent) = consent.sent.single;
      expect(sentFor, userId);
      expect(sent.onboardingConfirmedAt, testTime);
      expect(sent.profileBackupEnabled, isTrue);
      expect(await store.isConfirmed(userId), isTrue);
    });

    test('FR-50 Continue records nothing while an item is not done', () async {
      for (final access in RequiredAccess.values) {
        phone.set(access, AccessStatus.granted);
      }
      phone.set(RequiredAccess.notifications, AccessStatus.denied);

      expect(await service.confirm(), isFalse);

      expect(consent.sent, isEmpty);
      expect(await store.isConfirmed(userId), isFalse);
    });

    test('FR-44 when the confirmation can\'t be queued, it is not recorded '
        'on the phone either, so the user can try again', () async {
      for (final access in RequiredAccess.values) {
        phone.set(access, AccessStatus.granted);
      }
      consent.failNextSend = const QueueSaveFailure('disk full');

      await expectLater(service.confirm(), throwsA(isA<QueueSaveFailure>()));

      expect(await store.isConfirmed(userId), isFalse);
    });

    test('FR-55 a change to the emergencies or journeys is reported', () async {
      final changes = <void>[];
      final subscription = service.safetyActivityChanges().listen(changes.add);
      addTearDown(subscription.cancel);

      await database
          .into(database.journeys)
          .insert(aJourney().copyWith(userId: Value(userId)));
      await pumpEventQueue();

      expect(changes, hasLength(1));
    });
  });
}
