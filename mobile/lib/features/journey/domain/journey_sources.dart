import 'package:safetysystem/features/journey/domain/journey.dart';
import 'package:safetysystem/features/journey/domain/journey_point.dart';

/// The journeys kept on the phone (SRS 4.4 Journey and JourneyLocation).
/// Only their summary ever leaves it (J5); the route and the trail never do.
abstract interface class LocalJourneys {
  /// The ID of the user's journey going on, or null when there is none.
  Future<String?> activeId(String userId);

  /// A notice of each change to the journeys, such as one starting or
  /// ending.
  Stream<void> changes();

  /// Keeps [journey] as the user's active journey.
  Future<void> save(String userId, Journey journey);

  /// Keeps [point] on its journey's trail, only while the journey goes on
  /// (FR-15, FR-20).
  Future<void> saveLocation(JourneyPoint point);
}
