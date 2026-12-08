/// A location as latitude and longitude in degrees, such as
/// "33.6844, 73.0479". Four decimal places is about 11 metres.
String coordinatesOf(double latitude, double longitude) =>
    '${latitude.toStringAsFixed(_decimalPlaces)}, '
    '${longitude.toStringAsFixed(_decimalPlaces)}';

const _decimalPlaces = 4;
