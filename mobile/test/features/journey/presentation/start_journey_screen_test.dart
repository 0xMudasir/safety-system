import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:safetysystem/core/di/core_providers.dart';
import 'package:safetysystem/core/l10n/app_language.dart';
import 'package:safetysystem/core/l10n/app_texts.dart';
import 'package:safetysystem/core/l10n/generated/app_localizations.dart';
import 'package:safetysystem/core/platform/location_source.dart';
import 'package:safetysystem/core/platform/map_view.dart';
import 'package:safetysystem/core/theme/app_dimensions.dart';
import 'package:safetysystem/core/widgets/app_card.dart';
import 'package:safetysystem/core/widgets/app_map.dart';
import 'package:safetysystem/features/journey/domain/destination.dart';
import 'package:safetysystem/features/journey/domain/destination_search.dart';
import 'package:safetysystem/features/journey/domain/place_search.dart';
import 'package:safetysystem/features/journey/journey_providers.dart';
import 'package:safetysystem/features/journey/presentation/start_journey_screen.dart';

import '../../../support/fake_location_source.dart';
import '../../../support/fake_map.dart';
import '../../../support/fake_place_search.dart';
import '../../../support/fake_timers.dart';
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

void main() {
  late FakePlaceSearch places;
  late FakeLocationSource location;
  late FakeTimers timers;

  setUp(() {
    places = FakePlaceSearch()..places = const [_airUniversity];
    location = FakeLocationSource()
      ..lastKnownFix = null
      ..fix = _here;
    timers = FakeTimers();
  });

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
        'and shown on the map', (tester) async {
      final l10n = await open(tester);

      await tester.enterText(find.byType(TextField), 'air uni');
      await tester.pump();

      expect(find.text(l10n.destinationSearching), findsOneWidget);
      expect(find.byType(AppListCard), findsNothing);

      timers.active!.fire();
      await tester.pumpAndSettle();
      await tester.tap(find.text('Islamabad Capital Territory, Pakistan'));
      await tester.pumpAndSettle();

      expect(find.text('Islamabad Capital Territory, Pakistan'), findsNothing);
      expect(
        tester.widget<TextField>(find.byType(TextField)).controller!.text,
        'Air University',
      );
      expect(tester.testTextInput.isVisible, isFalse);
      expect(
        shownMap(tester),
        const MapScene([
          MapMarker(MapMarkerKind.you, latitude: 33.6844, longitude: 73.0479),
          MapMarker(
            MapMarkerKind.destination,
            latitude: 33.7138,
            longitude: 73.0247,
          ),
        ]),
      );
    });

    testWidgets('FR-13 keeps the same map while places and notes come and '
        'go, so the native map is never made again', (tester) async {
      final l10n = await open(tester);
      final map = tester.element(find.byType(FakeMap));

      await search(tester, 'Air University');
      expect(tester.element(find.byType(FakeMap)), same(map));

      await tester.tap(find.text('Islamabad Capital Territory, Pakistan'));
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
      await tester.tap(find.text('Islamabad Capital Territory, Pakistan'));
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
      expect(
        find.text('Islamabad Capital Territory, Pakistan'),
        findsOneWidget,
      );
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
}
