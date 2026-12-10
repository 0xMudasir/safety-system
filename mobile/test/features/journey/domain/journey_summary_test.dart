import 'package:flutter_test/flutter_test.dart';
import 'package:safetysystem/core/domain/enums.dart';
import 'package:safetysystem/core/geo/geo_point.dart';
import 'package:safetysystem/features/journey/domain/journey_summary.dart';

final _startedAt = DateTime.utc(2026, 12, 10, 17, 30);
final _endedAt = _startedAt.add(const Duration(minutes: 20));

JourneySummary _summary({DateTime? endedAt}) => JourneySummary(
  id: 'journey-1',
  destinationName: 'Air University',
  destination: const GeoPoint(33.7138, 73.0247),
  startedAt: _startedAt,
  endedAt: endedAt,
);

void main() {
  group('JourneySummary (FR-21, API-10)', () {
    test('FR-21 a journey without an end time is active; with one, ended', () {
      expect(_summary().status, JourneyStatus.active);
      expect(_summary(endedAt: _endedAt).status, JourneyStatus.ended);
    });

    test('FR-14 FR-21 the end time tells the ended summary from the one sent '
        'at the start', () {
      expect(_summary(endedAt: _endedAt), _summary(endedAt: _endedAt));
      expect(
        _summary(endedAt: _endedAt).hashCode,
        _summary(endedAt: _endedAt).hashCode,
      );
      expect(_summary(endedAt: _endedAt), isNot(_summary()));
      expect(
        _summary(endedAt: _endedAt),
        isNot(_summary(endedAt: _endedAt.add(const Duration(seconds: 1)))),
      );
    });
  });
}
