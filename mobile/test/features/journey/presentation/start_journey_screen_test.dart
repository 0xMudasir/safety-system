import 'dart:async';

import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:safetysystem/core/database/app_database.dart';
import 'package:safetysystem/core/di/core_providers.dart';
import 'package:safetysystem/core/l10n/app_language.dart';
import 'package:safetysystem/core/l10n/app_texts.dart';
import 'package:safetysystem/core/l10n/generated/app_localizations.dart';
import 'package:safetysystem/core/platform/location_source.dart';
import 'package:safetysystem/core/platform/map_view.dart';
import 'package:safetysystem/core/theme/app_dimensions.dart';
import 'package:safetysystem/core/widgets/app_button.dart';
import 'package:safetysystem/core/widgets/app_card.dart';
import 'package:safetysystem/core/widgets/app_header.dart';
import 'package:safetysystem/core/widgets/app_map.dart';
import 'package:safetysystem/core/widgets/app_navigation_bar.dart';
import 'package:safetysystem/core/widgets/banners.dart';
import 'package:safetysystem/features/journey/data/journey_store.dart';
import 'package:safetysystem/features/journey/domain/destination.dart';
import 'package:safetysystem/features/journey/domain/destination_search.dart';
import 'package:safetysystem/features/journey/domain/journey_service.dart';
import 'package:safetysystem/features/journey/domain/place_search.dart';
import 'package:safetysystem/features/journey/domain/route_source.dart';
import 'package:safetysystem/features/journey/journey_providers.dart';
import 'package:safetysystem/features/journey/presentation/active_journey_screen.dart';
import 'package:safetysystem/features/journey/presentation/start_journey_screen.dart';

import '../../../support/account_app.dart';
import '../../../support/account_harness.dart';
import '../../../support/contacts_harness.dart';
import '../../../support/counting_ids.dart';
import '../../../support/database_rows.dart';
import '../../../support/fake_auth_service.dart';
import '../../../support/fake_clock.dart';
import '../../../support/fake_location_source.dart';
import '../../../support/fake_map.dart';
import '../../../support/fake_place_search.dart';
import '../../../support/fake_route_source.dart';
import '../../../support/fake_timers.dart';
import '../../../support/recording_journey_sync.dart';
import '../../../support/recording_logger.dart';
import '../../../support/themed_app.dart';

const _airUniversity = Destination(
  name: 'Air University',
  address: 'Islamabad Capital Territory, Pakistan',
  latitude: 33.7138,
  longitude: 73.0247,
);

final _here = LocationFix(
  latitude: 33.6844,
  longitude: 73.0479,
  accuracyMeters: 20,
  recordedAt: DateTime.utc(2026, 12, 9, 10),
);

const _placeAddress = 'Islamabad Capital Territory, Pakistan';

Finder get _startMonitoring => find.byType(AppButton);

Future<void> _expectGuidelinesMet(WidgetTester tester) async {
  await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
  await expectLater(tester, meetsGuideline(iOSTapTargetGuideline));
  await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
  await expectLater(tester, meetsGuideline(textContrastGuideline));
}

void main() {
  late FakePlaceSearch places;
  late FakeLocationSource location;
  late FakeTimers timers;
  late FakeRouteSource routes;
  late AppDatabase database;
  late FakeAuthService auth;

  setUp(() {
    places = FakePlaceSearch()..places = const [_airUniversity];
    location = FakeLocationSource()
      ..lastKnownFix = null
      ..fix = _here;
    timers = FakeTimers();
    routes = FakeRouteSource();
    database = AppDatabase(NativeDatabase.memory());
    auth = FakeAuthService()
      ..addAccount(email: testEmail, password: testPassword)
      ..restoreSignIn(testEmail);
  });
  tearDown(() => database.close());

  Future<AppLocalizations> open(
    WidgetTester tester, {
    AppLanguage language = AppLanguage.english,
    double textScale = 1,
  }) async {
    tester.view
      ..physicalSize = const Size(1080, 2340)
      ..devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    await pumpThemed(
      tester,
      ProviderScope(
        overrides: [
          fakeMapOverride,
          journeyServiceProvider.overrideWithValue(
            JourneyService(
              auth: auth,
              local: JourneyStore(database),
              routes: routes,
              location: location,
              sync: RecordingJourneySync(),
              ids: CountingIds('journey'),
              clock: FakeClock(testTime),
              logger: RecordingLogger(),
            ),
          ),
          locationSourceProvider.overrideWithValue(location),
          timerStarterProvider.overrideWithValue(timers.start),
          appLanguageProvider.overrideWithValue(language),
          destinationSearchProvider.overrideWithValue(
            DestinationSearch(
              places: places,
              location: location,
              logger: RecordingLogger(),
            ),
          ),
        ],
        child: const StartJourneyScreen(),
      ),
      language: language,
      textScale: textScale,
    );
    await tester.pumpAndSettle();
    return lookupAppLocalizations(language.locale);
  }

  Future<void> search(WidgetTester tester, String text) async {
    await tester.enterText(find.byType(TextField), text);
    await tester.pump();
    timers.active?.fire();
    await tester.pumpAndSettle();
  }

  Future<void> chooseAirUniversity(WidgetTester tester) async {
    await search(tester, 'Air University');
    await tester.tap(find.text(_placeAddress));
    await tester.pumpAndSettle();
  }

  Future<void> pressStartMonitoring(WidgetTester tester) async {
    await tester.ensureVisible(_startMonitoring);
    await tester.tap(_startMonitoring);
    await tester.pumpAndSettle();
  }

  Future<List<JourneyRow>> journeys() =>
      database.select(database.journeys).get();

  bool startEnabled(WidgetTester tester) =>
      tester.widget<AppButton>(_startMonitoring).onPressed != null;

  group('SCR-10 Start journey (FR-13, UC-05)', () {
    testWidgets('FR-13 shows the search and the map with the user\'s '
        'location', (tester) async {
      final l10n = await open(tester);

      expect(find.text(l10n.startJourney), findsOneWidget);
      expect(find.text(l10n.destinationSearchLabel), findsOneWidget);
      expect(
        shownMap(tester),
        const MapScene([
          MapMarker(MapMarkerKind.you, latitude: 33.6844, longitude: 73.0479),
        ]),
      );
      final map = tester.widget<AppMap>(find.byType(AppMap));
      expect(map.height, AppSizes.journeyMapHeight);
      expect(map.label, l10n.journeyMapLabel);
    });

    testWidgets('FR-13 UC-05 a destination is chosen from the places found '
        'and shown on the map with the route', (tester) async {
      final l10n = await open(tester);

      await tester.enterText(find.byType(TextField), 'air uni');
      await tester.pump();

      expect(find.text(l10n.destinationSearching), findsOneWidget);
      expect(find.byType(AppListCard), findsNothing);

      timers.active!.fire();
      await tester.pumpAndSettle();
      await tester.tap(find.text(_placeAddress));
      await tester.pumpAndSettle();

      expect(find.text(_placeAddress), findsNothing);
      expect(
        tester.widget<TextField>(find.byType(TextField)).controller!.text,
        'Air University',
      );
      expect(tester.testTextInput.isVisible, isFalse);
      expect(
        shownMap(tester),
        MapScene(const [
          MapMarker(MapMarkerKind.you, latitude: 33.6844, longitude: 73.0479),
          MapMarker(
            MapMarkerKind.destination,
            latitude: 33.7138,
            longitude: 73.0247,
          ),
        ], route: testRoute.path),
      );
    });

    testWidgets('FR-13 keeps the same map while places and notes come and '
        'go, so the native map is never made again', (tester) async {
      final l10n = await open(tester);
      final map = tester.element(find.byType(FakeMap));

      await search(tester, 'Air University');
      expect(tester.element(find.byType(FakeMap)), same(map));

      await tester.tap(find.text(_placeAddress));
      await tester.pumpAndSettle();
      expect(tester.element(find.byType(FakeMap)), same(map));

      places.places = const [];
      await search(tester, 'Nowhere at all');
      expect(find.text(l10n.destinationNotFound), findsOneWidget);
      expect(tester.element(find.byType(FakeMap)), same(map));
    });

    testWidgets('FR-13 the clear button empties the field and drops the '
        'destination', (tester) async {
      final l10n = await open(tester);
      await search(tester, 'Air University');
      await tester.tap(find.text(_placeAddress));
      await tester.pumpAndSettle();

      await tester.tap(find.byTooltip(l10n.clearText));
      await tester.pumpAndSettle();

      expect(
        tester.widget<TextField>(find.byType(TextField)).controller!.text,
        isEmpty,
      );
      expect(shownMap(tester).markers.map((marker) => marker.kind), [
        MapMarkerKind.you,
      ]);
    });

    testWidgets('FR-13 says what to correct when no place is found', (
      tester,
    ) async {
      places.places = const [];
      final l10n = await open(tester);

      await search(tester, 'Nowhere at all');

      expect(find.text(l10n.destinationNotFound), findsOneWidget);
      expect(find.byType(AppListCard), findsNothing);
    });

    testWidgets('FR-13 the keyboard\'s search key searches at once', (
      tester,
    ) async {
      await open(tester);

      await tester.enterText(find.byType(TextField), 'Air University');
      await tester.testTextInput.receiveAction(TextInputAction.search);
      await tester.pumpAndSettle();

      expect(timers.active, isNull);
      expect(find.text(_placeAddress), findsOneWidget);
    });

    testWidgets('FR-13 a place without an address shows its name alone', (
      tester,
    ) async {
      places.places = const [
        Destination(
          name: 'F-9 Park',
          address: '',
          latitude: 33.7,
          longitude: 73.02,
        ),
      ];
      await open(tester);

      await search(tester, 'F-9 Park');

      expect(
        tester.widget<AppListRow>(find.byType(AppListRow)).subtitle,
        isNull,
      );
    });

    testWidgets('FR-13 USE-6 without internet, tells the user to connect', (
      tester,
    ) async {
      places.failure = PlaceSearchUnreachable(Exception('offline'));
      final l10n = await open(tester);

      await search(tester, 'Air University');

      expect(find.text(l10n.destinationSearchOffline), findsOneWidget);
    });

    testWidgets('says when the search service is not working', (tester) async {
      places.failure = const PlaceSearchUnavailable(429);
      final l10n = await open(tester);

      await search(tester, 'Air University');

      expect(find.text(l10n.destinationSearchUnavailable), findsOneWidget);
    });
  });

  group('SCR-10 accessibility (UI-3, UI-6, UI-7)', () {
    testWidgets('UI-7 SCR-10 meets the tap target, label and contrast '
        'guidelines with places found, then with the route, and its title is '
        'read as a heading', (tester) async {
      final semantics = tester.ensureSemantics();
      final l10n = await open(tester);

      expect(
        tester.getSemantics(
          find.descendant(
            of: find.byType(AppHeader),
            matching: find.text(l10n.startJourney),
          ),
        ),
        matchesSemantics(label: l10n.startJourney, isHeader: true),
      );
      await search(tester, 'Air University');
      await _expectGuidelinesMet(tester);
      await tester.tap(find.text(_placeAddress));
      await tester.pumpAndSettle();
      await _expectGuidelinesMet(tester);
      semantics.dispose();
    });

    testWidgets('UI-3 UI-7 fits a small phone at twice the text size, with '
        'places found', (tester) async {
      await open(tester, textScale: 2);
      tester.view
        ..physicalSize = const Size(720, 1280)
        ..devicePixelRatio = 2;
      await search(tester, 'Air University');

      expect(tester.takeException(), isNull);
    });

    testWidgets('UI-6 works in Urdu, right to left, and searches in Urdu', (
      tester,
    ) async {
      final l10n = await open(tester, language: AppLanguage.urdu);

      await search(tester, 'ایئر یونیورسٹی');

      expect(l10n.localeName, 'ur');
      expect(
        Directionality.of(tester.element(find.byType(StartJourneyScreen))),
        TextDirection.rtl,
      );
      expect(find.text(l10n.startJourney), findsOneWidget);
      expect(places.searches.single.$2, AppLanguage.urdu);
    });
  });

  group('SCR-10 route at journey start (FR-13, FR-17, ADR-9)', () {
    testWidgets('FR-13 FR-17 a chosen destination shows the driving route on '
        'the map, its distance and travel time, and that it is kept on the '
        'phone', (tester) async {
      final l10n = await open(tester);

      expect(find.text(l10n.startMonitoring), findsOneWidget);
      expect(startEnabled(tester), isFalse);

      await chooseAirUniversity(tester);

      expect(shownMap(tester).route, testRoute.path);
      expect(find.text(l10n.drivingRouteLabel), findsOneWidget);
      expect(find.text('12.4 km'), findsOneWidget);
      expect(find.text(l10n.arrivalLabel), findsOneWidget);
      expect(find.text('25 min'), findsOneWidget);
      expect(find.text(l10n.routeSavedNote), findsOneWidget);
      expect(startEnabled(tester), isTrue);
    });

    testWidgets('UI-7 screen readers read the route\'s distance and travel '
        'time as one item', (tester) async {
      final semantics = tester.ensureSemantics();
      await open(tester);
      await chooseAirUniversity(tester);

      final card = find.ancestor(
        of: find.text('12.4 km'),
        matching: find.byType(MergeSemantics),
      );
      expect(
        tester.getSemantics(card),
        matchesSemantics(label: 'Driving route\n12.4 km\nArrival\n25 min'),
      );
      semantics.dispose();
    });

    testWidgets('the route\'s travel time sits at the card\'s end, as in the '
        'Figma', (tester) async {
      await open(tester);
      await chooseAirUniversity(tester);

      final card = tester.getRect(find.byType(AppCard));
      expect(
        tester.getTopRight(find.text('25 min')).dx,
        closeTo(card.right - AppSpacing.lg, 1),
      );
      expect(
        tester.getTopLeft(find.text('12.4 km')).dx,
        closeTo(card.left + AppSpacing.lg, 1),
      );
      // A label that wraps keeps each line at the same side.
      for (final (text, align) in [
        ('Driving route', TextAlign.start),
        ('12.4 km', TextAlign.start),
        ('Arrival', TextAlign.end),
        ('25 min', TextAlign.end),
      ]) {
        expect(tester.widget<Text>(find.text(text)).textAlign, align);
      }
    });

    testWidgets('FR-13 says the route is being found, and Start monitoring '
        'waits for it', (tester) async {
      final answer = Completer<void>();
      routes.holdAnswer = answer;
      final l10n = await open(tester);

      await chooseAirUniversity(tester);

      expect(find.text(l10n.routeFinding), findsOneWidget);
      expect(startEnabled(tester), isFalse);

      answer.complete();
      await tester.pumpAndSettle();

      expect(find.text(l10n.routeFinding), findsNothing);
      expect(startEnabled(tester), isTrue);
    });

    for (final (failure, message) in [
      (
        const RouteUnreachable('offline'),
        (AppLocalizations l10n) => l10n.routeOffline,
      ),
      (
        const RouteUnavailable(500),
        (AppLocalizations l10n) => l10n.routeUnavailable,
      ),
      (const RouteNotFound(), (AppLocalizations l10n) => l10n.routeNotFound),
    ]) {
      testWidgets('FR-13 USE-6 says what to do when there is no route: '
          '$failure', (tester) async {
        routes.failure = failure;
        final l10n = await open(tester);

        await chooseAirUniversity(tester);

        expect(find.text(message(l10n)), findsOneWidget);
        expect(find.text(l10n.routeSavedNote), findsNothing);
        expect(find.text(l10n.drivingRouteLabel), findsNothing);
        expect(shownMap(tester).route, isEmpty);
        expect(startEnabled(tester), isTrue);
      });
    }

    testWidgets('USE-6 without the user\'s location, says to turn it on', (
      tester,
    ) async {
      location.fix = null;
      final l10n = await open(tester);

      await chooseAirUniversity(tester);

      expect(find.text(l10n.routeNoLocation), findsOneWidget);
      expect(routes.requests, isEmpty);
    });

    testWidgets('FR-13 USE-6 without internet at the start, the journey '
        'doesn\'t start and the user is told to connect', (tester) async {
      final l10n = await open(tester);
      await chooseAirUniversity(tester);
      routes.failure = const RouteUnreachable('offline');

      await pressStartMonitoring(tester);

      expect(find.byType(StartJourneyScreen), findsOneWidget);
      expect(find.text(l10n.routeOffline), findsOneWidget);
      expect(
        tester
            .widget<NoteBanner>(
              find.ancestor(
                of: find.text(l10n.routeOffline),
                matching: find.byType(NoteBanner),
              ),
            )
            .announce,
        isTrue,
      );
      expect(await journeys(), isEmpty);
    });

    testWidgets('FR-13 keeps the same map when the route comes', (
      tester,
    ) async {
      await open(tester);
      final map = tester.element(find.byType(FakeMap));

      await chooseAirUniversity(tester);

      expect(tester.element(find.byType(FakeMap)), same(map));
    });

    testWidgets('UI-3 UI-7 fits a small phone at twice the text size, with '
        'the route', (tester) async {
      await open(tester, textScale: 2);
      tester.view
        ..physicalSize = const Size(720, 1280)
        ..devicePixelRatio = 2;
      await chooseAirUniversity(tester);

      expect(tester.takeException(), isNull);
      expect(find.text('12.4 km'), findsOneWidget);
    });

    testWidgets('UI-6 shows the route in Urdu, right to left', (tester) async {
      final l10n = await open(tester, language: AppLanguage.urdu);

      await chooseAirUniversity(tester);

      expect(find.text(l10n.drivingRouteLabel), findsOneWidget);
      expect(find.text(l10n.distanceKilometers('12.4')), findsOneWidget);
      expect(find.text(l10n.travelMinutes(25)), findsOneWidget);
      expect(find.text(l10n.startMonitoring), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });

  group('SCR-10 in the app (FR-13, UC-05)', () {
    late AccountHarness harness;
    late ContactsHarness contacts;

    setUp(() {
      harness = AccountHarness();
      contacts = ContactsHarness(harness);
    });
    tearDown(() => harness.close());

    testWidgets('UC-05 FR-13 FR-14 Start monitoring starts the journey, kept '
        'on the phone, and the Journey tab shows it', (tester) async {
      tester.view
        ..physicalSize = const Size(1080, 2340)
        ..devicePixelRatio = 3;
      addTearDown(tester.view.reset);
      final user = harness.auth.addAccount(
        email: testEmail,
        password: testPassword,
      );
      harness.backend.addProfile(user);
      await harness.confirmOnboardingHere(user.id);
      await harness.service.signIn(email: testEmail, password: testPassword);
      final app = AccountApp(
        tester,
        harness,
        overrides: [
          ...contacts.overrides,
          placeSearchProvider.overrideWithValue(places),
        ],
      );
      await app.start();
      await app.restore();
      await app.openTab(AppTab.journey);

      await tester.enterText(find.byType(TextField), 'Air University');
      await tester.testTextInput.receiveAction(TextInputAction.search);
      await tester.pumpAndSettle();
      await app.tap(find.text(_placeAddress));
      await app.tapButton(app.l10n.startMonitoring);

      expect(find.byType(ActiveJourneyScreen), findsOneWidget);
      expect(find.byType(StartJourneyScreen), findsNothing);
      final journey = await harness.database
          .select(harness.database.journeys)
          .getSingle();
      expect(journey.userId, user.id);
      expect(journey.destinationName, 'Air University');
      expect(journey.plannedRoute, testRoute.encoded);
    });
  });
}
