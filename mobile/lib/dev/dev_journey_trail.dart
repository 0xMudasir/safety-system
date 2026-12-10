import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:safetysystem/core/di/core_providers.dart';
import 'package:safetysystem/features/journey/domain/journey_progress.dart';
import 'package:safetysystem/features/journey/presentation/active_journey_controller.dart';

/// The trail kept for the journey going on, as the debug-only screen shows
/// it, to check that its points are at most 30 s apart with the app in the
/// background and the screen off (J3, PER-2, DEP-7, DECISIONS D-046).
/// English only, as it is never shipped.
final class DevJourneyTrail {
  /// The trail of points kept at [times], oldest first.
  DevJourneyTrail(List<DateTime> times)
    : count = times.length,
      gaps = [
        for (var index = 1; index < times.length; index++)
          times[index].difference(times[index - 1]),
      ],
      latest = times.reversed.take(_latestShown).toList();

  static const title = 'Journey trail';
  static const explanation =
      'The points kept for the journey going on. PER-2: at most 30 s between '
      'two of them.';
  static const noJourney = 'No journey goes on.';
  static const refresh = 'Refresh';

  /// The longest gap PER-2 allows.
  static const allowedGap = Duration(seconds: 30);
  static const _latestShown = 8;

  final int count;

  /// Between each point and the one before it.
  final List<Duration> gaps;

  /// The newest points, newest first.
  final List<DateTime> latest;

  Duration get largestGap =>
      gaps.fold(Duration.zero, (largest, gap) => gap > largest ? gap : largest);

  int get gapsOverAllowed => gaps.where((gap) => gap > allowedGap).length;

  String get countText => 'Points kept: $count';
  String get largestGapText => 'Largest gap: ${largestGap.inSeconds} s';
  String get overAllowedText =>
      'Gaps over ${allowedGap.inSeconds} s: $gapsOverAllowed';

  /// The newest points, as times of day on the phone.
  List<String> get latestTexts => [
    for (final time in latest) 'Kept at ${_timeOfDay(time)}',
  ];
}

/// Where the user is on the journey going on, as the debug-only screen shows
/// it after each reading, to check deviation and arrival time on a phone
/// (J4, FR-16, FR-17, DECISIONS D-047). English only, as it is never shipped.
abstract final class DevJourneyProgress {
  static const waiting = 'Monitoring: no reading yet.';

  static List<String> textsOf(JourneyProgress progress) {
    final arrival = progress.expectedArrival;
    return [
      'On the route: ${switch (progress.onRoute) {
        true => 'yes',
        false => 'no, deviation',
        null => 'not known yet',
      }}',
      'Left: ${progress.distanceLeftMeters?.round() ?? '-'} m',
      'Expected arrival: ${arrival == null ? '-' : _timeOfDay(arrival)}',
    ];
  }
}

/// [time] as a time of day on the phone.
String _timeOfDay(DateTime time) {
  final local = time.toLocal();
  return [
    local.hour,
    local.minute,
    local.second,
  ].map((part) => part.toString().padLeft(2, '0')).join(':');
}

/// The trail of the journey going on; null when there is none.
final devJourneyTrailProvider = FutureProvider.autoDispose<DevJourneyTrail?>((
  ref,
) async {
  final journeyId = ref.watch(activeJourneyProvider);
  if (journeyId == null) {
    return null;
  }
  final database = ref.watch(appDatabaseProvider);
  final points =
      await (database.select(database.journeyLocations)
            ..where((point) => point.journeyId.equals(journeyId))
            ..orderBy([(point) => OrderingTerm.asc(point.recordedAt)]))
          .get();
  return DevJourneyTrail([for (final point in points) point.recordedAt]);
});
