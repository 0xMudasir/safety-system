import 'package:drift/drift.dart' hide isNull;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:safetysystem/core/database/app_database.dart';
import 'package:safetysystem/core/platform/phone_access.dart';
import 'package:safetysystem/features/account/domain/auth_service.dart';
import 'package:safetysystem/features/account/presentation/account_controller.dart';
import 'package:safetysystem/features/onboarding/presentation/access_controller.dart';

import '../../../support/account_harness.dart';
import '../../../support/database_rows.dart';

void main() {
  late AccountHarness harness;
  late ProviderContainer container;
  late AuthUser user;

  setUp(() {
    harness = AccountHarness();
    container = ProviderContainer(overrides: harness.overrides)
      // As the router does, from the start.
      ..listen(accessProvider, (_, _) {});
    user = harness.auth.addAccount(email: testEmail, password: testPassword);
    harness.backend.addProfile(user);
  });
  tearDown(() async {
    container.dispose();
    await harness.close();
  });

  AccessController access() => container.read(accessProvider.notifier);
  AccountController account() => container.read(accountProvider.notifier);

  Future<void> signIn() async {
    await account().signIn(email: testEmail, password: testPassword);
    await pumpEventQueue();
  }

  group('AccessController (FR-50, FR-55, UC-14 E1)', () {
    test(
      'FR-55 the phone is checked when the user signs in, not before',
      () async {
        expect(container.read(accessProvider), isNull);
        await access().refresh();
        expect(container.read(accessProvider), isNull);

        await signIn();

        final check = container.read(accessProvider)!;
        expect(check.allDone, isTrue);
        expect(check.onboardingConfirmed, isFalse);
      },
    );

    test('UC-14 E1 the phone is checked again when the user comes back to '
        'the app', () async {
      await signIn();
      harness.phone.set(RequiredAccess.contacts, AccessStatus.denied);

      harness.foreground.resume();
      await pumpEventQueue();

      expect(container.read(accessProvider)!.missing, [
        RequiredAccess.contacts,
      ]);
    });

    test('FR-55 the phone is checked again when an emergency ends', () async {
      await harness.confirmOnboardingHere(user.id);
      await signIn();
      await harness.database
          .into(harness.database.incidents)
          .insert(anIncident().copyWith(userId: Value(user.id)));
      harness.phone.set(RequiredAccess.location, AccessStatus.denied);
      harness.foreground.resume();
      await pumpEventQueue();
      expect(container.read(accessProvider)!.isBlocked, isFalse);

      await harness.database
          .update(harness.database.incidents)
          .write(IncidentsCompanion(endedAt: Value(testTime)));
      await pumpEventQueue();

      expect(container.read(accessProvider)!.isBlocked, isTrue);
    });

    test(
      'FR-50 Allow returns whether the item is done, and checks again',
      () async {
        harness.phone
          ..set(RequiredAccess.sms, AccessStatus.denied)
          ..set(RequiredAccess.microphone, AccessStatus.denied)
          ..answers[RequiredAccess.microphone] = AccessStatus.denied;
        await signIn();

        expect(await access().allow(RequiredAccess.sms), isTrue);
        expect(await access().allow(RequiredAccess.microphone), isFalse);

        expect(container.read(accessProvider)!.missing, [
          RequiredAccess.microphone,
        ]);
      },
    );

    test('FR-50 Continue confirms onboarding and the app opens', () async {
      await signIn();

      await access().confirm();

      expect(container.read(accessProvider)!.onboardingConfirmed, isTrue);
      expect(harness.consent.sent, hasLength(1));
    });

    test('SEC-1 signing out forgets the check, and coming back does not check '
        'for no one', () async {
      await signIn();

      await account().signOut();
      harness.foreground.resume();
      await pumpEventQueue();

      expect(container.read(accessProvider), isNull);
    });

    test(
      'FR-55 a check that ends after the user signed out changes nothing',
      () async {
        await signIn();

        final checking = access().refresh();
        await account().signOut();
        await checking;

        expect(container.read(accessProvider), isNull);
      },
    );
  });
}
