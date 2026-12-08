import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:safetysystem/core/database/app_database.dart';
import 'package:safetysystem/core/di/core_providers.dart';
import 'package:safetysystem/core/domain/enums.dart';
import 'package:safetysystem/core/l10n/app_language.dart';
import 'package:safetysystem/core/l10n/generated/app_localizations.dart';
import 'package:safetysystem/core/l10n/language_controller.dart';
import 'package:safetysystem/core/platform/phone_access.dart';
import 'package:safetysystem/core/platform/power_button.dart';
import 'package:safetysystem/features/account/domain/account_stage.dart';
import 'package:safetysystem/features/account/presentation/account_controller.dart';
import 'package:safetysystem/features/emergency/domain/emergency_state.dart';
import 'package:safetysystem/features/emergency/presentation/emergency_controller.dart';
import 'package:safetysystem/features/emergency/presentation/power_button_notice.dart';
import 'package:safetysystem/features/emergency/presentation/power_button_sos_controller.dart';
import 'package:safetysystem/features/onboarding/domain/access_check.dart';

import '../../../support/account_harness.dart';
import '../../../support/account_stage.dart';
import '../../../support/database_rows.dart';
import '../../../support/fake_power_button.dart';
import '../../../support/fake_timers.dart';
import '../../../support/recording_logger.dart';

/// Three presses within 3 seconds (A5.9), from [start] on.
List<Duration> _pattern([int start = 60000]) => [
  for (final offset in [0, 400, 800]) Duration(milliseconds: start + offset),
];

final _english = powerButtonNoticeOf(
  lookupAppLocalizations(AppLanguage.english.locale),
);

void main() {
  late AccountHarness harness;
  late FakePowerButton button;
  late RecordingLogger logger;

  setUp(() async {
    harness = AccountHarness();
    button = harness.powerButton;
    logger = RecordingLogger();
    harness.auth.addAccount(email: testEmail, password: testPassword);
    harness.auth.restoreSignIn(testEmail);
    await harness.database
        .into(harness.database.users)
        .insert(aUser(id: harness.auth.currentUser!.id));
  });
  tearDown(() => harness.close());

  /// The app's container, signed in on a checked phone ([access], every item
  /// allowed by default), with the power-button controller running.
  ProviderContainer startApp({AccessCheck? access}) {
    final container = ProviderContainer(
      overrides: [
        ...harness.overrides,
        appLoggerProvider.overrideWithValue(logger),
        accountAt(AccountStage.signedIn),
        accessAt(access ?? accessCheck()),
        languageProvider.overrideWith(_English.new),
        timerStarterProvider.overrideWithValue(FakeTimers().start),
      ],
    )..listen(powerButtonSosProvider, (_, _) {});
    addTearDown(container.dispose);
    return container;
  }

  /// [startApp] with power-button SOS already on and running.
  Future<ProviderContainer> startWithItOn({AccessCheck? access}) async {
    button.on = true;
    final container = startApp(access: access);
    await container.read(powerButtonSosProvider.notifier).start();
    return container;
  }

  Future<void> press(List<Duration> presses) async {
    presses.forEach(button.press);
    await pumpEventQueue();
  }

  Future<List<IncidentRow>> incidents() =>
      harness.database.select(harness.database.incidents).get();

  group('Start-up (FR-2, D-037)', () {
    test('FR-2 it is off until the user turns it on, and then no press is '
        'heard', () async {
      final container = startApp();

      await container.read(powerButtonSosProvider.notifier).start();

      expect(container.read(powerButtonSosProvider), isFalse);
      expect(button.calls, [PowerButtonMethod.isOn]);
      expect(button.isHeard, isFalse);
    });

    test('FR-2 when it is on, the phone listens again with the notice in '
        "the user's language", () async {
      final container = await startWithItOn();

      expect(container.read(powerButtonSosProvider), isTrue);
      expect(button.calls, [
        PowerButtonMethod.isOn,
        PowerButtonMethod.keepListening,
      ]);
      expect(button.notices, [_english]);
      expect(button.isHeard, isTrue);
    });

    test('CLAUDE.md §7 a phone without the power button (iOS) reads '
        'nothing, and the switch stays unknown', () async {
      await harness.close();
      harness = AccountHarness(
        powerButton: FakePowerButton(isAvailable: false),
      );
      button = harness.powerButton;
      final container = startApp();

      await container.read(powerButtonSosProvider.notifier).start();

      expect(container.read(powerButtonSosProvider), isNull);
      expect(button.calls, isEmpty);
    });

    test('UC-03 E1 a switch that cannot be read stays unknown, and is '
        'logged', () async {
      button.failNext = const PowerButtonFailure('no channel');
      final container = startApp();

      await container.read(powerButtonSosProvider.notifier).start();

      expect(container.read(powerButtonSosProvider), isNull);
      expect(button.isHeard, isFalse);
      expect(logger.entries.single.$1, LogLevel.error);
    });

    test('FR-2 when listening again fails, it stays on, the presses are '
        'still heard, and it is logged', () async {
      final container = await startWithItOn();
      button.failNext = const PowerButtonFailure('not_started');

      container.read(languageProvider.notifier).choose(AppLanguage.urdu);
      await pumpEventQueue();

      expect(container.read(powerButtonSosProvider), isTrue);
      expect(button.isHeard, isTrue);
      expect(logger.entries.single.$1, LogLevel.error);
    });

    test('UI-6 a new language changes the notice while it is on', () async {
      final container = await startWithItOn();

      container.read(languageProvider.notifier).choose(AppLanguage.urdu);
      await pumpEventQueue();

      expect(
        button.notices.last,
        powerButtonNoticeOf(lookupAppLocalizations(AppLanguage.urdu.locale)),
      );
    });

    test('UI-6 a new language changes nothing while it is off', () async {
      final container = startApp();
      await container.read(powerButtonSosProvider.notifier).start();

      container.read(languageProvider.notifier).choose(AppLanguage.urdu);
      await pumpEventQueue();

      expect(button.notices, isEmpty);
    });
  });

  group('The switch on SCR-27 (FR-2, D-037)', () {
    test('FR-2 turning it on keeps it on with the notice, and the presses '
        'are heard; turning it off stops them', () async {
      final container = startApp();
      final controller = container.read(powerButtonSosProvider.notifier);
      await controller.start();

      await controller.turnOn();
      expect(container.read(powerButtonSosProvider), isTrue);
      expect(button.on, isTrue);
      expect(button.notices, [_english]);
      expect(button.isHeard, isTrue);

      await controller.turnOff();
      expect(container.read(powerButtonSosProvider), isFalse);
      expect(button.on, isFalse);
      expect(button.isHeard, isFalse);
      expect(logger.entries.map((entry) => entry.$1), [
        LogLevel.info,
        LogLevel.info,
      ]);
    });

    test('FR-2 when the phone refuses, it throws and stays off', () async {
      final container = startApp();
      final controller = container.read(powerButtonSosProvider.notifier);
      await controller.start();
      button.failNext = const PowerButtonFailure('not_started');

      await expectLater(
        controller.turnOn(),
        throwsA(isA<PowerButtonFailure>()),
      );

      expect(container.read(powerButtonSosProvider), isFalse);
      expect(button.isHeard, isFalse);
    });

    test(
      'FR-2 a change asked for while another is made does nothing more',
      () async {
        final container = startApp();
        final controller = container.read(powerButtonSosProvider.notifier);
        button.holdAnswer = Completer<void>();

        final turningOn = controller.turnOn();
        final turningOff = controller.turnOff();
        button.holdAnswer!.complete();
        await Future.wait([turningOn, turningOff]);

        expect(button.calls, [PowerButtonMethod.turnOn]);
        expect(container.read(powerButtonSosProvider), isTrue);
      },
    );

    test('SEC-1 signing out turns it off', () async {
      final container = await startWithItOn();

      await container.read(accountProvider.notifier).signOut();
      await pumpEventQueue();

      expect(button.on, isFalse);
      expect(button.isHeard, isFalse);
      expect(container.read(powerButtonSosProvider), isFalse);
    });

    test('SEC-1 when it cannot be turned off at sign-out, it shows on, and '
        'the failure is logged', () async {
      final container = await startWithItOn();
      button.failNext = const PowerButtonFailure('no channel');

      await container.read(accountProvider.notifier).signOut();
      await pumpEventQueue();

      expect(container.read(powerButtonSosProvider), isTrue);
      expect(logger.entries.single.$1, LogLevel.error);
    });
  });

  group('The pattern (FR-2, UC-03, A5.9)', () {
    test('UC-03 the pattern starts the emergency like the SOS button, with '
        'the hardware trigger', () async {
      final container = await startWithItOn();

      await press(_pattern());

      expect(container.read(emergencyProvider), isA<EmergencyActive>());
      expect((await incidents()).single.trigger, IncidentTrigger.hardware);
    });

    test('UC-03 E2 presses that do not match start nothing', () async {
      final container = await startWithItOn();

      await press([
        const Duration(milliseconds: 60000),
        const Duration(milliseconds: 61500),
        const Duration(milliseconds: 63001),
        const Duration(milliseconds: 70000),
      ]);

      expect(container.read(emergencyProvider), isA<NoEmergency>());
      expect(await incidents(), isEmpty);
    });

    test('FR-2 with the switch off, the pattern starts nothing', () async {
      final container = startApp();
      await container.read(powerButtonSosProvider.notifier).start();

      await press(_pattern());

      expect(await incidents(), isEmpty);
    });

    test(
      'FR-1 the pattern again during the emergency starts no other',
      () async {
        await startWithItOn();

        await press(_pattern());
        await press(_pattern(70000));

        expect(await incidents(), hasLength(1));
      },
    );

    test('UC-03 before onboarding is done on this phone, the pattern is '
        'ignored and logged', () async {
      final container = await startWithItOn(
        access: accessCheck(onboardingConfirmed: false),
      );

      await press(_pattern());

      expect(container.read(emergencyProvider), isA<NoEmergency>());
      expect(logger.entries.single.$1, LogLevel.warn);
    });

    test('FR-55 while the app is blocked, the pattern still starts the '
        'emergency (D-037)', () async {
      final container = await startWithItOn(
        access: accessCheck(
          statuses: {
            for (final access in RequiredAccess.values)
              access: access == RequiredAccess.location
                  ? AccessStatus.permanentlyDenied
                  : AccessStatus.granted,
          },
        ),
      );

      await press(_pattern());

      expect(container.read(emergencyProvider), isA<EmergencyActive>());
    });

    test('FR-5 while a safety check waits, the pattern answers it with '
        '"I need help"', () async {
      final container = await startWithItOn();
      container.listen(emergencyProvider, (_, _) {});
      await container
          .read(emergencyProvider.notifier)
          .startSafetyCheck(RiskEventReason.riskThreshold);

      await press(_pattern());

      expect(container.read(emergencyProvider), isA<EmergencyActive>());
      expect(
        harness.safetyCheckSync.riskEvents.last.outcome,
        SafetyCheckOutcome.help,
      );
      expect((await incidents()).single.trigger, IncidentTrigger.safetyCheck);
    });
  });
}

/// English, as the user's choice, so the tests don't follow the language of
/// the computer running them.
final class _English extends LanguageController {
  @override
  AppLanguage? build() => AppLanguage.english;
}
