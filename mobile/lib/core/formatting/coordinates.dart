import 'package:safetysystem/core/constants.dart';

/// A location as latitude and longitude in degrees, such as
/// "33.6844, 73.0479". Four decimal places is about 11 metres.
String coordinatesOf(double latitude, double longitude) =>
    '${_degrees(latitude)}, ${_degrees(longitude)}';

/// A Google Maps link to the location, as an alert SMS carries it (CI-5),
/// such as https://www.google.com/maps/search/?api=1&query=33.6844%2C73.0479.
String mapLinkOf(double latitude, double longitude) =>
    AppConstants.mapLinkPrefix +
    Uri.encodeQueryComponent('${_degrees(latitude)},${_degrees(longitude)}');

String _degrees(double degrees) => degrees.toStringAsFixed(_decimalPlaces);

const _decimalPlaces = 4;
