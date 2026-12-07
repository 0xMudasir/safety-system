import 'package:flutter/gestures.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:flutter_tabler_icons/flutter_tabler_icons.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:safetysystem/core/constants.dart';
import 'package:safetysystem/core/domain/enums.dart';
import 'package:safetysystem/core/l10n/app_language.dart';
import 'package:safetysystem/core/widgets/app_header.dart';
import 'package:safetysystem/core/widgets/app_navigation_bar.dart';
import 'package:safetysystem/features/emergency/domain/emergency_state.dart';
import 'package:safetysystem/features/emergency/domain/incident.dart';
import 'package:safetysystem/features/emergency/presentation/emergency_active_screen.dart';
import 'package:safetysystem/features/home/presentation/home_screen.dart';
import 'package:safetysystem/features/home/presentation/sos_button.dart';

import '../../../support/account_app.dart';
import '../../../support/account_harness.dart';
import '../../../support/account_stage.dart';

/// The hold completes on the first frame after its 2 seconds.
const _oneFrame = Duration(milliseconds: 16);

/// A phone-sized screen: 360 x 780.
void _usePhoneScreen(WidgetTester tester) {
  tester.view
    ..physicalSize = const Size(1080, 2340)
    ..devicePixelRatio = 3;
  addTearDown(tester.view.reset);
}

/// A signed-in, onboarded user, on Home unless an emergency is going on.
Future<AccountApp> _openApp(
  WidgetTester tester,
  AccountHarness harness, {
  AppLanguage language = AppLanguage.english,
  List<Override> overrides = const [],
  bool emergencyGoingOn = false,
}) async {
  final user = harness.auth.addAccount(
    email: testEmail,
    password: testPassword,
  );
  harness.backend.addProfile(user);
  await harness.confirmOnboardingHere(user.id);
  await harness.service.signIn(email: testEmail, password: testPassword);
  if (emergencyGoingOn) {
    await harness.emergency.start(IncidentTrigger.manual);
  }
  final app = AccountApp(
    tester,
    harness,
    language: language,
    overrides: overrides,
  );
  await app.start();
  await app.restore();
  return app;
}

/// Presses the SOS button and keeps it down for [duration]; returns the
/// finger, still down.
Future<TestGesture> _holdSos(WidgetTester tester, Duration duration) async {
  final finger = await tester.startGesture(
    tester.getCenter(find.byType(SosButton)),
  );
  await tester.pump(kPressTimeout);
  await tester.pump(duration);
  return finger;
}

Future<List<Incident>> _incidents(AccountHarness harness) async {
  final active = await harness.incidents.active(harness.auth.currentUser!.id);
  return [?active];
}

void main() {
  late AccountHarness harness;

  setUp(() => harness = AccountHarness());
  tearDown(() => harness.close());

  group('SOS on SCR-09 Home (FR-1, USE-1, BR-1)', () {
    testWidgets('FR-1 USE-1 BR-1 holding SOS for 2 seconds starts the '
        'emergency straight away and opens SCR-13', (tester) async {
      _usePhoneScreen(tester);
      final app = await _openApp(tester, harness);

      final finger = await _holdSos(
        tester,
        AppConstants.sosHoldDuration + _oneFrame,
      );
      await finger.up();
      await tester.pumpAndSettle();

      expect(find.byType(EmergencyActiveScreen), findsOneWidget);
      expect(
        find.descendant(
          of: find.byType(AppHeader),
          matching: find.text(app.l10n.emergencyActiveTitle),
        ),
        findsOneWidget,
      );
      final incident = (await _incidents(harness)).single;
      expect(incident.trigger, IncidentTrigger.manual);
      expect(harness.incidentSync.incidents, [incident]);
      expect(harness.communicator.started, [incident]);
    });

    testWidgets('FR-1 letting go before 2 seconds starts nothing', (
      tester,
    ) async {
      _usePhoneScreen(tester);
      await _openApp(tester, harness);

      final finger = await _holdSos(
        tester,
        AppConstants.sosHoldDuration - const Duration(milliseconds: 200),
      );
      await finger.up();
      await tester.pump(AppConstants.sosHoldDuration);
      await tester.pumpAndSettle();

      expect(find.byType(HomeScreen), findsOneWidget);
      expect(await _incidents(harness), isEmpty);
    });

    testWidgets('FR-1 a hold starts over each time: two short holds start '
        'nothing', (tester) async {
      _usePhoneScreen(tester);
      await _openApp(tester, harness);
      final half = AppConstants.sosHoldDuration * 0.6;

      for (var hold = 0; hold < 2; hold++) {
        final finger = await _holdSos(tester, half);
        await finger.up();
        await tester.pump();
      }
      await tester.pumpAndSettle();

      expect(await _incidents(harness), isEmpty);
    });

    testWidgets('FR-1 a finger that starts a hold, then drags across the '
        'button, starts nothing', (tester) async {
      _usePhoneScreen(tester);
      await _openApp(tester, harness);

      final finger = await _holdSos(
        tester,
        AppConstants.sosHoldDuration * 0.25,
      );
      await finger.moveBy(const Offset(0, -60));
      await tester.pump(AppConstants.sosHoldDuration * 2);
      await finger.up();
      await tester.pumpAndSettle();

      expect(await _incidents(harness), isEmpty);
    });

    testWidgets("UI-7 a screen reader's press and hold starts the emergency", (
      tester,
    ) async {
      _usePhoneScreen(tester);
      final semantics = tester.ensureSemantics();
      await _openApp(tester, harness);

      tester.semantics.longPress(find.semantics.byLabel(RegExp('SOS')));
      await tester.pumpAndSettle();

      expect(find.byType(EmergencyActiveScreen), findsOneWidget);
      semantics.dispose();
    });
  });

  group('SCR-13 Emergency active (UC-02, USE-2, REL-2)', () {
    testWidgets('REL-2 an emergency going on is the first screen after a '
        'restart', (tester) async {
      _usePhoneScreen(tester);
      await _openApp(tester, harness, emergencyGoingOn: true);

      expect(find.byType(EmergencyActiveScreen), findsOneWidget);
      expect(find.byType(HomeScreen), findsNothing);
    });

    testWidgets('USE-2 SCR-13 shows that the emergency is active, when it '
        'started and the connection, with no way back to the tabs', (
      tester,
    ) async {
      _usePhoneScreen(tester);
      final app = await _openApp(tester, harness, emergencyGoingOn: true);
      final startedAt = TimeOfDay.fromDateTime(harness.clock.now().toLocal());

      expect(
        find.text(
          app.l10n.emergencyStartedAt(
            const DefaultMaterialLocalizations().formatTimeOfDay(startedAt),
          ),
        ),
        findsOneWidget,
      );
      expect(find.text(app.l10n.connectionOnline), findsOneWidget);
      expect(find.byType(AppNavigationBar), findsNothing);
      expect(tester.widget<AppHeader>(find.byType(AppHeader)).onBack, isNull);
    });

    testWidgets('FR-37 SCR-13 tells the user when the emergency could not be '
        'saved on the phone', (tester) async {
      _usePhoneScreen(tester);
      final app = await _openApp(
        tester,
        harness,
        overrides: [
          emergencyAt(
            EmergencyActive(
              incident: Incident(
                id: 'i-1',
                trigger: IncidentTrigger.manual,
                startedAt: harness.clock.now(),
              ),
              savedOnPhone: false,
            ),
          ),
        ],
      );

      expect(find.text(app.l10n.emergencyNotSaved), findsOneWidget);
      expect(find.byIcon(TablerIcons.alert_triangle), findsOneWidget);
    });
  });

  group('SCR-13 accessibility (UI-3, UI-6, UI-7)', () {
    testWidgets('UI-7 SCR-13 meets the tap target, label and contrast '
        'guidelines', (tester) async {
      _usePhoneScreen(tester);
      final semantics = tester.ensureSemantics();
      await _openApp(tester, harness, emergencyGoingOn: true);

      await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
      await expectLater(tester, meetsGuideline(iOSTapTargetGuideline));
      await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
      await expectLater(tester, meetsGuideline(textContrastGuideline));
      semantics.dispose();
    });

    testWidgets('UI-3 UI-7 SCR-13 fits a small phone at twice the text size', (
      tester,
    ) async {
      tester.view
        ..physicalSize = const Size(720, 1280)
        ..devicePixelRatio = 2;
      addTearDown(tester.view.reset);
      tester.platformDispatcher.textScaleFactorTestValue = 2;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

      await _openApp(tester, harness, emergencyGoingOn: true);

      expect(find.byType(EmergencyActiveScreen), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('UI-6 SCR-13 works in Urdu, right to left', (tester) async {
      _usePhoneScreen(tester);
      await _openApp(
        tester,
        harness,
        language: AppLanguage.urdu,
        emergencyGoingOn: true,
      );

      final screen = tester.element(find.byType(EmergencyActiveScreen));
      expect(Directionality.of(screen), TextDirection.rtl);
      expect(tester.takeException(), isNull);
    });
  });
}
