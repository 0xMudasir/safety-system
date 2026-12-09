import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:safetysystem/core/geo/geo_point.dart';
import 'package:safetysystem/core/platform/map_view.dart';
import 'package:safetysystem/core/theme/app_dimensions.dart';
import 'package:safetysystem/core/widgets/app_map.dart';

import '../../support/fake_map.dart';
import '../../support/themed_app.dart';

const _scene = MapScene([
  MapMarker(MapMarkerKind.you, latitude: 33.6844, longitude: 73.0479),
  MapMarker(MapMarkerKind.destination, latitude: 33.7138, longitude: 73.0247),
]);

void main() {
  group('Maps (SRS 5.2, UI-7)', () {
    testWidgets('SRS 5.2 shows the scene at the given height, as wide as its '
        'place, with rounded corners', (tester) async {
      await pumpThemed(
        tester,
        ProviderScope(
          overrides: [fakeMapOverride],
          child: const AppMap(
            scene: _scene,
            label: 'Map of your location and the destination',
            height: AppSizes.journeyMapHeight,
          ),
        ),
      );

      expect(shownMap(tester), _scene);
      final size = tester.getSize(find.byType(FakeMap));
      expect(size.height, AppSizes.journeyMapHeight);
      final place = find.ancestor(
        of: find.byType(AppMap),
        matching: find.byType(Align),
      );
      expect(size.width, tester.getSize(place.first).width);
      expect(
        tester.widget<ClipRRect>(find.byType(ClipRRect)).borderRadius,
        const BorderRadius.all(Radius.circular(AppRadii.map)),
      );
    });

    testWidgets('UI-7 screen readers read the map as an image with its label', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      await pumpThemed(
        tester,
        ProviderScope(
          overrides: [fakeMapOverride],
          child: const AppMap(
            scene: _scene,
            label: 'Map of the shared location',
            height: AppSizes.cardMapHeight,
          ),
        ),
      );

      expect(
        tester.getSemantics(find.byType(AppMap)),
        matchesSemantics(label: 'Map of the shared location', isImage: true),
      );
      semantics.dispose();
    });
  });

  group('Map scenes', () {
    test('two scenes with the same markers in the same order are equal', () {
      const same = MapScene([
        MapMarker(MapMarkerKind.you, latitude: 33.6844, longitude: 73.0479),
        MapMarker(
          MapMarkerKind.destination,
          latitude: 33.7138,
          longitude: 73.0247,
        ),
      ]);

      expect(same, _scene);
      expect(same.hashCode, _scene.hashCode);
      expect(MapScene(_scene.markers.reversed.toList()), isNot(_scene));
      expect(MapScene([_scene.markers.first]), isNot(_scene));
      expect(
        const MapScene([
          MapMarker(
            MapMarkerKind.sharedLocation,
            latitude: 33.6844,
            longitude: 73.0479,
          ),
          MapMarker(
            MapMarkerKind.destination,
            latitude: 33.7138,
            longitude: 73.0247,
          ),
        ]),
        isNot(_scene),
      );
    });

    test('FR-13 two scenes are equal only with the same route', () {
      const route = [GeoPoint(33.6844, 73.0479), GeoPoint(33.7138, 73.0247)];
      final withRoute = MapScene(_scene.markers, route: route);

      expect(MapScene(_scene.markers, route: route), withRoute);
      expect(
        MapScene(_scene.markers, route: route).hashCode,
        withRoute.hashCode,
      );
      expect(withRoute, isNot(_scene));
      expect(
        MapScene(_scene.markers, route: route.reversed.toList()),
        isNot(withRoute),
      );
      expect(MapScene(_scene.markers, route: [route.first]), isNot(withRoute));
    });

    test('FR-13 the map frames the markers and the whole route', () {
      const scene = MapScene(
        [MapMarker(MapMarkerKind.you, latitude: 33.6844, longitude: 73.0479)],
        route: [GeoPoint(33.6844, 73.0479), GeoPoint(33.75, 73.1)],
      );

      expect(scene.points, const [
        GeoPoint(33.6844, 73.0479),
        GeoPoint(33.6844, 73.0479),
        GeoPoint(33.75, 73.1),
      ]);
    });
  });
}
