import 'package:flutter_test/flutter_test.dart';
import 'package:safetysystem/dev/dev_journey_trail.dart';
import 'package:safetysystem/features/journey/domain/journey_progress.dart';

void main() {
  final start = DateTime.utc(2026, 12, 10, 9);
  DateTime at(int seconds) => start.add(Duration(seconds: seconds));

  group('DevJourneyTrail (J3, PER-2, debug builds only)', () {
    test('PER-2 counts the points, their largest gap and the gaps over '
        '30 s', () {
      final trail = DevJourneyTrail([at(0), at(15), at(46), at(61), at(92)]);

      expect(trail.count, 5);
      expect(trail.gaps, const [
        Duration(seconds: 15),
        Duration(seconds: 31),
        Duration(seconds: 15),
        Duration(seconds: 31),
      ]);
      expect(trail.largestGap, const Duration(seconds: 31));
      expect(trail.gapsOverAllowed, 2);
      expect(trail.countText, 'Points kept: 5');
      expect(trail.largestGapText, 'Largest gap: 31 s');
      expect(trail.overAllowedText, 'Gaps over 30 s: 2');
    });

    test('PER-2 a gap of exactly 30 s is allowed', () {
      final trail = DevJourneyTrail([at(0), at(30)]);

      expect(DevJourneyTrail.allowedGap, const Duration(seconds: 30));
      expect(trail.gapsOverAllowed, 0);
    });

    test('shows the newest 8 points, newest first', () {
      final trail = DevJourneyTrail([
        for (var point = 0; point < 10; point++) at(point * 15),
      ]);

      expect(trail.latest, hasLength(8));
      expect(trail.latest.first, at(135));
      expect(trail.latest.last, at(30));
      final local = at(135).toLocal();
      final shown = [
        local.hour,
        local.minute,
        local.second,
      ].map((part) => part.toString().padLeft(2, '0')).join(':');
      expect(trail.latestTexts.first, 'Kept at $shown');
    });

    test('FR-16 FR-17 shows where the user is on the journey', () {
      final arrival = DateTime.utc(2026, 12, 10, 9, 25, 7);
      final local = arrival.toLocal();
      final shown = [
        local.hour,
        local.minute,
        local.second,
      ].map((part) => part.toString().padLeft(2, '0')).join(':');

      expect(
        DevJourneyProgress.textsOf(
          JourneyProgress(
            onRoute: false,
            distanceLeftMeters: 2704.4,
            expectedArrival: arrival,
          ),
        ),
        [
          'On the route: no, deviation',
          'Left: 2704 m',
          'Expected arrival: $shown',
        ],
      );
      expect(
        DevJourneyProgress.textsOf(
          const JourneyProgress(
            onRoute: true,
            distanceLeftMeters: null,
            expectedArrival: null,
          ),
        ),
        ['On the route: yes', 'Left: - m', 'Expected arrival: -'],
      );
      expect(
        DevJourneyProgress.textsOf(
          const JourneyProgress(
            onRoute: null,
            distanceLeftMeters: 10,
            expectedArrival: null,
          ),
        ).first,
        'On the route: not known yet',
      );
    });

    test('a trail without points has no gaps', () {
      final trail = DevJourneyTrail(const []);

      expect(trail.count, 0);
      expect(trail.largestGap, Duration.zero);
      expect(trail.gapsOverAllowed, 0);
      expect(trail.latestTexts, isEmpty);
    });
  });
}
