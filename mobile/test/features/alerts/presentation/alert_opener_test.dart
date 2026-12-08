import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:safetysystem/features/account/presentation/welcome_screen.dart';
import 'package:safetysystem/features/alerts/presentation/emergency_alert_screen.dart';
import 'package:safetysystem/features/emergency/presentation/emergency_active_screen.dart';
import 'package:safetysystem/features/home/presentation/home_screen.dart';

import '../../../support/account_app.dart';
import '../../../support/account_harness.dart';
import '../../../support/received_alerts.dart';

/// A phone-sized screen: 360 x 780.
void _usePhoneScreen(WidgetTester tester) {
  tester.view
    ..physicalSize = const Size(1080, 2340)
    ..devicePixelRatio = 3;
  addTearDown(tester.view.reset);
}

void main() {
  late AccountHarness harness;
  late ReceivedAlerts alerts;

  setUp(() {
    harness = AccountHarness();
    alerts = ReceivedAlerts()..emergencies.going = [ownerEmergency()];
  });
  tearDown(() async {
    await alerts.close();
    await harness.close();
  });

  String needsHelp(AccountApp app) =>
      app.l10n.pushEmergencyTitle(testOwnerName);

  group('AlertOpener (FR-22, FR-24, UC-08)', () {
    testWidgets('FR-22 UC-08 tapping a "needs help" notification opens SCR-20 '
        'for its emergency, and back returns Home', (tester) async {
      _usePhoneScreen(tester);
      final app = await openAsContact(tester, harness, alerts);
      expect(find.byType(HomeScreen), findsOneWidget);

      harness.notifications.tap(testIncidentId);
      await tester.pumpAndSettle();

      expect(find.byType(EmergencyAlertScreen), findsOneWidget);
      expect(find.text(needsHelp(app)), findsOneWidget);

      await app.back();
      expect(find.byType(HomeScreen), findsOneWidget);
    });

    testWidgets('FR-22 a notification tap that started the app opens SCR-20 '
        'once the app is drawn', (tester) async {
      _usePhoneScreen(tester);
      harness.notifications.launchPayload = testIncidentId;

      final app = await openAsContact(tester, harness, alerts);

      expect(find.byType(EmergencyAlertScreen), findsOneWidget);
      expect(find.text(needsHelp(app)), findsOneWidget);
    });

    testWidgets('FR-22 an emergency alert that arrives while the app is on '
        'screen opens SCR-20', (tester) async {
      _usePhoneScreen(tester);
      final app = await openAsContact(tester, harness, alerts);

      alerts.messaging.receive(ownerPush('emergency_alert'));
      await tester.pumpAndSettle();

      expect(find.byType(EmergencyAlertScreen), findsOneWidget);
      expect(find.text(needsHelp(app)), findsOneWidget);
    });

    testWidgets('FR-1 a "safe" push, or one the app does not know, opens '
        'nothing', (tester) async {
      _usePhoneScreen(tester);
      await openAsContact(tester, harness, alerts);

      alerts.messaging
        ..receive(ownerPush('user_safe'))
        ..receive(ownerPush('journey_shared'));
      await tester.pumpAndSettle();

      expect(find.byType(EmergencyAlertScreen), findsNothing);
      expect(find.byType(HomeScreen), findsOneWidget);
    });

    testWidgets('FR-22 the emergency already open is not opened again, and '
        'another one opens on top', (tester) async {
      _usePhoneScreen(tester);
      alerts.emergencies.going = [
        ownerEmergency(),
        ownerEmergency(incidentId: 'incident-2'),
      ];
      final app = await openAsContact(tester, harness, alerts);

      harness.notifications.tap(testIncidentId);
      await tester.pumpAndSettle();
      alerts.messaging.receive(ownerPush('emergency_alert'));
      harness.notifications.tap(testIncidentId);
      await tester.pumpAndSettle();
      expect(find.byType(EmergencyAlertScreen), findsOneWidget);

      harness.notifications.tap('incident-2');
      await tester.pumpAndSettle();
      expect(
        find.byType(EmergencyAlertScreen, skipOffstage: false),
        findsNWidgets(2),
      );

      await app.back();
      await app.back();
      expect(find.byType(HomeScreen), findsOneWidget);
    });

    testWidgets('BR-1 during the user\'s own emergency, SCR-13 stays in '
        'front', (tester) async {
      _usePhoneScreen(tester);
      await openAsContact(tester, harness, alerts, ownEmergency: true);
      expect(find.byType(EmergencyActiveScreen), findsOneWidget);

      harness.notifications.tap(testIncidentId);
      alerts.messaging.receive(ownerPush('emergency_alert'));
      await tester.pumpAndSettle();

      expect(
        find.byType(EmergencyActiveScreen, skipOffstage: false),
        findsOneWidget,
      );
      expect(
        find.byType(EmergencyAlertScreen, skipOffstage: false),
        findsNothing,
      );
    });

    testWidgets('SEC-1 before sign-in, a tap opens nothing', (tester) async {
      _usePhoneScreen(tester);
      final app = AccountApp(
        tester,
        harness,
        overrides: alerts.overridesFor(harness),
      );
      await app.start();
      await app.restore();
      await app.startAlertOpener();

      harness.notifications.tap(testIncidentId);
      await tester.pumpAndSettle();

      expect(
        find.byType(EmergencyAlertScreen, skipOffstage: false),
        findsNothing,
      );
      expect(find.byType(WelcomeScreen, skipOffstage: false), findsOneWidget);
    });
  });
}
