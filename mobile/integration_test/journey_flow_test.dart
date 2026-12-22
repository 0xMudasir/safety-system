import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path_provider/path_provider.dart';
import 'package:safetysystem/app.dart';
import 'package:safetysystem/core/constants.dart';
import 'package:safetysystem/core/database/encrypted_database.dart';
import 'package:safetysystem/core/domain/enums.dart';
import 'package:safetysystem/core/geo/geo_point.dart';
import 'package:safetysystem/core/platform/location_source.dart';
import 'package:safetysystem/core/time/clock.dart';
import 'package:safetysystem/core/widgets/app_navigation_bar.dart';
import 'package:safetysystem/features/emergency/domain/emergency_state.dart';
import 'package:safetysystem/features/emergency/presentation/emergency_active_screen.dart';
import 'package:safetysystem/features/emergency/presentation/emergency_controller.dart';
import 'package:safetysystem/features/emergency/presentation/safety_check_screen.dart';
import 'package:safetysystem/features/home/presentation/home_screen.dart';
import 'package:safetysystem/features/home/presentation/sos_button.dart';
import 'package:safetysystem/features/journey/domain/destination.dart';
import 'package:safetysystem/features/journey/journey_providers.dart';
import 'package:safetysystem/features/journey/presentation/active_journey_screen.dart';
import 'package:safetysystem/features/journey/presentation/journey_progress_controller.dart';

import '../test/support/account_app.dart';
import '../test/support/account_harness.dart';
import '../test/support/fake_account_backend.dart';
import '../test/support/fake_database_key_store.dart';
import '../test/support/fake_place_search.dart';
import '../test/support/journey_traces.dart';
import 'support/simulated_drive.dart';

// M1 and M3 on an Android phone, in real time: the app's own screens,
// services, timers and SQLCipher database, with fakes only for Firebase, the
// backend, Mapbox and the GPS (a recorded drive, DEP-7). The timings it
// measures go to the driver's report (J6):
// flutter drive --driver=test_driver/integration_test.dart
//   --target=integration_test/journey_flow_test.dart

const _airUniversity = Destination(
  name: 'Air University',
  address: 'Islamabad Capital Territory, Pakistan',
  latitude: 33.7138,
  longitude: 73.0247,
);

/// The reading of `offRouteTrace` that confirms the deviation: its third in
/// a row beyond 100 m (`AppConstants.deviationConfirmationReadings`).
const _confirmingReading = 7;

/// How many times the SOS button is held (PER-1: at least 95 % in time).
const _activations = 20;
const _onTimeShare = 0.95;

/// PER-1, USE-2, PER-2 and PER-3 (SRS 5.1).
const _emergencyStateLimit = Duration(seconds: 2);
const _emergencyShownLimit = Duration(seconds: 3);
const _locationIntervalLimit = Duration(seconds: 30);
const _evaluationLimit = Duration(seconds: 2);

/// The user's time to answer a safety check, from their profile (FR-6).
final _answerTime = Duration(
  seconds: testPreferences.safetyCheckTimeoutSeconds,
);

/// How late after [_answerTime] the check may escalate.
const _escalationSlack = Duration(seconds: 2);

const _longWait = Duration(minutes: 3);
const _step = Duration(milliseconds: 50);
const _keyboardWait = Duration(seconds: 5);

/// Pumps frames until [finder] finds something; fails after [timeout]. With
/// no [step], each pump is one frame.
Future<void> _pumpUntil(
  WidgetTester tester,
  Finder finder, {
  Duration timeout = const Duration(seconds: 10),
  Duration? step = _step,
}) async {
  final waited = Stopwatch()..start();
  while (finder.evaluate().isEmpty) {
    if (waited.elapsed > timeout) {
      fail('Nothing found by $finder within $timeout');
    }
    await tester.pump(step);
  }
}

/// Closes the phone's keyboard and waits until it is gone, so the screen
/// stops moving before the next tap.
Future<void> _closeKeyboard(WidgetTester tester) async {
  FocusManager.instance.primaryFocus?.unfocus();
  final waited = Stopwatch()..start();
  while (tester.view.viewInsets.bottom > 0) {
    if (waited.elapsed > _keyboardWait) {
      fail('The keyboard was still open after $_keyboardWait');
    }
    await tester.pump(_step);
  }
}

/// The harness over a new SQLCipher database file on the phone, the phone's
/// clock and [location], removed after the test.
Future<AccountHarness> _harnessOnPhone({LocationSource? location}) async {
  final folder = await (await getTemporaryDirectory()).createTemp('pingo_j6');
  final database = await openEncryptedDatabase(
    file: File.fromUri(folder.uri.resolve(AppConstants.databaseFileName)),
    keyStore: FakeDatabaseKeyStore(),
  );
  final harness = AccountHarness(
    database: database,
    clock: const SystemClock(),
    location: location,
  );
  addTearDown(() async {
    await harness.close();
    await folder.delete(recursive: true);
  });
  return harness;
}

/// A signed-in user who finished onboarding on this phone; the app starts
/// on Home, as `bootstrap.dart` starts it.
Future<AccountApp> _startSignedIn(
  WidgetTester tester,
  AccountHarness harness, {
  List<Override> overrides = const [],
}) async {
  final user = harness.auth.addAccount(
    email: testEmail,
    password: testPassword,
  );
  harness.backend.addProfile(user);
  await harness.confirmOnboardingHere(user.id);
  await harness.service.signIn(email: testEmail, password: testPassword);
  final app = AccountApp(tester, harness, overrides: overrides);
  await app.start();
  await app.restore();
  return app;
}

ProviderContainer _containerOf(WidgetTester tester) =>
    ProviderScope.containerOf(tester.element(find.byType(PingoApp)));

double _milliseconds(Duration time) =>
    time.inMicroseconds / Duration.microsecondsPerMillisecond;

double _seconds(Duration time) =>
    time.inMicroseconds / Duration.microsecondsPerSecond;

void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  final measured = <String, Object>{};
  binding.reportData = measured;

  testWidgets(
    'UC-05 UC-06 UC-07 FR-6 FR-16 FR-19 PER-2 PER-3 DEP-7 a journey that '
    'leaves its route asks if the user is safe, and with no answer the '
    'emergency starts',
    (tester) async {
      final time = Stopwatch()..start();
      final drive = SimulatedDrive(
        offRouteTrace,
        interval: AppConstants.journeyLocationInterval,
        time: time,
      );
      final harness = await _harnessOnPhone(location: drive);
      final app = await _startSignedIn(
        tester,
        harness,
        overrides: [
          placeSearchProvider.overrideWithValue(
            FakePlaceSearch()..places = const [_airUniversity],
          ),
        ],
      );
      final container = _containerOf(tester);
      final shownPlaces = <({GeoPoint place, Duration at})>[];
      final progress = container.listen(journeyProgressProvider, (_, next) {
        if (next?.place case final place?) {
          shownPlaces.add((place: place, at: time.elapsed));
        }
      });
      final states = <({EmergencyState state, Duration at})>[];
      final emergency = container.listen(
        emergencyProvider,
        (_, next) => states.add((state: next, at: time.elapsed)),
      );
      addTearDown(progress.close);
      addTearDown(emergency.close);

      // SCR-10: the destination, its route, then Start monitoring.
      await app.openTab(AppTab.journey);
      await tester.enterText(find.byType(TextField), _airUniversity.name);
      await _pumpUntil(tester, find.text(_airUniversity.address));
      await _closeKeyboard(tester);
      await tester.tap(find.text(_airUniversity.address));
      await _pumpUntil(tester, find.text('12.4 km'));
      await _closeKeyboard(tester);
      final startMonitoring = find.text(app.l10n.startMonitoring);
      await tester.ensureVisible(startMonitoring);
      await tester.pump(_step);
      drive.start();
      await tester.tap(startMonitoring);
      await _pumpUntil(tester, find.byType(ActiveJourneyScreen));

      // The car leaves the route; SCR-12 asks, and no one answers.
      await _pumpUntil(
        tester,
        find.byType(SafetyCheckScreen),
        timeout: _longWait,
      );
      expect(find.text(app.l10n.safetyCheckRouteDeviation), findsOneWidget);
      await _pumpUntil(
        tester,
        find.byType(EmergencyActiveScreen),
        timeout: _longWait,
      );

      final checkAt = states
          .firstWhere((entry) => entry.state is SafetyCheckPending)
          .at;
      final confirming = drive.answers.lastWhere(
        (answer) => answer.at <= checkAt,
      );
      expect(confirming.place, offRouteTrace[_confirmingReading]);
      final check = harness.safetyCheckSync.riskEvents.last;
      expect(check.reason, RiskEventReason.routeDeviation);
      expect(check.outcome, SafetyCheckOutcome.noResponse);
      final incident = harness.incidentSync.incidents.single;
      expect(incident.trigger, IncidentTrigger.safetyCheck);
      // FR-6: the user's time runs from the check's start, on the phone's
      // clock, to the emergency's start.
      final escalation = incident.startedAt.difference(check.occurredAt);
      expect(
        escalation,
        allOf(
          greaterThanOrEqualTo(_answerTime),
          lessThanOrEqualTo(_answerTime + _escalationSlack),
        ),
      );

      // PER-2: the trail kept on the phone.
      final trail = await harness.database
          .select(harness.database.journeyLocations)
          .get();
      trail.sort(
        (first, second) => first.recordedAt.compareTo(second.recordedAt),
      );
      final intervals = [
        for (var index = 1; index < trail.length; index++)
          trail[index].recordedAt.difference(trail[index - 1].recordedAt),
      ];
      expect(trail.length, greaterThan(_confirmingReading));
      expect(
        intervals,
        everyElement(lessThanOrEqualTo(_locationIntervalLimit)),
      );

      // PER-3: from each reading to its place checked and shown, until the
      // check (after it, the emergency reads the location too).
      final evaluations = [
        for (final shown in shownPlaces.where((shown) => shown.at <= checkAt))
          shown.at -
              drive.answers
                  .lastWhere(
                    (answer) =>
                        answer.place == shown.place && answer.at <= shown.at,
                  )
                  .at,
      ];
      final deviationToCheck = checkAt - confirming.at;
      expect(evaluations, hasLength(greaterThan(_confirmingReading)));
      expect(evaluations, everyElement(lessThanOrEqualTo(_evaluationLimit)));
      expect(deviationToCheck, lessThanOrEqualTo(_evaluationLimit));

      measured['journeyToEmergency'] = {
        'readingsKept': trail.length,
        'locationIntervalsSeconds': intervals.map(_seconds).toList(),
        'evaluationMilliseconds': evaluations.map(_milliseconds).toList(),
        'deviationReading': _confirmingReading + 1,
        'deviationToCheckMilliseconds': _milliseconds(deviationToCheck),
        'checkToEmergencySeconds': _seconds(escalation),
      };
      await tester.pumpWidget(const SizedBox.shrink());
    },
    timeout: const Timeout(Duration(minutes: 8)),
  );

  testWidgets(
    'FR-1 PER-1 USE-2 the SOS button held for 2 seconds enters the emergency '
    'state within 2 seconds and shows it within 3, over $_activations '
    'activations',
    (tester) async {
      final time = Stopwatch()..start();
      final harness = await _harnessOnPhone();
      await _startSignedIn(tester, harness);
      final container = _containerOf(tester);
      Duration? activeAt;
      final emergency = container.listen(emergencyProvider, (_, next) {
        if (next is EmergencyActive) {
          activeAt ??= time.elapsed;
        }
      });
      addTearDown(emergency.close);

      final toState = <Duration>[];
      final toScreen = <Duration>[];
      for (var activation = 0; activation < _activations; activation++) {
        activeAt = null;
        final pressedAt = time.elapsed;
        final gesture = await tester.startGesture(
          tester.getCenter(find.byType(SosButton)),
        );
        await _pumpUntil(
          tester,
          find.byType(EmergencyActiveScreen),
          step: null,
        );
        final shownAt = time.elapsed;
        await gesture.up();
        // Timed from the end of the hold: the 2 seconds are the user's.
        final heldUntil = pressedAt + AppConstants.sosHoldDuration;
        toState.add(activeAt! - heldUntil);
        toScreen.add(shownAt - heldUntil);

        await container.read(emergencyProvider.notifier).endEmergency();
        await _pumpUntil(tester, find.byType(HomeScreen));
      }

      final inTime = toState.where(
        (latency) => latency <= _emergencyStateLimit,
      );
      expect(inTime.length, greaterThanOrEqualTo(_activations * _onTimeShare));
      expect(toScreen, everyElement(lessThanOrEqualTo(_emergencyShownLimit)));
      // Each emergency is queued at its start, then with its end.
      expect({
        for (final incident in harness.incidentSync.incidents) incident.id,
      }, hasLength(_activations));

      measured['sosActivations'] = {
        'activations': _activations,
        'toEmergencyStateMilliseconds': toState.map(_milliseconds).toList(),
        'toScreenMilliseconds': toScreen.map(_milliseconds).toList(),
      };
      await tester.pumpWidget(const SizedBox.shrink());
    },
    timeout: const Timeout(Duration(minutes: 5)),
  );
}
