/// Where the user is on their journey, for SCR-11 (FR-14, FR-17; J5).
final class JourneyProgress {
  const JourneyProgress({
    required this.onRoute,
    required this.distanceLeftMeters,
    required this.expectedArrival,
  });

  /// Whether the user is on the route; false once a deviation is identified
  /// (FR-16, BR-3); null before the first place is found or when the route
  /// can't be measured.
  final bool? onRoute;

  /// Along the route, from the user to the destination; null when the route
  /// can't be measured.
  final double? distanceLeftMeters;

  /// When the user is expected at the destination now, UTC; null when it
  /// can't be worked out, so delay detection is unavailable (FR-17, UC-06
  /// E2).
  final DateTime? expectedArrival;

  @override
  bool operator ==(Object other) =>
      other is JourneyProgress &&
      other.onRoute == onRoute &&
      other.distanceLeftMeters == distanceLeftMeters &&
      other.expectedArrival == expectedArrival;

  @override
  int get hashCode => Object.hash(onRoute, distanceLeftMeters, expectedArrival);

  @override
  String toString() =>
      'JourneyProgress(onRoute: $onRoute, left: $distanceLeftMeters m, '
      'arrival: $expectedArrival)';
}
