import 'dart:async';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';
import 'package:flutter_tabler_icons/flutter_tabler_icons.dart';
import 'package:mapbox_maps_flutter/mapbox_maps_flutter.dart' hide Size;
import 'package:safetysystem/core/constants.dart';
import 'package:safetysystem/core/logging/app_logger.dart';
import 'package:safetysystem/core/platform/map_camera.dart';
import 'package:safetysystem/core/platform/map_view.dart';
import 'package:safetysystem/core/theme/app_colors.dart';
import 'package:safetysystem/core/theme/app_dimensions.dart';

/// A Mapbox map (SRS 5.2) in its light style, close to the Figma's grey map.
/// It frames its markers by itself and can't be moved by hand, so it never
/// takes a scroll meant for the screen. A route is drawn as a black line
/// under the markers. Mapbox's logo and attribution stay, as its terms
/// require. A marker or route that can't be drawn is logged.
///
/// The camera is set here once the map exists, not through Mapbox's
/// `viewport`, which a map can miss when it is created before its size is
/// known: it then shows the style's own place.
class MapboxMapView extends StatefulWidget {
  const MapboxMapView({required this.scene, required this.logger, super.key});

  final MapScene scene;
  final AppLogger logger;

  @override
  State<MapboxMapView> createState() => _MapboxMapViewState();
}

class _MapboxMapViewState extends State<MapboxMapView> {
  MapboxMap? _map;
  PolylineAnnotationManager? _lines;
  CircleAnnotationManager? _circles;
  PointAnnotationManager? _pins;
  Uint8List? _pinImage;

  /// The map's size, from its place on the screen.
  Size _size = Size.zero;

  /// The scenes are shown one at a time, in order.
  Future<void> _showing = Future.value();

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      _size = constraints.biggest;
      return MapWidget(styleUri: MapboxStyles.LIGHT, onMapCreated: _setUp);
    },
  );

  @override
  void didUpdateWidget(MapboxMapView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.scene != widget.scene) {
      _show(widget.scene);
    }
  }

  Future<void> _setUp(MapboxMap map) async {
    final pixelRatio = MediaQuery.devicePixelRatioOf(context);
    try {
      // First, so the style's own place is never shown.
      await _frame(map, widget.scene);
      await map.gestures.updateSettings(_noGestures);
      await map.scaleBar.updateSettings(ScaleBarSettings(enabled: false));
      await map.compass.updateSettings(CompassSettings(enabled: false));
      // In this order, so the route lies under the markers.
      _lines = await map.annotations.createPolylineAnnotationManager();
      _circles = await map.annotations.createCircleAnnotationManager();
      _pins = await map.annotations.createPointAnnotationManager();
      _pinImage = await _pinImageAt(pixelRatio);
    } on Exception catch (error, stackTrace) {
      widget.logger.error('The map could not be set up', error, stackTrace);
      return;
    }
    if (mounted) {
      _map = map;
      _show(widget.scene);
    }
  }

  void _show(MapScene scene) {
    _showing = _showing.then((_) => _showNow(scene)).catchError((
      Object error,
      StackTrace stackTrace,
    ) {
      widget.logger.error(
        'The map markers could not be drawn',
        error,
        stackTrace,
      );
    });
  }

  Future<void> _showNow(MapScene scene) async {
    final map = _map;
    final lines = _lines;
    final circles = _circles;
    final pins = _pins;
    final pinImage = _pinImage;
    if (map == null ||
        lines == null ||
        circles == null ||
        pins == null ||
        pinImage == null) {
      return;
    }
    await _frame(map, scene);
    await lines.deleteAll();
    await circles.deleteAll();
    await pins.deleteAll();
    if (scene.route.length > 1) {
      await lines.create(
        PolylineAnnotationOptions(
          geometry: LineString(
            coordinates: [
              for (final point in scene.route)
                Position(point.longitude, point.latitude),
            ],
          ),
          lineColor: AppColors.ink.toARGB32(),
          lineWidth: AppSizes.mapRouteWidth,
          lineJoin: LineJoin.ROUND,
        ),
      );
    }
    for (final marker in scene.markers) {
      final point = _pointOf(marker);
      switch (marker.kind) {
        case MapMarkerKind.you:
          await circles.create(_halo(point, AppSizes.mapYouHalo));
          await circles.create(
            CircleAnnotationOptions(
              geometry: point,
              circleRadius: AppSizes.mapMarkerRadius,
              circleColor: AppColors.ink.toARGB32(),
              circleStrokeColor: AppColors.background.toARGB32(),
              circleStrokeWidth: AppSizes.mapMarkerStroke,
            ),
          );
        case MapMarkerKind.destination:
          await circles.create(
            CircleAnnotationOptions(
              geometry: point,
              circleRadius: AppSizes.mapMarkerRadius,
              circleColor: AppColors.background.toARGB32(),
              circleStrokeColor: AppColors.ink.toARGB32(),
              circleStrokeWidth: AppSizes.mapMarkerStroke,
            ),
          );
        case MapMarkerKind.sharedLocation:
          await circles.create(_halo(point, AppSizes.mapPinHalo));
          await pins.create(
            PointAnnotationOptions(
              geometry: point,
              image: pinImage,
              iconAnchor: IconAnchor.BOTTOM,
            ),
          );
      }
    }
  }

  /// Turns [map] to show all of [scene]; a map with nothing to show stays
  /// where it is.
  Future<void> _frame(MapboxMap map, MapScene scene) async {
    final camera = MapCamera.framing(
      scene.points,
      size: _size,
      padding: AppSpacing.mapFrame,
      maxZoom: AppConstants.mapZoom,
    );
    if (camera == null) {
      return;
    }
    await map.setCamera(
      CameraOptions(
        center: Point(coordinates: Position(camera.longitude, camera.latitude)),
        zoom: camera.zoom,
      ),
    );
  }
}

CircleAnnotationOptions _halo(Point point, double radius) =>
    CircleAnnotationOptions(
      geometry: point,
      circleRadius: radius,
      circleColor: AppColors.mapHalo.withValues(alpha: 1).toARGB32(),
      circleOpacity: AppColors.mapHalo.a,
    );

Point _pointOf(MapMarker marker) =>
    Point(coordinates: Position(marker.longitude, marker.latitude));

final _noGestures = GesturesSettings(
  rotateEnabled: false,
  pinchToZoomEnabled: false,
  scrollEnabled: false,
  simultaneousRotateAndPinchToZoomEnabled: false,
  pitchEnabled: false,
  doubleTapToZoomInEnabled: false,
  doubleTouchToZoomOutEnabled: false,
  quickZoomEnabled: false,
);

/// The pin icon drawn as a PNG at the phone's pixel ratio, as Mapbox draws a
/// marker image pixel for pixel.
Future<Uint8List> _pinImageAt(double pixelRatio) async {
  const icon = TablerIcons.map_pin_filled;
  final painter = TextPainter(
    textDirection: TextDirection.ltr,
    text: TextSpan(
      text: String.fromCharCode(icon.codePoint),
      style: TextStyle(
        fontFamily: icon.fontFamily,
        package: icon.fontPackage,
        fontSize: AppSizes.mapPin * pixelRatio,
        color: AppColors.ink,
      ),
    ),
  )..layout();
  final recorder = ui.PictureRecorder();
  painter.paint(Canvas(recorder), Offset.zero);
  final image = await recorder.endRecording().toImage(
    painter.width.ceil(),
    painter.height.ceil(),
  );
  final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
  painter.dispose();
  image.dispose();
  if (bytes == null) {
    throw StateError('The map pin could not be drawn');
  }
  return bytes.buffer.asUint8List();
}
