import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:safetysystem/core/l10n/app_language.dart';
import 'package:safetysystem/core/platform/power_button.dart';
import 'package:safetysystem/core/widgets/app_navigation_bar.dart';
import 'package:safetysystem/core/widgets/app_switch.dart';
import 'package:safetysystem/core/widgets/inline_error.dart';
import 'package:safetysystem/features/settings/presentation/safety_settings_screen.dart';
import 'package:safetysystem/features/settings/presentation/settings_screen.dart';

import '../../../support/account_app.dart';
import '../../../support/account_harness.dart';
import '../../../support/fake_power_button.dart';

/// A phone-sized screen: 360 x 780.
void _usePhoneScreen(WidgetTester tester) {
  tester.view
    ..physicalSize = const Size(1080, 2340)
    ..devicePixelRatio = 3;
  addTearDown(tester.view.reset);
}

/// A signed-in, onboarded user on SCR-26 Settings.
Future<AccountApp> _openSettings(
  WidgetTester tester,
  AccountHarness harness, {
  AppLanguage language = AppLanguage.english,
}) async {
  final user = harness.auth.addAccount(
    email: testEmail,
    password: testPassword,
  );
  harness.backend.addProfile(user);
  await harness.confirmOnboardingHere(user.id);
  await harness.service.signIn(email: testEmail, password: testPassword);
  final app = AccountApp(tester, harness, language: language);
  await app.start();
  await app.restore();
  await app.openTab(AppTab.settings);
  return app;
}

/// SCR-26, then SCR-27 Safety settings.
Future<AccountApp> _openSafetySettings(
  WidgetTester tester,
  AccountHarness harness, {
  AppLanguage language = AppLanguage.english,
}) async {
  final app = await _openSettings(tester, harness, language: language);
  await app.tap(find.text(app.l10n.settingsSafety));
  return app;
}

bool _switchOn(WidgetTester tester) =>
    tester.widget<AppSwitch>(find.byType(AppSwitch)).value;

void main() {
  late AccountHarness harness;

  setUp(() => harness = AccountHarness());
  tearDown(() => harness.close());

  group('SCR-26 Settings and SCR-27 Safety settings (FR-2, SRS 4.5)', () {
    testWidgets('SRS 4.5 the Settings tab opens SCR-26, and its Safety '
        'settings row opens SCR-27; back returns', (tester) async {
      _usePhoneScreen(tester);
      final app = await _openSettings(tester, harness);
      final l10n = app.l10n;

      expect(find.byType(SettingsScreen), findsOneWidget);
      expect(find.text(l10n.tabSettings), findsWidgets);
      expect(find.text(l10n.settingsSafetyDetail), findsOneWidget);

      await app.tap(find.text(l10n.settingsSafety));
      expect(find.byType(SafetySettingsScreen), findsOneWidget);
      expect(find.text(l10n.safetySettingsOther), findsOneWidget);
      expect(find.text(l10n.powerButtonSos), findsOneWidget);
      expect(find.text(l10n.powerButtonSosDetail), findsOneWidget);

      await app.back();
      expect(find.byType(SettingsScreen), findsOneWidget);
    });

    testWidgets('FR-2 the switch is off until the user turns it on, and '
        'turns power-button SOS on and off', (tester) async {
      _usePhoneScreen(tester);
      final app = await _openSafetySettings(tester, harness);
      expect(_switchOn(tester), isFalse);

      await app.tap(find.byType(AppSwitch));
      expect(_switchOn(tester), isTrue);
      expect(harness.powerButton.on, isTrue);

      await app.tap(find.text(app.l10n.powerButtonSos));
      expect(_switchOn(tester), isFalse);
      expect(harness.powerButton.on, isFalse);
    });

    testWidgets('FR-2 the switch shows it on when the phone keeps it on', (
      tester,
    ) async {
      _usePhoneScreen(tester);
      harness.powerButton.on = true;

      await _openSafetySettings(tester, harness);

      expect(_switchOn(tester), isTrue);
    });

    testWidgets('FR-2 when the phone refuses, the switch stays off and says '
        'so', (tester) async {
      _usePhoneScreen(tester);
      final app = await _openSafetySettings(tester, harness);
      harness.powerButton.failNext = const PowerButtonFailure('not_started');

      await app.tap(find.byType(AppSwitch));

      expect(_switchOn(tester), isFalse);
      expect(
        find.widgetWithText(InlineError, app.l10n.powerButtonSosFailed),
        findsOneWidget,
      );

      await app.tap(find.byType(AppSwitch));
      expect(_switchOn(tester), isTrue);
      expect(find.byType(InlineError), findsNothing);
    });

    testWidgets('CLAUDE.md §7 on a phone without the power button (iOS), the '
        'switch is hidden', (tester) async {
      _usePhoneScreen(tester);
      await harness.close();
      harness = AccountHarness(
        powerButton: FakePowerButton(isAvailable: false),
      );
      final app = await _openSafetySettings(tester, harness);

      expect(find.byType(SafetySettingsScreen), findsOneWidget);
      expect(find.text(app.l10n.powerButtonSos), findsNothing);
      expect(find.byType(AppSwitch), findsNothing);
    });
  });

  group('SCR-26 and SCR-27 accessibility (UI-3, UI-6, UI-7)', () {
    /// Shows SCR-26, then SCR-27, and calls [check] on each.
    Future<void> visitEveryScreen(
      WidgetTester tester,
      Future<void> Function() check, {
      AppLanguage language = AppLanguage.english,
    }) async {
      final app = await _openSettings(tester, harness, language: language);
      await check();
      await app.tap(find.text(app.l10n.settingsSafety));
      await check();
    }

    testWidgets('UI-7 SCR-26 and SCR-27 meet the tap target, label and '
        'contrast guidelines; the switch reads as its row', (tester) async {
      _usePhoneScreen(tester);
      final semantics = tester.ensureSemantics();

      await visitEveryScreen(tester, () async {
        await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
        await expectLater(tester, meetsGuideline(iOSTapTargetGuideline));
        await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
        await expectLater(tester, meetsGuideline(textContrastGuideline));
      });
      final row = tester.getSemantics(find.byType(AppSwitch));
      expect(row.label, contains('Power-button SOS'));

      semantics.dispose();
    });

    testWidgets(
      'UI-3 UI-7 SCR-26 and SCR-27 fit a small phone at twice the text size',
      (tester) async {
        tester.view
          ..physicalSize = const Size(720, 1280)
          ..devicePixelRatio = 2;
        addTearDown(tester.view.reset);
        tester.platformDispatcher.textScaleFactorTestValue = 2;
        addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

        await visitEveryScreen(tester, () async {
          expect(tester.takeException(), isNull);
        });
      },
    );

    testWidgets('UI-6 SCR-26 and SCR-27 work in Urdu, right to left', (
      tester,
    ) async {
      _usePhoneScreen(tester);
      var screens = 0;

      await visitEveryScreen(tester, language: AppLanguage.urdu, () async {
        final screen = tester.element(find.byType(Scaffold).last);
        expect(Directionality.of(screen), TextDirection.rtl);
        expect(tester.takeException(), isNull);
        screens++;
      });

      expect(screens, 2);
    });
  });
}
