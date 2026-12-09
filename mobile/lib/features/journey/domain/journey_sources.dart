import 'package:safetysystem/features/journey/domain/journey.dart';

/// The journeys kept on the phone (SRS 4.4 Journey). Only their summary ever
/// leaves it (J5); the route never does.
abstract interface class LocalJourneys {
  /// Whether a journey of the user's is going on.
  Future<bool> hasActive(String userId);

  /// Keeps [journey] as the user's active journey.
  Future<void> save(String userId, Journey journey);
}
