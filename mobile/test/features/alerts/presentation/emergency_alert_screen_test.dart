import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:safetysystem/core/formatting/coordinates.dart';
import 'package:safetysystem/core/l10n/app_language.dart';
import 'package:safetysystem/core/network/api_failure.dart';
import 'package:safetysystem/core/platform/map_view.dart';
import 'package:safetysystem/core/theme/app_dimensions.dart';
import 'package:safetysystem/core/widgets/app_header.dart';
import 'package:safetysystem/core/widgets/app_map.dart';
import 'package:safetysystem/core/widgets/banners.dart';
import 'package:safetysystem/features/alerts/presentation/emergency_alert_screen.dart';
import 'package:safetysystem/features/home/presentation/home_screen.dart';

import '../../../support/account_app.dart';
import '../../../support/account_harness.dart';
import '../../../support/database_rows.dart';
import '../../../support/fake_map.dart';
import '../../../support/received_alerts.dart';

/// A phone-sized screen: 360 x 780.
void _usePhoneScreen(WidgetTester tester) {
  tester.view
    ..physicalSize = const Size(1080, 2340)
    ..devicePixelRatio = 3;
  addTearDown(tester.view.reset);
}

/// [testTime] as the phone shows a time of day.
String _recordedTime() => const DefaultMaterialLocalizations().formatTimeOfDay(
  TimeOfDay.fromDateTime(testTime.toLocal()),
);

const _offline = ApiUnreachable('offline');

void main() {
  late AccountHarness harness;
  late ReceivedAlerts alerts;

  setUp(() {
    harness = AccountHarness();
    alerts = ReceivedAlerts()
      ..emergencies.going = [
        ownerEmergency(location: locationAt(33.684422, 73.047882)),
      ];
  });
  tearDown(() async {
    await alerts.close();
    await harness.close();
  });

  /// The contact taps the "needs help" notification: SCR-20.
  Future<AccountApp> openAlert(
    WidgetTester tester, {
    AppLanguage language = AppLanguage.english,
  }) async {
    final app = await openAsContact(
      tester,
      harness,
      alerts,
      language: language,
    );
    harness.notifications.tap(testIncidentId);
    await tester.pumpAndSettle();
    return app;
  }

  /// SCR-20's refresh comes due.
  Future<void> refresh(WidgetTester tester) async {
    alerts.nextRefresh!.fire();
    await tester.pumpAndSettle();
  }

  bool emergencyDot(WidgetTester tester) =>
      tester.widget<AppHeader>(find.byType(AppHeader)).emergencyDot;

  group('SCR-20 Emergency alert received (FR-22, FR-24, UC-08)', () {
    testWidgets('FR-24 UC-08 SCR-20 shows whose emergency it is, their latest '
        'location and when it was taken', (tester) async {
      _usePhoneScreen(tester);
      final app = await openAlert(tester);
      final l10n = app.l10n;

      expect(find.text(l10n.pushEmergencyTitle(testOwnerName)), findsOneWidget);
      expect(emergencyDot(tester), isTrue);
      expect(find.text(l10n.emergencyAlertLatestLocation), findsOneWidget);
      expect(find.text('33.6844, 73.0479'), findsOneWidget);
      expect(
        find.text(l10n.emergencyAlertRecordedAt(_recordedTime())),
        findsOneWidget,
      );
      expect(find.byType(OfflineBanner), findsNothing);
      expect(
        shownMap(tester),
        const MapScene([
          MapMarker(
            MapMarkerKind.sharedLocation,
            latitude: 33.684422,
            longitude: 73.047882,
          ),
        ]),
      );
      expect(
        tester.getTopLeft(find.byType(FakeMap)).dy,
        lessThan(
          tester.getTopLeft(find.text(l10n.emergencyAlertLatestLocation)).dy,
        ),
        reason: 'the map is above the card',
      );
      final map = tester.widget<AppMap>(find.byType(AppMap));
      expect(map.label, l10n.sharedLocationMapLabel);
      expect(map.height, AppSizes.journeyMapHeight);
    });

    testWidgets('FR-24 before their phone has shared a location, the card '
        'says so', (tester) async {
      _usePhoneScreen(tester);
      alerts.emergencies.going = [ownerEmergency()];
      final app = await openAlert(tester);

      expect(find.text(app.l10n.emergencyAlertNoLocation), findsOneWidget);
      expect(
        find.text(app.l10n.emergencyAlertRecordedAt(_recordedTime())),
        findsNothing,
      );
      expect(find.byType(FakeMap), findsNothing);
    });

    testWidgets('A5.7 FR-24 while SCR-20 is open, the location is read again '
        'every 15 s', (tester) async {
      _usePhoneScreen(tester);
      await openAlert(tester);

      alerts.emergencies.going = [
        ownerEmergency(location: locationAt(33.7, 73.1)),
      ];
      await refresh(tester);

      expect(find.text(coordinatesOf(33.7, 73.1)), findsOneWidget);
      expect(find.text('33.6844, 73.0479'), findsNothing);
      expect(alerts.emergencies.requests, 2);
    });

    testWidgets('FR-1 BR-7 once the emergency has ended, a note says so and '
        'the location is no longer read', (tester) async {
      _usePhoneScreen(tester);
      final app = await openAlert(tester);

      alerts.emergencies.going = [];
      await refresh(tester);

      expect(find.text(app.l10n.emergencyAlertOver), findsOneWidget);
      expect(find.text(app.l10n.emergencyAlertTitle), findsOneWidget);
      expect(emergencyDot(tester), isFalse);
      expect(find.text(app.l10n.emergencyAlertLatestLocation), findsNothing);
      expect(alerts.nextRefresh, isNull);
    });

    testWidgets('FR-24 without a connection, the last location stays under an '
        'offline strip until the next answer', (tester) async {
      _usePhoneScreen(tester);
      final app = await openAlert(tester);

      alerts.emergencies.failure = _offline;
      await refresh(tester);

      expect(find.text(app.l10n.emergencyAlertOffline), findsOneWidget);
      expect(find.text('33.6844, 73.0479'), findsOneWidget);
      expect(
        find.text(app.l10n.pushEmergencyTitle(testOwnerName)),
        findsOneWidget,
      );

      alerts.emergencies.failure = null;
      await refresh(tester);

      expect(find.text(app.l10n.emergencyAlertOffline), findsNothing);
    });

    testWidgets('FR-24 when the backend cannot be reached at first, SCR-20 '
        'says so and tries again', (tester) async {
      _usePhoneScreen(tester);
      alerts.emergencies.failure = _offline;
      final app = await openAlert(tester);

      expect(find.byType(EmergencyAlertScreen), findsOneWidget);
      expect(find.text(app.l10n.emergencyAlertTitle), findsOneWidget);
      expect(find.text(app.l10n.emergencyAlertOffline), findsOneWidget);
      expect(find.text(app.l10n.emergencyAlertLatestLocation), findsNothing);

      alerts.emergencies.failure = null;
      await refresh(tester);

      expect(find.text('33.6844, 73.0479'), findsOneWidget);
    });

    testWidgets('FR-24 closing SCR-20 stops reading the location', (
      tester,
    ) async {
      _usePhoneScreen(tester);
      final app = await openAlert(tester);

      await app.back();

      expect(find.byType(HomeScreen), findsOneWidget);
      expect(alerts.nextRefresh, isNull);
    });

    testWidgets('UI-7 a screen reader reads the location card as one item', (
      tester,
    ) async {
      _usePhoneScreen(tester);
      final semantics = tester.ensureSemantics();
      final app = await openAlert(tester);

      final card = tester.getSemantics(
        find.text(app.l10n.emergencyAlertLatestLocation),
      );
      expect(
        card.label,
        [
          app.l10n.emergencyAlertLatestLocation,
          '33.6844, 73.0479',
          app.l10n.emergencyAlertRecordedAt(_recordedTime()),
        ].join('\n'),
      );
      semantics.dispose();
    });

    testWidgets('UI-7 SCR-20 meets the tap target, label and contrast '
        'guidelines', (tester) async {
      _usePhoneScreen(tester);
      final semantics = tester.ensureSemantics();
      await openAlert(tester);
      alerts.emergencies.failure = _offline;
      await refresh(tester);

      await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
      await expectLater(tester, meetsGuideline(iOSTapTargetGuideline));
      await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
      await expectLater(tester, meetsGuideline(textContrastGuideline));
      semantics.dispose();
    });

    testWidgets('UI-3 UI-7 SCR-20 fits a small phone at twice the text size', (
      tester,
    ) async {
      tester.view
        ..physicalSize = const Size(720, 1280)
        ..devicePixelRatio = 2;
      addTearDown(tester.view.reset);
      tester.platformDispatcher.textScaleFactorTestValue = 2;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

      final app = await openAlert(tester);
      alerts.emergencies.failure = _offline;
      await refresh(tester);

      expect(find.text(app.l10n.emergencyAlertOffline), findsOneWidget);
      expect(tester.takeException(), isNull);

      alerts.emergencies
        ..failure = null
        ..going = [];
      await refresh(tester);

      expect(find.text(app.l10n.emergencyAlertOver), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('UI-6 SCR-20 works in Urdu, right to left, with the '
        'coordinates left to right', (tester) async {
      _usePhoneScreen(tester);
      final app = await openAlert(tester, language: AppLanguage.urdu);

      final screen = tester.element(find.byType(EmergencyAlertScreen));
      expect(Directionality.of(screen), TextDirection.rtl);
      expect(
        find.text(app.l10n.pushEmergencyTitle(testOwnerName)),
        findsOneWidget,
      );
      expect(
        tester.widget<Text>(find.text('33.6844, 73.0479')).textDirection,
        TextDirection.ltr,
      );
      expect(tester.takeException(), isNull);
    });
  });
}
