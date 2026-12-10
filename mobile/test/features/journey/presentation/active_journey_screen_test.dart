import 'dart:async';

import 'package:flutter/gestures.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:safetysystem/core/constants.dart';
import 'package:safetysystem/core/database/app_database.dart';
import 'package:safetysystem/core/di/core_providers.dart';
import 'package:safetysystem/core/domain/enums.dart';
import 'package:safetysystem/core/formatting/clock_time.dart';
import 'package:safetysystem/core/geo/geo_point.dart';
import 'package:safetysystem/core/l10n/app_language.dart';
import 'package:safetysystem/core/platform/location_source.dart';
import 'package:safetysystem/core/platform/map_view.dart';
import 'package:safetysystem/core/platform/phone_access.dart';
import 'package:safetysystem/core/widgets/app_header.dart';
import 'package:safetysystem/core/widgets/app_map.dart';
import 'package:safetysystem/core/widgets/app_navigation_bar.dart';
import 'package:safetysystem/core/widgets/banners.dart';
import 'package:safetysystem/features/emergency/presentation/emergency_active_screen.dart';
import 'package:safetysystem/features/emergency/presentation/safety_check_screen.dart';
import 'package:safetysystem/features/home/presentation/home_screen.dart';
import 'package:safetysystem/features/home/presentation/journey_card.dart';
import 'package:safetysystem/features/home/presentation/sos_button.dart';
import 'package:safetysystem/features/journey/data/journey_store.dart';
import 'package:safetysystem/features/journey/domain/destination.dart';
import 'package:safetysystem/features/journey/domain/journey.dart';
import 'package:safetysystem/features/journey/domain/journey_overview.dart';
import 'package:safetysystem/features/journey/domain/journey_point.dart';
import 'package:safetysystem/features/journey/domain/journey_service.dart';
import 'package:safetysystem/features/journey/domain/journey_sources.dart';
import 'package:safetysystem/features/journey/domain/journey_summary.dart';
import 'package:safetysystem/features/journey/domain/monitored_journey.dart';
import 'package:safetysystem/features/journey/journey_providers.dart';
import 'package:safetysystem/features/journey/presentation/active_journey_controller.dart';
import 'package:safetysystem/features/journey/presentation/active_journey_screen.dart';
import 'package:safetysystem/features/journey/presentation/end_journey_dialog.dart';
import 'package:safetysystem/features/journey/presentation/journey_progress_controller.dart';
import 'package:safetysystem/features/journey/presentation/start_journey_screen.dart';

import '../../../support/account_app.dart';
import '../../../support/account_harness.dart';
import '../../../support/fake_map.dart';
import '../../../support/fake_route_source.dart';

const _airUniversity = Destination(
  name: 'Air University',
  address: 'Islamabad Capital Territory, Pakistan',
  latitude: 33.7138,
  longitude: 73.0247,
);

/// 250 m east of the route's first stretch.
const _offRoute = (latitude: 33.69035, longitude: 73.0506);

/// The hold completes on the first frame after its 2 seconds.
const _oneFrame = Duration(milliseconds: 16);

/// A phone-sized screen: 360 x 780.
void _usePhoneScreen(WidgetTester tester) {
  tester.view
    ..physicalSize = const Size(1080, 2340)
    ..devicePixelRatio = 3;
  addTearDown(tester.view.reset);
}

/// A signed-in, onboarded user on the Journey tab, with a journey to Air
/// University going on unless [journeyGoingOn] is false. The phone finds the
/// user at the route's start.
Future<AccountApp> _openJourney(
  WidgetTester tester,
  AccountHarness harness, {
  AppLanguage language = AppLanguage.english,
  List<Override> overrides = const [],
  bool journeyGoingOn = true,
}) async {
  final user = harness.auth.addAccount(
    email: testEmail,
    password: testPassword,
  );
  harness.backend.addProfile(user);
  await harness.confirmOnboardingHere(user.id);
  await harness.service.signIn(email: testEmail, password: testPassword);
  if (journeyGoingOn) {
    await JourneyStore(harness.database).save(
      user.id,
      Journey(
        id: 'journey-1',
        destination: _airUniversity,
        route: testRoute,
        startedAt: harness.clock.now(),
        expectedArrivalAt: harness.clock.now().add(testRoute.travelTime),
      ),
    );
  }
  final app = AccountApp(
    tester,
    harness,
    language: language,
    overrides: [clockProvider.overrideWithValue(harness.clock), ...overrides],
  );
  await app.start();
  await app.restore();
  await app.openTab(AppTab.journey);
  return app;
}

Finder _title(String title) =>
    find.descendant(of: find.byType(AppHeader), matching: find.text(title));

AppTab _selectedTab(WidgetTester tester) =>
    tester.widget<AppNavigationBar>(find.byType(AppNavigationBar)).selected;

Finder _inDialog(String text) => find.descendant(
  of: find.byType(EndJourneyDialog),
  matching: find.text(text),
);

Future<JourneyRow> _journeyRow(AccountHarness harness) =>
    harness.database.select(harness.database.journeys).getSingle();

void main() {
  late AccountHarness harness;

  setUp(() => harness = AccountHarness());
  tearDown(() => harness.close());

  group('SCR-11 Active journey (FR-14 to FR-17, UC-05, UC-06)', () {
    testWidgets('FR-14 FR-17 the map shows the route, the user and the '
        'destination; under it, where to, On route, the arrival time and the '
        'distance left', (tester) async {
      _usePhoneScreen(tester);
      final app = await _openJourney(tester, harness);

      expect(find.byType(ActiveJourneyScreen), findsOneWidget);
      expect(_title(app.l10n.journeyActiveTitle), findsOneWidget);
      expect(_selectedTab(tester), AppTab.journey);
      final scene = shownMap(tester);
      expect(scene.route, testRoutePath);
      expect(scene.markers, const [
        MapMarker(MapMarkerKind.you, latitude: 33.6844, longitude: 73.0479),
        MapMarker(
          MapMarkerKind.destination,
          latitude: 33.7138,
          longitude: 73.0247,
        ),
      ]);
      expect(find.text(app.l10n.journeyToLabel), findsOneWidget);
      expect(find.text('Air University'), findsOneWidget);
      expect(find.text(app.l10n.onRoute), findsOneWidget);
      expect(find.text(app.l10n.offRoute), findsNothing);
      expect(find.text(app.l10n.distanceLeftLabel), findsOneWidget);
      expect(find.text('4.3 km'), findsOneWidget);
      final arrival = clockTimeOf(
        tester.element(find.byType(ActiveJourneyScreen)),
        harness.clock.now().add(testRoute.travelTime),
      );
      expect(find.text(arrival), findsOneWidget);
      expect(find.text(app.l10n.journeySosHint), findsOneWidget);
      expect(find.byType(OfflineBanner), findsNothing);
      expect(find.text(app.l10n.journeyLocationOff), findsNothing);
    });

    testWidgets('FR-14 D-048 the map is there from the first frame, before '
        'the journey is read; the route shows on it once it is', (
      tester,
    ) async {
      _usePhoneScreen(tester);
      final reading = Completer<JourneyOverview?>();
      await _openJourney(
        tester,
        harness,
        overrides: [
          journeyOverviewProvider.overrideWith((ref) => reading.future),
        ],
      );

      expect(find.byType(AppMap), findsOneWidget);
      expect(shownMap(tester).route, isEmpty);
      expect(find.text('Air University'), findsNothing);
      final map = tester.element(find.byType(AppMap));

      reading.complete(
        JourneyOverview(
          id: 'journey-1',
          destinationName: _airUniversity.name,
          destination: GeoPoint(
            _airUniversity.latitude,
            _airUniversity.longitude,
          ),
          path: testRoutePath,
          expectedArrivalAt: harness.clock.now().add(testRoute.travelTime),
        ),
      );
      await tester.pumpAndSettle();

      expect(shownMap(tester).route, testRoutePath);
      expect(find.text('Air University'), findsOneWidget);
      expect(tester.element(find.byType(AppMap)), same(map));
    });

    testWidgets('FR-16 FR-19 SRS 4.5 "I\'m safe" on the safety check of a '
        'user who left the route returns to Active journey, Off route', (
      tester,
    ) async {
      _usePhoneScreen(tester);
      final app = await _openJourney(tester, harness);
      harness.location.fix = LocationFix(
        latitude: _offRoute.latitude,
        longitude: _offRoute.longitude,
        accuracyMeters: 8,
        recordedAt: harness.clock.now(),
      );

      for (var reading = 0; reading < 3; reading++) {
        await tester.pump(AppConstants.journeyLocationInterval);
        await tester.pumpAndSettle();
      }
      expect(find.byType(SafetyCheckScreen), findsOneWidget);
      await app.tapButton(app.l10n.imSafe);

      expect(find.byType(ActiveJourneyScreen), findsOneWidget);
      expect(find.text(app.l10n.offRoute), findsOneWidget);
      expect(find.text(app.l10n.onRoute), findsNothing);
      expect(
        shownMap(tester).markers.first,
        MapMarker(
          MapMarkerKind.you,
          latitude: _offRoute.latitude,
          longitude: _offRoute.longitude,
        ),
      );
    });

    testWidgets('FR-17 the arrival time and the distance left follow the user '
        'along the route', (tester) async {
      _usePhoneScreen(tester);
      await _openJourney(tester, harness);
      final screen = tester.element(find.byType(ActiveJourneyScreen));
      final planned = clockTimeOf(
        screen,
        harness.clock.now().add(testRoute.travelTime),
      );
      final turn = testRoutePath[1];
      harness.location.fix = LocationFix(
        latitude: turn.latitude,
        longitude: turn.longitude,
        accuracyMeters: 8,
        recordedAt: harness.clock.now(),
      );

      await tester.pump(AppConstants.journeyLocationInterval);
      await tester.pumpAndSettle();

      final progress = ProviderScope.containerOf(screen)
          .read(journeyProgressProvider)!;
      final arrival = clockTimeOf(screen, progress.expectedArrival!);
      expect(arrival, isNot(planned));
      expect(find.text(arrival), findsOneWidget);
      expect(find.text(planned), findsNothing);
      expect(find.text('4.3 km'), findsNothing);
      expect(find.text('2.7 km'), findsOneWidget);
    });

    testWidgets('FR-42 ADR-9 offline, a strip says monitoring goes on on the '
        'phone; online again, it goes', (tester) async {
      _usePhoneScreen(tester);
      final app = await _openJourney(tester, harness);

      harness.connectivity.disconnect();
      await tester.pumpAndSettle();

      expect(
        find.widgetWithText(OfflineBanner, app.l10n.journeyOffline),
        findsOneWidget,
      );
      expect(find.byType(ActiveJourneyScreen), findsOneWidget);

      harness.connectivity.connect();
      await tester.pumpAndSettle();

      expect(find.byType(OfflineBanner), findsNothing);
    });

    testWidgets('FR-15 UC-06 E4 USE-6 location turned off during the journey: '
        'the user is told how to turn it back on, and the journey goes on', (
      tester,
    ) async {
      _usePhoneScreen(tester);
      final app = await _openJourney(tester, harness);

      harness.phone.set(RequiredAccess.location, AccessStatus.denied);
      await app.resume();

      expect(find.byType(ActiveJourneyScreen), findsOneWidget);
      expect(find.text(app.l10n.journeyLocationOff), findsOneWidget);
      await app.tapButton(app.l10n.openPhoneSettings);
      expect(harness.phone.settingsOpened, [RequiredAccess.location]);

      harness.phone.set(RequiredAccess.location, AccessStatus.granted);
      await app.resume();

      expect(find.text(app.l10n.journeyLocationOff), findsNothing);
    });

    testWidgets('FR-1 the small SOS, held for 2 seconds, starts the emergency '
        'as on Home', (tester) async {
      _usePhoneScreen(tester);
      await _openJourney(tester, harness);
      expect(
        tester.widget<SosButton>(find.byType(SosButton)).size,
        SosButtonSize.small,
      );

      final finger = await tester.startGesture(
        tester.getCenter(find.byType(SosButton)),
      );
      await tester.pump(kPressTimeout);
      await tester.pump(AppConstants.sosHoldDuration + _oneFrame);
      await finger.up();
      await tester.pumpAndSettle();

      expect(find.byType(EmergencyActiveScreen), findsOneWidget);
      final incident = await harness.incidents.active(
        harness.auth.currentUser!.id,
      );
      expect(incident?.trigger, IncidentTrigger.manual);
    });

    testWidgets('UI-6 shows the journey in Urdu, right to left', (
      tester,
    ) async {
      _usePhoneScreen(tester);
      final app = await _openJourney(
        tester,
        harness,
        language: AppLanguage.urdu,
      );

      expect(_title(app.l10n.journeyActiveTitle), findsOneWidget);
      expect(find.text(app.l10n.onRoute), findsOneWidget);
      expect(find.text(app.l10n.distanceKilometers('4.3')), findsOneWidget);
      expect(find.text(app.l10n.endJourney), findsOneWidget);
      expect(
        Directionality.of(tester.element(find.byType(ActiveJourneyScreen))),
        TextDirection.rtl,
      );
      expect(tester.takeException(), isNull);
    });

    testWidgets('UI-7 SCR-11 meets the tap target, label and contrast '
        'guidelines, offline and with location off, and its title is read as '
        'a heading', (tester) async {
      _usePhoneScreen(tester);
      final semantics = tester.ensureSemantics();
      final app = await _openJourney(tester, harness);
      harness.phone.set(RequiredAccess.location, AccessStatus.denied);
      harness.connectivity.disconnect();
      await app.resume();

      expect(
        tester.getSemantics(_title(app.l10n.journeyActiveTitle)),
        matchesSemantics(label: app.l10n.journeyActiveTitle, isHeader: true),
      );
      await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
      await expectLater(tester, meetsGuideline(iOSTapTargetGuideline));
      await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
      await expectLater(tester, meetsGuideline(textContrastGuideline));
      semantics.dispose();
    });

    testWidgets('UI-7 at twice the text size, nothing overflows', (
      tester,
    ) async {
      _usePhoneScreen(tester);
      tester.platformDispatcher.textScaleFactorTestValue = 2;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      final app = await _openJourney(tester, harness);

      harness.phone.set(RequiredAccess.location, AccessStatus.denied);
      harness.connectivity.disconnect();
      await app.resume();

      expect(tester.takeException(), isNull);
      expect(find.text(app.l10n.journeyLocationOff), findsOneWidget);
    });
  });

  group('Ending the journey on SCR-11 (FR-14, FR-20, FR-21, USE-4)', () {
    testWidgets('FR-14 USE-4 End journey, then confirming, ends it in two '
        'taps: tracking stops, its summary is queued as ended, and the user '
        'goes Home', (tester) async {
      _usePhoneScreen(tester);
      final app = await _openJourney(tester, harness);
      expect(harness.backgroundLocation.running, isTrue);

      await app.tapButton(app.l10n.endJourney);
      expect(find.byType(EndJourneyDialog), findsOneWidget);
      expect(find.text(app.l10n.endJourneyTitle), findsOneWidget);
      expect(find.text(app.l10n.endJourneyMessage), findsOneWidget);
      await tester.tap(_inDialog(app.l10n.endJourney));
      await tester.pumpAndSettle();

      expect(find.byType(HomeScreen), findsOneWidget);
      expect(find.byType(ActiveJourneyScreen), findsNothing);
      expect(find.text(app.l10n.journeyNone), findsOneWidget);
      await app.openTab(AppTab.journey);
      expect(find.byType(StartJourneyScreen), findsOneWidget);
      expect(find.text(app.l10n.endJourney), findsNothing);
      final row = await _journeyRow(harness);
      expect(row.status, JourneyStatus.ended);
      expect(row.endedAt, harness.clock.now());
      expect(harness.journeySync.journeys.last.status, JourneyStatus.ended);
      expect(harness.journeySync.journeys.last.endedAt, harness.clock.now());
      expect(harness.backgroundLocation.running, isFalse);
    });

    testWidgets('FR-14 Cancel keeps the journey going', (tester) async {
      _usePhoneScreen(tester);
      final app = await _openJourney(tester, harness);

      await app.tapButton(app.l10n.endJourney);
      await tester.tap(_inDialog(app.l10n.cancel));
      await tester.pumpAndSettle();

      expect(find.byType(EndJourneyDialog), findsNothing);
      expect(find.byType(ActiveJourneyScreen), findsOneWidget);
      expect((await _journeyRow(harness)).status, JourneyStatus.active);
      expect(harness.journeySync.journeys, hasLength(0));
    });

    testWidgets('UI-5 USE-6 an end that can\'t be kept: the user is told, and '
        'the journey goes on', (tester) async {
      _usePhoneScreen(tester);
      final local = _EndRefusingJourneys(JourneyStore(harness.database));
      final app = await _openJourney(
        tester,
        harness,
        overrides: [
          journeyServiceProvider.overrideWith(
            (ref) => JourneyService(
              auth: harness.auth,
              local: local,
              routes: harness.routes,
              location: harness.location,
              sync: harness.journeySync,
              ids: ref.watch(idGeneratorProvider),
              clock: harness.clock,
              logger: harness.logger,
            ),
          ),
        ],
      );

      await app.tapButton(app.l10n.endJourney);
      await tester.tap(_inDialog(app.l10n.endJourney));
      await tester.pumpAndSettle();

      expect(find.byType(ActiveJourneyScreen), findsOneWidget);
      expect(find.text(app.l10n.journeyEndFailed), findsOneWidget);
      expect((await _journeyRow(harness)).status, JourneyStatus.active);

      local.refuse = false;
      await app.tapButton(app.l10n.endJourney);
      await tester.tap(_inDialog(app.l10n.endJourney));
      await tester.pumpAndSettle();

      expect(find.byType(HomeScreen), findsOneWidget);
    });

    testWidgets('FR-14 with no journey going on, the Journey tab has no end '
        'option', (tester) async {
      _usePhoneScreen(tester);
      final app = await _openJourney(tester, harness, journeyGoingOn: false);

      expect(find.byType(StartJourneyScreen), findsOneWidget);
      expect(find.text(app.l10n.endJourney), findsNothing);
    });
  });

  group('The journey on SCR-09 Home (FR-14)', () {
    testWidgets('FR-14 while a journey is monitored, Home\'s card says where '
        'it goes, and View journey opens SCR-11', (tester) async {
      _usePhoneScreen(tester);
      final app = await _openJourney(tester, harness);
      await app.openTab(AppTab.home);

      final card = find.byType(JourneyCard);
      expect(
        find.descendant(
          of: card,
          matching: find.text(app.l10n.journeyActiveTitle),
        ),
        findsOneWidget,
      );
      expect(
        find.text(app.l10n.journeyToDestination('Air University')),
        findsOneWidget,
      );
      expect(find.text(app.l10n.journeyNone), findsNothing);

      await app.tapButton(app.l10n.viewJourney);

      expect(find.byType(ActiveJourneyScreen), findsOneWidget);
      expect(_selectedTab(tester), AppTab.journey);
    });

    testWidgets('FR-14 once the journey ends, Home\'s card offers to start '
        'one', (tester) async {
      _usePhoneScreen(tester);
      final app = await _openJourney(tester, harness);
      await app.tapButton(app.l10n.endJourney);
      await tester.tap(_inDialog(app.l10n.endJourney));
      await tester.pumpAndSettle();

      expect(find.byType(HomeScreen), findsOneWidget);
      expect(find.text(app.l10n.journeyNone), findsOneWidget);
      expect(find.text(app.l10n.startJourney), findsOneWidget);
      expect(find.text(app.l10n.viewJourney), findsNothing);
    });
  });
}

/// The phone's journeys, which can't keep an end while [refuse].
final class _EndRefusingJourneys implements LocalJourneys {
  _EndRefusingJourneys(this._store);

  final JourneyStore _store;
  bool refuse = true;

  @override
  Future<JourneySummary?> end(String journeyId, DateTime endedAt) async =>
      refuse ? throw Exception('disk full') : _store.end(journeyId, endedAt);

  @override
  Future<String?> activeId(String userId) => _store.activeId(userId);

  @override
  Stream<void> changes() => _store.changes();

  @override
  Future<void> save(String userId, Journey journey) =>
      _store.save(userId, journey);

  @override
  Future<bool> saveLocation(JourneyPoint point) => _store.saveLocation(point);

  @override
  Future<MonitoredJourney?> monitored(String journeyId) =>
      _store.monitored(journeyId);

  @override
  Future<JourneyOverview?> overview(String journeyId) =>
      _store.overview(journeyId);
}
