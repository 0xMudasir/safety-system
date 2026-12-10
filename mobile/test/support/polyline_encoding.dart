import 'package:safetysystem/core/geo/geo_point.dart';

/// [path] in Mapbox's `polyline6` format, as the Directions API sends a
/// route: the reverse of `decodePolyline6`, for test routes.
String encodePolyline6(List<GeoPoint> path) {
  final text = StringBuffer();
  var latitude = 0;
  var longitude = 0;
  for (final point in path) {
    final nextLatitude = (point.latitude * 1e6).round();
    final nextLongitude = (point.longitude * 1e6).round();
    _write(text, nextLatitude - latitude);
    _write(text, nextLongitude - longitude);
    latitude = nextLatitude;
    longitude = nextLongitude;
  }
  return text.toString();
}

void _write(StringBuffer text, int value) {
  var rest = value < 0 ? ~(value << 1) : value << 1;
  while (rest >= 0x20) {
    text.writeCharCode((0x20 | (rest & 0x1f)) + 63);
    rest >>= 5;
  }
  text.writeCharCode(rest + 63);
}
