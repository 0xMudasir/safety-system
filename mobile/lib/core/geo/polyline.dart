import 'package:safetysystem/core/geo/geo_point.dart';

/// The points of a route in Mapbox's `polyline6` format: Google's encoded
/// polyline, with coordinates to 6 decimal places. This is how the planned
/// route is kept on the phone (SRS 4.4 Journey.plannedRoute). Throws a
/// [FormatException] when [encoded] is cut short or holds other characters.
List<GeoPoint> decodePolyline6(String encoded) {
  final points = <GeoPoint>[];
  var index = 0;
  var latitude = 0;
  var longitude = 0;
  while (index < encoded.length) {
    final (latitudeStep, afterLatitude) = _readValue(encoded, index);
    final (longitudeStep, afterLongitude) = _readValue(encoded, afterLatitude);
    latitude += latitudeStep;
    longitude += longitudeStep;
    index = afterLongitude;
    points.add(GeoPoint(latitude / _precision, longitude / _precision));
  }
  return points;
}

/// One signed value from [index], and where the next one starts. Each
/// character carries 5 bits, the lowest first; all but the last also carry
/// a "more" bit.
(int, int) _readValue(String encoded, int index) {
  var value = 0;
  var shift = 0;
  var next = index;
  while (true) {
    if (next >= encoded.length) {
      throw FormatException('The route ends in the middle of a value', encoded);
    }
    final chunk = encoded.codeUnitAt(next) - _offset;
    if (chunk < 0 || chunk > _lastChunk) {
      throw FormatException('The route holds a wrong character', encoded, next);
    }
    next++;
    value |= (chunk & _valueBits) << shift;
    shift += _bitsPerChunk;
    if (chunk & _moreBit == 0) {
      break;
    }
  }
  final signed = value.isOdd ? ~(value >> 1) : value >> 1;
  return (signed, next);
}

// The encoded polyline format
// (https://developers.google.com/maps/documentation/utilities/polylinealgorithm),
// with Mapbox's 6 decimal places.
const _precision = 1e6;
const _offset = 63;
const _bitsPerChunk = 5;
const _valueBits = 0x1f;
const _moreBit = 0x20;
const _lastChunk = 0x3f;
