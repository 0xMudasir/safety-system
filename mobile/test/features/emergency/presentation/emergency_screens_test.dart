import 'package:flutter/gestures.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:flutter_tabler_icons/flutter_tabler_icons.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:safetysystem/core/constants.dart';
import 'package:safetysystem/core/database/app_database.dart';
import 'package:safetysystem/core/di/core_providers.dart';
import 'package:safetysystem/core/domain/enums.dart';
import 'package:safetysystem/core/l10n/app_language.dart';
import 'package:safetysystem/core/platform/location_source.dart';
import 'package:safetysystem/core/platform/map_view.dart';
import 'package:safetysystem/core/theme/app_dimensions.dart';
import 'package:safetysystem/core/widgets/app_header.dart';
import 'package:safetysystem/core/widgets/app_map.dart';
import 'package:safetysystem/core/widgets/app_navigation_bar.dart';
import 'package:safetysystem/core/widgets/status_chip.dart';
import 'package:safetysystem/features/emergency/domain/emergency_state.dart';
import 'package:safetysystem/features/emergency/domain/incident.dart';
import 'package:safetysystem/features/emergency/presentation/emergency_active_screen.dart';
import 'package:safetysystem/features/emergency/presentation/end_emergency_dialog.dart';
import 'package:safetysystem/features/home/presentation/home_screen.dart';
import 'package:safetysystem/features/home/presentation/sos_button.dart';

import '../../../support/account_app.dart';
import '../../../support/account_harness.dart';
import '../../../support/account_stage.dart';
import '../../../support/database_rows.dart';
import '../../../support/fake_alert_channels.dart';
import '../../../support/fake_map.dart';

/// The hold completes on the first frame after its 2 seconds.
const _oneFrame = Duration(milliseconds: 16);

/// A phone-sized screen: 360 x 780.
void _usePhoneScreen(WidgetTester tester) {
  tester.view
    ..physicalSize = const Size(1080, 2340)
    ..devicePixelRatio = 3;
  addTearDown(tester.view.reset);
}

/// A signed-in, onboarded user, on Home unless an emergency is going on. Each
/// of [contactNames] is an active contact selected for SOS sharing, with the
/// ID `contact-<index>`.
Future<AccountApp> _openApp(
  WidgetTester tester,
  AccountHarness harness, {
  AppLanguage language = AppLanguage.english,
  List<Override> overrides = const [],
  bool emergencyGoingOn = false,
  List<String> contactNames = const [],
}) async {
  final user = harness.auth.addAccount(
    email: testEmail,
    password: testPassword,
  );
  harness.backend.addProfile(user);
  await harness.confirmOnboardingHere(user.id);
  await harness.service.signIn(email: testEmail, password: testPassword);
  for (final (index, name) in contactNames.indexed) {
    await harness.database
        .into(harness.database.trustedContacts)
        .insert(
          aContact(
            id: 'contact-$index',
            ownerUserId: user.id,
            name: name,
            phoneNumber: '+92300111111$index',
            invitedAt: testTime.add(Duration(minutes: index)),
          ),
        );
  }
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

/// Records the alert to `contact-<contactIndex>` for the emergency going on.
Future<void> _alert(
  AccountHarness harness, {
  required int contactIndex,
  required AlertChannel channel,
  required AlertStatus status,
}) async {
  final incident = (await _incidents(harness)).single;
  await harness.database
      .into(harness.database.emergencyAlerts)
      .insert(
        anAlert(
          id: 'alert-$contactIndex',
          incidentId: incident.id,
          trustedContactId: 'contact-$contactIndex',
          channel: channel,
          status: status,
        ),
      );
}

/// The phone has neither internet nor SMS, so the alerts wait (BR-5).
void _noChannel(AccountHarness harness) {
  harness.connectivity.disconnect();
  harness.smsAlerts.available = false;
}

/// Lets the first retry of the alerts run (FR-25, A5.8).
Future<void> _waitForFirstRetry(WidgetTester tester) async {
  await tester.pump(AppConstants.firstRetryWait);
  await tester.pumpAndSettle();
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

  group('Discreet SOS on SCR-09 Home (FR-3, UC-02 2a)', () {
    /// The greeting, with the user's name.
    final greeting = find.text('Ayesha Khan');

    Future<AccountApp> openHome(WidgetTester tester) => _openApp(
      tester,
      harness,
      overrides: [clockProvider.overrideWithValue(harness.clock)],
    );

    /// Taps the greeting [times] times, [apart] from each other.
    Future<void> tapGreeting(
      WidgetTester tester,
      int times, {
      Duration apart = Duration.zero,
    }) async {
      for (var tap = 0; tap < times; tap++) {
        await tester.tap(greeting);
        await tester.pump();
        harness.clock.advance(apart);
      }
      await tester.pumpAndSettle();
    }

    Future<List<IncidentRow>> allIncidents() =>
        harness.database.select(harness.database.incidents).get();

    testWidgets('FR-3 UC-02 2a a quick triple tap on the greeting starts the '
        'emergency, and Home stays as it is', (tester) async {
      _usePhoneScreen(tester);
      final app = await openHome(tester);

      await tapGreeting(tester, AppConstants.discreetSosTaps);

      expect(find.byType(HomeScreen), findsOneWidget);
      expect(find.byType(EmergencyActiveScreen), findsNothing);
      final incident = (await _incidents(harness)).single;
      expect(incident.trigger, IncidentTrigger.discreet);
      expect(harness.incidentSync.incidents, [incident]);
      expect(harness.communicator.started, [incident]);

      await app.openTab(AppTab.journey);
      expect(
        tester.widget<AppNavigationBar>(find.byType(AppNavigationBar)).selected,
        AppTab.journey,
      );
    });

    testWidgets('UI-7 FR-3 a tap anywhere on the greeting counts, also beside '
        'the words', (tester) async {
      // Wide enough for the words to leave room beside them, as the test
      // font draws every letter as wide as it is tall.
      tester.view
        ..physicalSize = const Size(2400, 2340)
        ..devicePixelRatio = 3;
      addTearDown(tester.view.reset);
      await openHome(tester);
      final welcome = find.ancestor(
        of: greeting,
        matching: find.byType(GestureDetector),
      );
      final area = tester.getRect(welcome);
      final besideTheWords = Offset(area.right - 2, area.top + 2);
      final words = find.descendant(of: welcome, matching: find.byType(Text));
      for (final element in words.evaluate()) {
        expect(
          tester
              .getRect(find.byWidget(element.widget))
              .contains(besideTheWords),
          isFalse,
        );
      }

      for (var tap = 0; tap < AppConstants.discreetSosTaps; tap++) {
        await tester.tapAt(besideTheWords);
        await tester.pump();
      }
      await tester.pumpAndSettle();

      expect((await allIncidents()).single.trigger, IncidentTrigger.discreet);
    });

    testWidgets('FR-3 two taps, or three slow ones, start nothing', (
      tester,
    ) async {
      _usePhoneScreen(tester);
      await openHome(tester);

      await tapGreeting(tester, AppConstants.discreetSosTaps - 1);
      harness.clock.advance(AppConstants.discreetSosWindow * 2);
      await tapGreeting(
        tester,
        AppConstants.discreetSosTaps,
        apart:
            AppConstants.discreetSosWindow ~/ 2 +
            const Duration(milliseconds: 1),
      );

      expect(find.byType(HomeScreen), findsOneWidget);
      expect(await allIncidents(), isEmpty);
    });

    testWidgets('FR-3 SCR-13 shows once the user comes back to the app', (
      tester,
    ) async {
      _usePhoneScreen(tester);
      final app = await openHome(tester);
      await tapGreeting(tester, AppConstants.discreetSosTaps);

      await app.resume();

      expect(find.byType(EmergencyActiveScreen), findsOneWidget);
      expect(find.byType(HomeScreen), findsNothing);
    });

    testWidgets('FR-1 FR-3 holding SOS shows SCR-13 and starts no other '
        'emergency', (tester) async {
      _usePhoneScreen(tester);
      await openHome(tester);
      await tapGreeting(tester, AppConstants.discreetSosTaps);

      final finger = await _holdSos(
        tester,
        AppConstants.sosHoldDuration + _oneFrame,
      );
      await finger.up();
      await tester.pumpAndSettle();

      expect(find.byType(EmergencyActiveScreen), findsOneWidget);
      expect((await allIncidents()).single.trigger, IncidentTrigger.discreet);
    });

    testWidgets('UI-7 FR-3 a screen reader does not offer the greeting as a '
        'control', (tester) async {
      _usePhoneScreen(tester);
      final semantics = tester.ensureSemantics();
      await openHome(tester);

      final data = tester.getSemantics(greeting).getSemanticsData();

      expect(data.hasAction(SemanticsAction.tap), isFalse);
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
      final header = tester.widget<AppHeader>(find.byType(AppHeader));
      expect(header.onBack, isNull);
      expect(header.emergencyDot, isTrue);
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

  group('SCR-13 contacts, alerts and location (FR-24, FR-27, FR-36)', () {
    testWidgets('FR-24 FR-27 SCR-13 shows who sees the location and each '
        "contact's alert, and follows the alerts as they change", (
      tester,
    ) async {
      _usePhoneScreen(tester);
      final app = await _openApp(
        tester,
        harness,
        emergencyGoingOn: true,
        contactNames: ['Ali', 'Hina'],
      );
      final l10n = app.l10n;

      expect(find.text(l10n.emergencyLocationSharing), findsOneWidget);
      expect(
        find.text(l10n.emergencyLocationWith('Ali and Hina')),
        findsOneWidget,
      );
      expect(find.text(l10n.emergencyAlertsTitle), findsOneWidget);
      expect(find.text(l10n.emergencyAlertNotSent), findsNWidgets(2));
      expect(find.text(l10n.alertPending), findsNWidgets(2));

      await _alert(
        harness,
        contactIndex: 0,
        channel: AlertChannel.push,
        status: AlertStatus.successful,
      );
      await _alert(
        harness,
        contactIndex: 1,
        channel: AlertChannel.sms,
        status: AlertStatus.successful,
      );
      await tester.pumpAndSettle();

      expect(find.text(l10n.emergencyAlertPush), findsOneWidget);
      expect(find.text(l10n.alertDelivered), findsOneWidget);
      expect(find.text(l10n.emergencyAlertSms), findsOneWidget);
      expect(find.text(l10n.alertSent), findsOneWidget);
      expect(find.text(l10n.alertPending), findsNothing);
    });

    testWidgets('FR-27 with room beside the name, the status sits at the end '
        "of the contact's row", (tester) async {
      // The test font draws every letter as a square, so it needs more room
      // than a phone's font for the same texts.
      tester.view
        ..physicalSize = const Size(2400, 2340)
        ..devicePixelRatio = 3;
      addTearDown(tester.view.reset);
      final app = await _openApp(
        tester,
        harness,
        emergencyGoingOn: true,
        contactNames: ['Ali'],
      );

      final name = find.text('Ali');
      final chip = find.ancestor(
        of: find.text(app.l10n.alertPending),
        matching: find.byType(StatusChip),
      );
      final row = find.ancestor(of: chip, matching: find.byType(Wrap));
      expect(tester.getRect(chip).right, tester.getRect(row).right);
      expect(tester.getRect(chip).top, lessThan(tester.getRect(name).bottom));
    });

    testWidgets('FR-27 an alert being sent again, or that failed, says so', (
      tester,
    ) async {
      _usePhoneScreen(tester);
      final app = await _openApp(
        tester,
        harness,
        emergencyGoingOn: true,
        contactNames: ['Ali', 'Hina'],
      );
      await _alert(
        harness,
        contactIndex: 0,
        channel: AlertChannel.push,
        status: AlertStatus.retrying,
      );
      await _alert(
        harness,
        contactIndex: 1,
        channel: AlertChannel.sms,
        status: AlertStatus.failed,
      );
      await tester.pumpAndSettle();

      expect(find.text(app.l10n.alertRetrying), findsOneWidget);
      expect(find.text(app.l10n.alertFailed), findsOneWidget);
    });

    testWidgets('FR-24 FR-36 the location card shows the location on a map '
        'and says when it was taken, or that it is unavailable, without a '
        'map', (tester) async {
      _usePhoneScreen(tester);
      final app = await _openApp(
        tester,
        harness,
        emergencyGoingOn: true,
        contactNames: ['Ali'],
      );
      final incident = (await _incidents(harness)).single;
      expect(find.text(app.l10n.emergencyLocationFinding), findsOneWidget);
      expect(find.byType(FakeMap), findsNothing);

      final takenAt = harness.clock.now();
      await harness.incidents.saveLocation(
        LocationEvidence(
          id: 'evidence-1',
          incidentId: incident.id,
          fix: LocationFix(
            latitude: 33.6844,
            longitude: 73.0479,
            accuracyMeters: 5,
            recordedAt: takenAt,
          ),
          recordedAt: takenAt,
        ),
      );
      await tester.pumpAndSettle();
      final time = const DefaultMaterialLocalizations().formatTimeOfDay(
        TimeOfDay.fromDateTime(takenAt.toLocal()),
      );
      expect(
        find.text(app.l10n.emergencyLocationUpdated(time)),
        findsOneWidget,
      );
      expect(
        shownMap(tester),
        const MapScene([
          MapMarker(
            MapMarkerKind.sharedLocation,
            latitude: 33.6844,
            longitude: 73.0479,
          ),
        ]),
      );
      final map = tester.widget<AppMap>(find.byType(AppMap));
      expect(map.height, AppSizes.cardMapHeight);
      expect(map.label, app.l10n.sharedLocationMapLabel);

      await harness.incidents.saveLocation(
        LocationEvidence(
          id: 'evidence-2',
          incidentId: incident.id,
          fix: null,
          recordedAt: takenAt.add(const Duration(minutes: 1)),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text(app.l10n.emergencyLocationUnavailable), findsOneWidget);
      expect(find.byType(FakeMap), findsNothing);
    });

    testWidgets('FR-25 USE-6 while a contact waits for a retry, a note above '
        'the alerts says PINGO keeps trying and what the user can do, until '
        'the retry reaches them', (tester) async {
      _usePhoneScreen(tester);
      _noChannel(harness);
      final app = await _openApp(
        tester,
        harness,
        emergencyGoingOn: true,
        contactNames: ['Ali'],
      );
      final note = find.text(app.l10n.emergencyAlertsWaiting);
      expect(note, findsNothing);

      await _waitForFirstRetry(tester);
      expect(note, findsOneWidget);
      expect(
        tester.getRect(note).bottom,
        lessThan(tester.getRect(find.text(app.l10n.emergencyAlertsTitle)).top),
      );

      harness.pushAlerts.results = [pushedTo('contact-0')];
      harness.connectivity.connect();
      await tester.pumpAndSettle();
      expect(note, findsNothing);
      expect(find.text(app.l10n.alertDelivered), findsOneWidget);
    });

    testWidgets('FR-25 with every contact reached, no note shows', (
      tester,
    ) async {
      _usePhoneScreen(tester);
      final app = await _openApp(
        tester,
        harness,
        emergencyGoingOn: true,
        contactNames: ['Ali'],
      );
      await _alert(
        harness,
        contactIndex: 0,
        channel: AlertChannel.push,
        status: AlertStatus.successful,
      );

      await _waitForFirstRetry(tester);

      expect(find.text(app.l10n.emergencyAlertsWaiting), findsNothing);
      expect(harness.pushAlerts.attempts, isEmpty);
    });

    testWidgets('FR-1 UC-02 E1 with no contact getting the alerts, SCR-13 says '
        'what is missing and how to fix it', (tester) async {
      _usePhoneScreen(tester);
      final app = await _openApp(tester, harness, emergencyGoingOn: true);

      expect(find.text(app.l10n.emergencyNoContacts), findsOneWidget);
      expect(find.text(app.l10n.emergencyLocationOwn), findsOneWidget);
      expect(find.text(app.l10n.emergencyAlertsTitle), findsNothing);
      expect(find.text(app.l10n.imSafe), findsOneWidget);
    });
  });

  group('Ending with "I\'m safe" (FR-1, UC-02 7b, SCR-15)', () {
    testWidgets('FR-1 "I\'m safe" asks to confirm, and Cancel keeps the '
        'emergency going', (tester) async {
      _usePhoneScreen(tester);
      final app = await _openApp(
        tester,
        harness,
        emergencyGoingOn: true,
        contactNames: ['Ali'],
      );

      await app.tapButton(app.l10n.imSafe);
      expect(find.byType(EndEmergencyDialog), findsOneWidget);
      expect(find.text(app.l10n.endEmergencyTitle), findsOneWidget);
      expect(find.text(app.l10n.endEmergencyMessage), findsOneWidget);

      await app.tapButton(app.l10n.cancel);

      expect(find.byType(EndEmergencyDialog), findsNothing);
      expect(find.byType(EmergencyActiveScreen), findsOneWidget);
      expect(await _incidents(harness), hasLength(1));
      expect(
        harness.incidentSync.incidents.where((i) => i.endedAt != null),
        isEmpty,
      );
    });

    testWidgets('FR-1 confirming ends the emergency: the end time is recorded '
        'and queued, and Home shows', (tester) async {
      _usePhoneScreen(tester);
      final app = await _openApp(
        tester,
        harness,
        emergencyGoingOn: true,
        contactNames: ['Ali'],
      );

      await app.tapButton(app.l10n.imSafe);
      await app.tapButton(app.l10n.endEmergencyConfirm);

      expect(find.byType(HomeScreen), findsOneWidget);
      expect(find.byType(EmergencyActiveScreen), findsNothing);
      expect(await _incidents(harness), isEmpty);
      expect(harness.incidentSync.incidents.last.endedAt, harness.clock.now());
      expect(harness.sms.sent, isEmpty);
    });

    testWidgets('FR-1 BR-5 ending offline tells each contact by SMS, in the '
        "user's language", (tester) async {
      _usePhoneScreen(tester);
      final app = await _openApp(
        tester,
        harness,
        emergencyGoingOn: true,
        contactNames: ['Ali', 'Hina'],
      );
      harness.connectivity.disconnect();
      await tester.pumpAndSettle();

      await app.tapButton(app.l10n.imSafe);
      await app.tapButton(app.l10n.endEmergencyConfirm);

      final text = app.l10n.userSafeSms('Ayesha Khan');
      expect(harness.sms.sent, [
        (phoneNumber: '+923001111110', text: text),
        (phoneNumber: '+923001111111', text: text),
      ]);
    });

    testWidgets('FR-1 with no contact getting the alerts, SCR-15 says no one '
        'will be told', (tester) async {
      _usePhoneScreen(tester);
      final app = await _openApp(tester, harness, emergencyGoingOn: true);

      await app.tapButton(app.l10n.imSafe);

      expect(find.text(app.l10n.endEmergencyNoContacts), findsOneWidget);
    });
  });

  group('SCR-13 accessibility (UI-3, UI-6, UI-7)', () {
    testWidgets('UI-7 SCR-13 meets the tap target, label and contrast '
        'guidelines', (tester) async {
      _usePhoneScreen(tester);
      final semantics = tester.ensureSemantics();
      await _openApp(
        tester,
        harness,
        emergencyGoingOn: true,
        contactNames: ['Ali', 'Hina'],
      );
      await _alert(
        harness,
        contactIndex: 0,
        channel: AlertChannel.push,
        status: AlertStatus.successful,
      );
      await tester.pumpAndSettle();

      await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
      await expectLater(tester, meetsGuideline(iOSTapTargetGuideline));
      await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
      await expectLater(tester, meetsGuideline(textContrastGuideline));
      semantics.dispose();
    });

    testWidgets('UI-7 SCR-15 meets the tap target, label and contrast '
        'guidelines', (tester) async {
      _usePhoneScreen(tester);
      final semantics = tester.ensureSemantics();
      final app = await _openApp(
        tester,
        harness,
        emergencyGoingOn: true,
        contactNames: ['Ali'],
      );

      await app.tapButton(app.l10n.imSafe);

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

      final app = await _openApp(
        tester,
        harness,
        emergencyGoingOn: true,
        contactNames: ['Ali', 'Hina'],
      );
      await _alert(
        harness,
        contactIndex: 0,
        channel: AlertChannel.push,
        status: AlertStatus.retrying,
      );
      await tester.pumpAndSettle();

      expect(find.byType(EmergencyActiveScreen), findsOneWidget);
      expect(tester.takeException(), isNull);
      expect(
        tester
            .getRect(
              find.ancestor(
                of: find.text(app.l10n.alertRetrying),
                matching: find.byType(StatusChip),
              ),
            )
            .top,
        greaterThanOrEqualTo(tester.getRect(find.text('Ali')).bottom),
      );
      await app.tapButton(app.l10n.imSafe);
      expect(find.byType(EndEmergencyDialog), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('UI-3 UI-6 UI-7 the note while a contact waits fits at twice '
        'the text size, in Urdu, and meets the contrast guideline', (
      tester,
    ) async {
      tester.view
        ..physicalSize = const Size(720, 1280)
        ..devicePixelRatio = 2;
      addTearDown(tester.view.reset);
      tester.platformDispatcher.textScaleFactorTestValue = 2;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      final semantics = tester.ensureSemantics();
      _noChannel(harness);
      final app = await _openApp(
        tester,
        harness,
        language: AppLanguage.urdu,
        emergencyGoingOn: true,
        contactNames: ['Ali', 'Hina'],
      );

      await _waitForFirstRetry(tester);
      final note = find.text(app.l10n.emergencyAlertsWaiting);
      await tester.dragUntilVisible(
        note,
        find.byType(Scrollable).first,
        const Offset(0, -100),
      );

      expect(note, findsOneWidget);
      expect(tester.takeException(), isNull);
      await expectLater(tester, meetsGuideline(textContrastGuideline));
      semantics.dispose();
    });

    testWidgets('UI-6 SCR-13 works in Urdu, right to left', (tester) async {
      _usePhoneScreen(tester);
      await _openApp(
        tester,
        harness,
        language: AppLanguage.urdu,
        emergencyGoingOn: true,
        contactNames: ['Ali', 'Hina', 'Sara'],
      );

      final screen = tester.element(find.byType(EmergencyActiveScreen));
      expect(Directionality.of(screen), TextDirection.rtl);
      expect(tester.takeException(), isNull);
    });
  });
}
