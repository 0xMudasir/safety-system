import 'package:flutter_test/flutter_test.dart';
import 'package:safetysystem/core/formatting/coordinates.dart';

void main() {
  group('coordinatesOf (FR-24)', () {
    test('FR-24 a location shows as latitude and longitude with four '
        'decimal places', () {
      expect(coordinatesOf(33.684422, 73.047882), '33.6844, 73.0479');
      expect(coordinatesOf(-33.8688, 151.2093), '-33.8688, 151.2093');
      expect(coordinatesOf(0, 0), '0.0000, 0.0000');
    });
  });

  group('mapLinkOf (CI-5)', () {
    test('CI-5 a location links to Google Maps as LAT%2CLNG', () {
      expect(
        mapLinkOf(33.684422, 73.047882),
        'https://www.google.com/maps/search/?api=1&query=33.6844%2C73.0479',
      );
      expect(
        mapLinkOf(-33.8688, -151.2093),
        'https://www.google.com/maps/search/?api=1&query=-33.8688%2C-151.2093',
      );
    });
  });
}
