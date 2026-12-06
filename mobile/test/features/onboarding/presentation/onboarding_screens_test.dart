import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:safetysystem/core/database/app_database.dart';
import 'package:safetysystem/core/domain/enums.dart';
import 'package:safetysystem/core/platform/phone_access.dart';
import 'package:safetysystem/core/sync/queued_operation_store.dart';
import 'package:safetysystem/core/widgets/app_button.dart';
import 'package:safetysystem/core/widgets/inline_error.dart';
import 'package:safetysystem/core/widgets/status_mark.dart';
import 'package:safetysystem/features/home/presentation/home_screen.dart';
import 'package:safetysystem/features/onboarding/presentation/access_row.dart';
import 'package:safetysystem/features/onboarding/presentation/app_blocked_screen.dart';
import 'package:safetysystem/features/onboarding/presentation/before_you_start_screen.dart';

import '../../../support/account_app.dart';
import '../../../support/account_harness.dart';
import '../../../support/database_rows.dart';
import '../../../support/fake_phone_access.dart';

/// Not on an iPhone (CLAUDE.md §7).
const _androidOnly = {
  RequiredAccess.sms,
  RequiredAccess.batteryOptimization,
  RequiredAccess.pauseAppActivity,
};

/// A user who signed in on this phone before, with the app started again:
/// SCR-07 until [onboarded], then the app.
Future<AccountApp> _start(
  WidgetTester tester,
  AccountHarness harness, {
  bool onboarded = false,
}) async {
  final user = harness.auth.addAccount(
    email: testEmail,
    password: testPassword,
  );
  harness.backend.addProfile(user);
  if (onboarded) {
    await harness.confirmOnboardingHere(user.id);
  }
  await harness.service.signIn(email: testEmail, password: testPassword);
  final app = AccountApp(tester, harness);
  await app.start();
  await app.restore();
  return app;
}

Finder _rowOf(String title) => find.widgetWithText(AccessRow, title);

bool _isDone(String title) => find
    .descendant(of: _rowOf(title), matching: find.byType(StatusMark))
    .evaluate()
    .isNotEmpty;

VoidCallback? _continueOf(WidgetTester tester, AccountApp app) => tester
    .widget<AppButton>(find.widgetWithText(AppButton, app.l10n.continueLabel))
    .onPressed;

void main() {
  late AccountHarness harness;

  tearDown(() => harness.close());

  group('SCR-07 Before you start (FR-50, BR-16, UC-01 5a)', () {
    testWidgets('FR-50 lists the seven items, each with why the app needs it, '
        'and Continue waits for all of them', (tester) async {
      harness = AccountHarness(
        phone: FakePhoneAccess(initially: AccessStatus.denied),
      );
      final app = await _start(tester, harness);
      final l10n = app.l10n;

      expect(find.byType(BeforeYouStartScreen), findsOneWidget);
      expect(find.byType(AccessRow), findsNWidgets(7));
      for (final (title, purpose) in [
        (l10n.accessLocation, l10n.accessLocationPurpose),
        (l10n.accessContacts, l10n.accessContactsPurpose),
        (l10n.accessSms, l10n.accessSmsPurpose),
        (l10n.accessNotifications, l10n.accessNotificationsPurpose),
        (l10n.accessMicrophone, l10n.accessMicrophonePurpose),
        (l10n.accessBatteryOptimization, l10n.accessBatteryOptimizationPurpose),
        (l10n.accessPauseAppActivity, l10n.accessPauseAppActivityPurpose),
      ]) {
        expect(
          find.descendant(of: _rowOf(title), matching: find.text(purpose)),
          findsOneWidget,
          reason: title,
        );
      }
      expect(
        find.widgetWithText(AppButton, l10n.allowAccess),
        findsNWidgets(5),
      );
      expect(
        find.widgetWithText(AppButton, l10n.turnOffSetting),
        findsNWidgets(2),
      );
      expect(find.text(l10n.onboardingProgress(0, 7)), findsOneWidget);
      expect(_continueOf(tester, app), isNull);
    });

    testWidgets('FR-50 an iPhone lists only the four items it has', (
      tester,
    ) async {
      harness = AccountHarness(
        phone: FakePhoneAccess(
          initially: AccessStatus.denied,
          notOnThisPhone: _androidOnly,
        ),
      );
      final app = await _start(tester, harness);

      expect(find.byType(AccessRow), findsNWidgets(4));
      expect(find.text(app.l10n.accessSms), findsNothing);
      expect(find.text(app.l10n.onboardingProgress(0, 4)), findsOneWidget);
    });

    testWidgets('FR-50 Android 10 has no "Pause app activity if unused"', (
      tester,
    ) async {
      harness = AccountHarness(
        phone: FakePhoneAccess(
          initially: AccessStatus.denied,
          notOnThisPhone: {RequiredAccess.pauseAppActivity},
        ),
      );
      final app = await _start(tester, harness);

      expect(find.byType(AccessRow), findsNWidgets(6));
      expect(find.text(app.l10n.accessPauseAppActivity), findsNothing);
    });

    testWidgets('FR-50 Allow asks the phone, and the item shows as done', (
      tester,
    ) async {
      harness = AccountHarness(
        phone: FakePhoneAccess(initially: AccessStatus.denied),
      );
      final app = await _start(tester, harness);
      final l10n = app.l10n;

      await app.tapAccessButton(l10n.accessLocation);

      expect(harness.phone.requested, [RequiredAccess.location]);
      expect(_isDone(l10n.accessLocation), isTrue);
      expect(_isDone(l10n.accessContacts), isFalse);
      expect(find.text(l10n.onboardingProgress(1, 7)), findsOneWidget);
    });

    testWidgets('FR-55 USE-6 a refused item says what stops working and what '
        'to do, and Continue stays off', (tester) async {
      harness = AccountHarness()
        ..phone.set(RequiredAccess.contacts, AccessStatus.denied)
        ..phone.answers[RequiredAccess.contacts] = AccessStatus.denied;
      final app = await _start(tester, harness);
      final l10n = app.l10n;

      await app.tapAccessButton(l10n.accessContacts);

      expect(
        find.widgetWithText(
          InlineError,
          l10n.twoSentences(
            l10n.accessContactsNeeded,
            l10n.accessRetry(l10n.allowAccess),
          ),
        ),
        findsOneWidget,
      );
      expect(_continueOf(tester, app), isNull);
    });

    testWidgets('UC-14 E2 tapping again opens the phone settings, and once '
        'allowed there the item is done on return', (tester) async {
      harness = AccountHarness()
        ..phone.set(RequiredAccess.batteryOptimization, AccessStatus.denied)
        ..phone.answers[RequiredAccess.batteryOptimization] =
            AccessStatus.denied;
      final app = await _start(tester, harness);
      final l10n = app.l10n;
      await app.tapAccessButton(l10n.accessBatteryOptimization);

      await app.tapAccessButton(l10n.accessBatteryOptimization);
      expect(harness.phone.settingsOpened, [
        RequiredAccess.batteryOptimization,
      ]);
      expect(find.byType(InlineError), findsOneWidget);

      harness.phone.set(
        RequiredAccess.batteryOptimization,
        AccessStatus.granted,
      );
      await app.resume();

      expect(_isDone(l10n.accessBatteryOptimization), isTrue);
      expect(find.byType(InlineError), findsNothing);
      expect(_continueOf(tester, app), isNotNull);
    });

    testWidgets('FR-50 API-05 with everything done, Continue sends the '
        'confirmation and opens the app', (tester) async {
      harness = AccountHarness();
      final app = await _start(tester, harness);
      final l10n = app.l10n;
      expect(find.text(l10n.onboardingProgress(7, 7)), findsOneWidget);

      await app.tapButton(l10n.continueLabel);

      expect(find.byType(HomeScreen), findsOneWidget);
      final (userId, consent) = harness.consent.sent.single;
      expect(consent.onboardingConfirmedAt, testTime);
      expect(await harness.onboardingStore.isConfirmed(userId), isTrue);
    });

    testWidgets('FR-44 when the phone has no room for the confirmation, the '
        'user is told and stays on SCR-07', (tester) async {
      harness = AccountHarness();
      harness.consent.failNextSend = const QueueSaveFailure('disk full');
      final app = await _start(tester, harness);

      await app.tapButton(app.l10n.continueLabel);

      expect(find.byType(BeforeYouStartScreen), findsOneWidget);
      expect(find.text(app.l10n.errorStorageFull), findsOneWidget);
    });

    testWidgets('D-029 a returning user signing in on a new phone goes '
        'through SCR-07 there', (tester) async {
      harness = AccountHarness();
      final user = harness.auth.addAccount(
        email: testEmail,
        password: testPassword,
      );
      harness.backend.addProfile(user);
      final app = AccountApp(tester, harness);
      final l10n = app.l10n;
      await app.start();

      await app.tapButton(l10n.signIn);
      await app.enter(l10n.emailLabel, testEmail);
      await app.enter(l10n.passwordLabel, testPassword);
      await app.tapButton(l10n.signIn);

      expect(find.byType(BeforeYouStartScreen), findsOneWidget);
    });
  });

  group('SCR-08 App blocked (FR-55, UC-14 E1)', () {
    testWidgets('FR-55 UC-14 E1 turning an item off in phone settings blocks '
        'the app on return, and restoring it unblocks the app', (tester) async {
      harness = AccountHarness();
      final app = await _start(tester, harness, onboarded: true);
      final l10n = app.l10n;
      expect(find.byType(HomeScreen), findsOneWidget);

      harness.phone.set(RequiredAccess.location, AccessStatus.denied);
      await app.resume();

      expect(find.byType(AppBlockedScreen), findsOneWidget);
      expect(find.text(l10n.accessLocationOff), findsOneWidget);
      expect(find.text(l10n.appBlockedPermissionIntro), findsOneWidget);
      expect(find.text(l10n.accessLocation), findsOneWidget);
      expect(find.text(l10n.appBlockedPermissionDetail), findsOneWidget);

      await app.tapButton(l10n.openPhoneSettings);
      expect(harness.phone.settingsOpened, [RequiredAccess.location]);

      harness.phone.set(RequiredAccess.location, AccessStatus.granted);
      await app.resume();
      expect(find.byType(HomeScreen), findsOneWidget);
    });

    testWidgets('FR-55 the app is blocked at start-up when an item is off', (
      tester,
    ) async {
      harness = AccountHarness()
        ..phone.set(RequiredAccess.notifications, AccessStatus.denied);

      final app = await _start(tester, harness, onboarded: true);

      expect(find.byType(AppBlockedScreen), findsOneWidget);
      expect(find.text(app.l10n.accessNotificationsOff), findsOneWidget);
    });

    testWidgets('FR-55 a setting turned back on is shown as on', (
      tester,
    ) async {
      harness = AccountHarness()
        ..phone.set(RequiredAccess.batteryOptimization, AccessStatus.denied);

      final app = await _start(tester, harness, onboarded: true);
      final l10n = app.l10n;

      expect(find.text(l10n.accessBatteryOptimizationOn), findsOneWidget);
      expect(find.text(l10n.appBlockedSettingIntro), findsOneWidget);
      expect(find.text(l10n.appBlockedSettingDetail), findsOneWidget);
    });

    testWidgets('FR-55 the first missing item is shown, then the next', (
      tester,
    ) async {
      harness = AccountHarness()
        ..phone.set(RequiredAccess.location, AccessStatus.denied)
        ..phone.set(RequiredAccess.microphone, AccessStatus.denied);
      final app = await _start(tester, harness, onboarded: true);
      final l10n = app.l10n;
      expect(find.text(l10n.accessLocationOff), findsOneWidget);

      harness.phone.set(RequiredAccess.location, AccessStatus.granted);
      await app.resume();

      expect(find.text(l10n.accessMicrophoneOff), findsOneWidget);
    });

    testWidgets('FR-55 an item turned off during an emergency does not end it, '
        'and the block comes once it ends', (tester) async {
      harness = AccountHarness();
      final app = await _start(tester, harness, onboarded: true);
      final database = harness.database;
      await database
          .into(database.incidents)
          .insert(
            anIncident().copyWith(userId: Value(harness.auth.currentUser!.id)),
          );

      harness.phone.set(RequiredAccess.microphone, AccessStatus.denied);
      await app.resume();
      expect(find.byType(HomeScreen), findsOneWidget);

      await database
          .update(database.incidents)
          .write(IncidentsCompanion(endedAt: Value(testTime)));
      await tester.pumpAndSettle();

      expect(find.byType(AppBlockedScreen), findsOneWidget);
    });

    testWidgets('FR-55 an item turned off during a journey does not end it, '
        'and the block comes once it ends', (tester) async {
      harness = AccountHarness();
      final app = await _start(tester, harness, onboarded: true);
      final database = harness.database;
      await database
          .into(database.journeys)
          .insert(
            aJourney().copyWith(userId: Value(harness.auth.currentUser!.id)),
          );

      harness.phone.set(RequiredAccess.location, AccessStatus.denied);
      await app.resume();
      expect(find.byType(HomeScreen), findsOneWidget);

      await database
          .update(database.journeys)
          .write(
            JourneysCompanion(
              status: const Value(JourneyStatus.ended),
              endedAt: Value(testTime),
            ),
          );
      await tester.pumpAndSettle();

      expect(find.byType(AppBlockedScreen), findsOneWidget);
    });
  });
}
