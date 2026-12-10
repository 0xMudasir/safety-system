import 'package:safetysystem/core/platform/location_source.dart';

/// One point of a journey's trail: where the user was, kept on the phone
/// only and deleted 30 days after the journey ends (SRS 4.4 JourneyLocation,
/// FR-15, FR-20).
final class JourneyPoint {
  const JourneyPoint({
    required this.id,
    required this.journeyId,
    required this.fix,
  });

  final String id;
  final String journeyId;
  final LocationFix fix;

  @override
  bool operator ==(Object other) =>
      other is JourneyPoint &&
      other.id == id &&
      other.journeyId == journeyId &&
      other.fix == fix;

  @override
  int get hashCode => Object.hash(id, journeyId, fix);

  @override
  String toString() => 'JourneyPoint($id of $journeyId)';
}
