import 'package:safetysystem/core/constants.dart';

/// The part of the day SCR-09 Home greets the user for.
enum DayPart {
  morning,
  afternoon,
  evening;

  /// The part of the day at [localTime], the phone's own time.
  static DayPart at(DateTime localTime) {
    final hour = localTime.hour;
    if (hour < AppConstants.morningStartHour ||
        hour >= AppConstants.eveningStartHour) {
      return evening;
    }
    return hour < AppConstants.afternoonStartHour ? morning : afternoon;
  }
}

/// The greeting at the top of SCR-09 Home.
final class Greeting {
  const Greeting({required this.dayPart, required this.name});

  final DayPart dayPart;

  /// The name from the user's profile; null when the phone has no profile.
  final String? name;

  @override
  bool operator ==(Object other) =>
      other is Greeting && other.dayPart == dayPart && other.name == name;

  @override
  int get hashCode => Object.hash(dayPart, name);
}
