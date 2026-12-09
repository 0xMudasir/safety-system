import 'dart:math' as math;
import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:safetysystem/core/platform/map_camera.dart';
import 'package:safetysystem/core/platform/map_view.dart';

const _size = Size(400, 400);
const _padding = 40.0;
const _maxZoom = 15.0;

MapMarker _at(double latitude, double longitude) =>
    MapMarker(MapMarkerKind.you, latitude: latitude, longitude: longitude);

MapCamera? _framing(List<MapMarker> markers, {Size size = _size}) =>
    MapCamera.framing(
      markers,
      size: size,
      padding: _padding,
      maxZoom: _maxZoom,
    );

double _log2(double value) => math.log(value) / math.ln2;

void main() {
  group('MapCamera.framing (FR-13, FR-24)', () {
    test('FR-13 a map without markers keeps its own camera', () {
      expect(_framing(const []), isNull);
    });

    test('FR-24 one marker is shown at its place, close up', () {
      final camera = _framing([_at(33.6844, 73.0479)])!;

      expect(camera.latitude, closeTo(33.6844, 1e-9));
      expect(camera.longitude, closeTo(73.0479, 1e-9));
      expect(camera.zoom, _maxZoom);
    });

    test('FR-13 cameras with the same place and zoom are equal', () {
      const camera = MapCamera(latitude: 33.6844, longitude: 73.0479, zoom: 15);

      expect(
        camera,
        const MapCamera(latitude: 33.6844, longitude: 73.0479, zoom: 15),
      );
      expect(
        camera.hashCode,
        const MapCamera(
          latitude: 33.6844,
          longitude: 73.0479,
          zoom: 15,
        ).hashCode,
      );
      expect(
        camera,
        isNot(const MapCamera(latitude: 33.6844, longitude: 73.0479, zoom: 14)),
      );
    });

    test('FR-13 two places side by side fill the width inside the '
        'padding', () {
      final camera = _framing([_at(0, 70), _at(0, 80)])!;

      // 10 degrees are 10/360 of a 512-pixel world; 320 pixels are left.
      expect(camera.zoom, closeTo(_log2(320 / (10 / 360 * 512)), 1e-9));
      expect(camera.longitude, closeTo(75, 1e-9));
      expect(camera.latitude, closeTo(0, 1e-9));
    });

    test('FR-13 two places one above the other fill the height, in Web '
        'Mercator', () {
      final camera = _framing([_at(-10, 73), _at(10, 73)])!;

      // 10 degrees from the equator are asinh(tan 10°) / 2π of the height.
      final span = 2 * _asinh(math.tan(10 * math.pi / 180)) / (2 * math.pi);
      expect(camera.zoom, closeTo(_log2(320 / (span * 512)), 1e-9));
      expect(camera.latitude, closeTo(0, 1e-9));
      expect(camera.longitude, closeTo(73, 1e-9));
    });

    test('FR-13 the centre lies between the places on the map, not halfway '
        'in degrees', () {
      final camera = _framing([_at(0, 73), _at(60, 73)])!;

      expect(camera.latitude, greaterThan(30));
      expect(camera.latitude, lessThan(60));
    });

    test('FR-13 the side the places fill least room on decides, so both '
        'stay in view', () {
      // 10 degrees across, and 20 up and down: the height is the tighter.
      final camera = _framing([_at(-10, 70), _at(10, 80)])!;

      final height = 2 * _asinh(math.tan(10 * math.pi / 180)) / (2 * math.pi);
      expect(camera.zoom, closeTo(_log2(320 / (height * 512)), 1e-9));

      final wider = _framing([
        _at(0, 70),
        _at(0, 80),
      ], size: const Size(800, 400))!;

      expect(wider.zoom, closeTo(_log2(720 / (10 / 360 * 512)), 1e-9));
    });

    test('FR-13 places close together are shown no closer than one '
        'alone', () {
      final camera = _framing([_at(33.6844, 73.0479), _at(33.6845, 73.0480)]);

      expect(camera!.zoom, _maxZoom);
    });

    test('FR-13 a side shorter than twice the padding is framed without '
        'it', () {
      final camera = _framing([
        _at(0, 70),
        _at(0, 80),
      ], size: const Size(60, 400))!;

      expect(camera.zoom, closeTo(_log2(60 / (10 / 360 * 512)), 1e-9));

      final exactly = _framing([
        _at(0, 70),
        _at(0, 80),
      ], size: const Size(2 * _padding, 400))!;

      expect(exactly.zoom, closeTo(_log2(80 / (10 / 360 * 512)), 1e-9));
    });

    test('FR-13 places a world apart are shown at zoom 0, never below', () {
      final camera = _framing([_at(0, -179), _at(0, 179)])!;

      expect(camera.zoom, 0);
    });
  });
}

double _asinh(double value) => math.log(value + math.sqrt(value * value + 1));
