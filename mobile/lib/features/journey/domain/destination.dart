/// A place the user can travel to: a destination search result, and the
/// destination of a journey (FR-13, SRS 4.4 Journey).
final class Destination {
  const Destination({
    required this.name,
    required this.address,
    required this.latitude,
    required this.longitude,
  });

  /// The place's name, kept as the journey's destination name.
  final String name;

  /// Where the place is, such as "Islamabad Capital Territory, Pakistan";
  /// empty when the search gives none.
  final String address;

  /// Degrees.
  final double latitude;
  final double longitude;

  @override
  bool operator ==(Object other) =>
      other is Destination &&
      other.name == name &&
      other.address == address &&
      other.latitude == latitude &&
      other.longitude == longitude;

  @override
  int get hashCode => Object.hash(name, address, latitude, longitude);

  @override
  String toString() => 'Destination($name, $latitude, $longitude)';
}
