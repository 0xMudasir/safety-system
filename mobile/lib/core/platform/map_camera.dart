import 'dart:math' as math;
import 'dart:ui';

import 'package:safetysystem/core/constants.dart';
import 'package:safetysystem/core/platform/map_view.dart';

/// Where a map looks and how close: the place at its centre, in degrees, and
/// the zoom level.
final class MapCamera {
  const MapCamera({
    required this.latitude,
    required this.longitude,
    required this.zoom,
  });

  /// The camera that shows every one of [markers] on a map of [size], at
  /// least [padding] inside its edges, and never closer than [maxZoom], so
  /// one marker alone is shown at [maxZoom]. A side too short for the padding
  /// is framed without it. Null without markers.
  ///
  /// The map is Web Mercator, as Mapbox's (SRS 5.2), with a world
  /// [AppConstants.mapTileSize] logical pixels wide at zoom 0.
  static MapCamera? framing(
    List<MapMarker> markers, {
    required Size size,
    required double padding,
    required double maxZoom,
  }) {
    if (markers.isEmpty) {
      return null;
    }
    final xs = [for (final marker in markers) _xOf(marker.longitude)];
    final ys = [for (final marker in markers) _yOf(marker.latitude)];
    final left = xs.reduce(math.min);
    final right = xs.reduce(math.max);
    final top = ys.reduce(math.min);
    final bottom = ys.reduce(math.max);
    final zoom = [
      maxZoom,
      _zoomToFit(right - left, _frameOf(size.width, padding)),
      _zoomToFit(bottom - top, _frameOf(size.height, padding)),
    ].reduce(math.min);
    return MapCamera(
      latitude: _latitudeAt((top + bottom) / 2),
      longitude: _longitudeAt((left + right) / 2),
      zoom: math.max(zoom, 0),
    );
  }

  final double latitude;
  final double longitude;
  final double zoom;

  @override
  bool operator ==(Object other) =>
      other is MapCamera &&
      other.latitude == latitude &&
      other.longitude == longitude &&
      other.zoom == zoom;

  @override
  int get hashCode => Object.hash(latitude, longitude, zoom);

  @override
  String toString() => 'MapCamera($latitude, $longitude, zoom $zoom)';
}

double _frameOf(double side, double padding) =>
    side > 2 * padding ? side - 2 * padding : side;

/// The highest zoom at which a [span] of the world fits in [frame] logical
/// pixels; any zoom when there is no span.
double _zoomToFit(double span, double frame) => span == 0
    ? double.infinity
    : math.log(frame / (span * AppConstants.mapTileSize)) / math.ln2;

/// The share of the world's width west of [longitude], from 0 to 1.
double _xOf(double longitude) => (longitude + 180) / 360;

double _longitudeAt(double x) => x * 360 - 180;

/// The share of the world's height north of [latitude], from 0 to 1.
double _yOf(double latitude) {
  final radians = latitude * math.pi / 180;
  return (1 - math.log(math.tan(radians) + 1 / math.cos(radians)) / math.pi) /
      2;
}

double _latitudeAt(double y) {
  final turned = math.pi * (1 - 2 * y);
  final sinh = (math.exp(turned) - math.exp(-turned)) / 2;
  return math.atan(sinh) * 180 / math.pi;
}
