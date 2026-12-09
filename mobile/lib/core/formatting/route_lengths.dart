import 'package:safetysystem/core/l10n/generated/app_localizations.dart';

/// [meters] for a person to read: whole metres under 1 km, such as "850 m",
/// else kilometres to one decimal place, such as "12.4 km".
String distanceOf(AppLocalizations l10n, double meters) {
  final wholeMeters = meters.round();
  return wholeMeters < _metersPerKilometer
      ? l10n.distanceMeters(wholeMeters)
      : l10n.distanceKilometers(
          (meters / _metersPerKilometer).toStringAsFixed(1),
        );
}

/// How long a drive of [travelTime] takes, in whole minutes rounded up so it
/// is never shorter than Mapbox's estimate: "25 min", "2 h" or "1 h 5 min".
String travelTimeOf(AppLocalizations l10n, Duration travelTime) {
  final minutes = (travelTime.inSeconds / Duration.secondsPerMinute).ceil();
  final hours = minutes ~/ Duration.minutesPerHour;
  final minutesLeft = minutes % Duration.minutesPerHour;
  if (hours == 0) {
    return l10n.travelMinutes(minutes);
  }
  return minutesLeft == 0
      ? l10n.travelHours(hours)
      : l10n.travelHoursMinutes(hours, minutesLeft);
}

const _metersPerKilometer = 1000;
