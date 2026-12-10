import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:safetysystem/core/di/core_providers.dart';
import 'package:safetysystem/core/domain/enums.dart';
import 'package:safetysystem/core/l10n/app_language.dart';
import 'package:safetysystem/features/emergency/presentation/emergency_active_screen.dart';
import 'package:safetysystem/features/emergency/presentation/safety_check_screen.dart';
import 'package:safetysystem/features/home/presentation/home_screen.dart';

import '../../../support/account_app.dart';
import '../../../support/account_harness.dart';
import '../../../support/fake_timers.dart';

/// A phone-sized screen: 360 x 780.
void _usePhoneScreen(WidgetTester tester) {
  tester.view
    ..physicalSize = const Size(1080, 2340)
    ..devicePixelRatio = 3;
  addTearDown(tester.view.reset);
}

/// A signed-in, onboarded user whose safety check for [reason] waits for an
/// answer, with the 60 seconds of their profile.
Future<AccountApp> _openCheck(
  WidgetTester tester,
  AccountHarness harness,
  FakeTimers timers, {
  AppLanguage language = AppLanguage.english,
  RiskEventReason reason = RiskEventReason.riskThreshold,
}) async {
  final user = harness.auth.addAccount(
    email: testEmail,
    password: testPassword,
  );
  harness.backend.addProfile(user);
  await harness.confirmOnboardingHere(user.id);
  await harness.service.signIn(email: testEmail, password: testPassword);
  await harness.safetyChecks.start(reason);
  final app = AccountApp(
    tester,
    harness,
    language: language,
    overrides: [timerStarterProvider.overrideWithValue(timers.start)],
  );
  await app.start();
  await app.restore();
  return app;
}

/// The phone's clock and the screen move on by [time].
Future<void> _wait(
  WidgetTester tester,
  AccountHarness harness,
  Duration time,
) async {
  harness.clock.advance(time);
  await tester.pump(time);
}

List<SafetyCheckOutcome> _closedOutcomes(AccountHarness harness) => [
  for (final check in harness.safetyCheckSync.riskEvents)
    if (check.outcome != SafetyCheckOutcome.pending) check.outcome,
];

void main() {
  late AccountHarness harness;
  late FakeTimers timers;

  setUp(() {
    harness = AccountHarness();
    timers = FakeTimers();
  });
  tearDown(() => harness.close());

  group('SCR-12 Safety check (FR-5, FR-6, UC-07)', () {
    testWidgets('FR-5 UC-07 SCR-12 asks if the user is safe, with the reason '
        'and the time left', (tester) async {
      _usePhoneScreen(tester);
      final app = await _openCheck(
        tester,
        harness,
        timers,
        reason: RiskEventReason.journeyDelay,
      );

      expect(find.byType(SafetyCheckScreen), findsOneWidget);
      for (final text in [
        app.l10n.safetyCheckTitle,
        app.l10n.safetyCheckJourneyDelay,
        app.l10n.imSafe,
        app.l10n.safetyCheckNeedHelp,
        app.l10n.safetyCheckAutoHelp,
        '1:00',
      ]) {
        expect(find.text(text), findsOneWidget, reason: text);
      }
    });

    for (final reason in RiskEventReason.values) {
      testWidgets('FR-5 FR-16 SCR-12 says why a ${reason.name} check started, '
          'and only that', (tester) async {
        _usePhoneScreen(tester);
        final app = await _openCheck(tester, harness, timers, reason: reason);

        final reasons = {
          RiskEventReason.riskThreshold: app.l10n.safetyCheckRiskThreshold,
          RiskEventReason.routeDeviation: app.l10n.safetyCheckRouteDeviation,
          RiskEventReason.journeyDelay: app.l10n.safetyCheckJourneyDelay,
        };
        for (final MapEntry(key: shown, value: text) in reasons.entries) {
          expect(
            find.text(text),
            shown == reason ? findsOneWidget : findsNothing,
            reason: shown.name,
          );
        }
      });
    }

    testWidgets('FR-6 the time left goes down each second', (tester) async {
      _usePhoneScreen(tester);
      await _openCheck(tester, harness, timers);

      await _wait(tester, harness, const Duration(seconds: 1));
      expect(find.text('0:59'), findsOneWidget);
      await _wait(tester, harness, const Duration(seconds: 58));
      expect(find.text('0:01'), findsOneWidget);
    });

    testWidgets("FR-5 \"I'm safe\" closes the check and goes back Home", (
      tester,
    ) async {
      _usePhoneScreen(tester);
      final app = await _openCheck(tester, harness, timers);

      await app.tapButton(app.l10n.imSafe);

      expect(find.byType(HomeScreen), findsOneWidget);
      expect(_closedOutcomes(harness), [SafetyCheckOutcome.safe]);
      expect(harness.incidentSync.incidents, isEmpty);
    });

    testWidgets('FR-5 "I need help" starts the emergency and opens SCR-13', (
      tester,
    ) async {
      _usePhoneScreen(tester);
      final app = await _openCheck(tester, harness, timers);

      await app.tapButton(app.l10n.safetyCheckNeedHelp);

      expect(find.byType(EmergencyActiveScreen), findsOneWidget);
      expect(_closedOutcomes(harness), [SafetyCheckOutcome.help]);
      expect(
        harness.incidentSync.incidents.single.trigger,
        IncidentTrigger.safetyCheck,
      );
    });

    testWidgets('FR-6 when the time runs out, the emergency starts and SCR-13 '
        'opens', (tester) async {
      _usePhoneScreen(tester);
      await _openCheck(tester, harness, timers);

      await _wait(tester, harness, const Duration(seconds: 60));
      timers.active!.fire();
      await tester.pumpAndSettle();

      expect(find.byType(EmergencyActiveScreen), findsOneWidget);
      expect(_closedOutcomes(harness), [SafetyCheckOutcome.noResponse]);
    });
  });

  group('SCR-12 accessibility (UI-3, UI-6, UI-7)', () {
    testWidgets('UI-7 SCR-12 meets the tap target, label and contrast '
        'guidelines, and reads the time left out', (tester) async {
      _usePhoneScreen(tester);
      final semantics = tester.ensureSemantics();
      final app = await _openCheck(tester, harness, timers);

      expect(find.bySemanticsLabel('60 seconds left'), findsOneWidget);
      expect(
        tester.getSemantics(find.text(app.l10n.safetyCheckTitle)),
        matchesSemantics(
          label: app.l10n.safetyCheckTitle,
          isHeader: true,
          namesRoute: true,
        ),
      );
      await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
      await expectLater(tester, meetsGuideline(iOSTapTargetGuideline));
      await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
      await expectLater(tester, meetsGuideline(textContrastGuideline));
      semantics.dispose();
    });

    testWidgets('UI-3 UI-7 SCR-12 fits a small phone at twice the text size, '
        'and both answers can be reached', (tester) async {
      tester.view
        ..physicalSize = const Size(720, 1280)
        ..devicePixelRatio = 2;
      addTearDown(tester.view.reset);
      tester.platformDispatcher.textScaleFactorTestValue = 2;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

      final app = await _openCheck(tester, harness, timers);

      expect(tester.takeException(), isNull);
      await app.tapButton(app.l10n.safetyCheckNeedHelp);
      expect(find.byType(EmergencyActiveScreen), findsOneWidget);
    });

    testWidgets('UI-6 SCR-12 works in Urdu, right to left', (tester) async {
      _usePhoneScreen(tester);
      final app = await _openCheck(
        tester,
        harness,
        timers,
        language: AppLanguage.urdu,
      );

      final screen = tester.element(find.byType(SafetyCheckScreen));
      expect(Directionality.of(screen), TextDirection.rtl);
      expect(find.text(app.l10n.safetyCheckTitle), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });
}
