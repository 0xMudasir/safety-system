import 'package:safetysystem/features/journey/domain/journey.dart';
import 'package:safetysystem/features/journey/domain/journey_overview.dart';
import 'package:safetysystem/features/journey/domain/journey_point.dart';
import 'package:safetysystem/features/journey/domain/journey_summary.dart';
import 'package:safetysystem/features/journey/domain/monitored_journey.dart';

/// The journeys kept on the phone (SRS 4.4 Journey and JourneyLocation).
/// Only their summary ever leaves it ([JourneySync]); the route and the trail
/// never do.
abstract interface class LocalJourneys {
  /// The ID of the user's journey going on, or null when there is none.
  Future<String?> activeId(String userId);

  /// A notice of each change to the journeys, such as one starting or
  /// ending.
  Stream<void> changes();

  /// Keeps [journey] as the user's active journey.
  Future<void> save(String userId, Journey journey);

  /// Keeps the end of the journey [journeyId], at [endedAt], once (FR-14):
  /// returns its summary as ended, or null when it had already ended or
  /// isn't kept.
  Future<JourneySummary?> end(String journeyId, DateTime endedAt);

  /// The journey [journeyId] as SCR-11 shows it; null once it has ended.
  Future<JourneyOverview?> overview(String journeyId);

  /// Keeps [point] on its journey's trail, only while the journey goes on
  /// (FR-15, FR-20); returns whether it was kept.
  Future<bool> saveLocation(JourneyPoint point);

  /// The journey [journeyId] as its monitoring needs it, with its user's
  /// thresholds, the newest places on its trail and the safety checks it
  /// already started; null once it has ended.
  Future<MonitoredJourney?> monitored(String journeyId);
}

/// Sends a journey's summary to the backend: where to, when it started and
/// ended, and its status; never the route or the trail (FR-21, CLAUDE.md
/// §4.6).
abstract interface class JourneySync {
  Future<void> putJourney(JourneySummary journey);
}
