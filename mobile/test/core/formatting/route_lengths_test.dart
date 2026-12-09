import 'package:flutter_test/flutter_test.dart';
import 'package:safetysystem/core/formatting/route_lengths.dart';
import 'package:safetysystem/core/l10n/app_language.dart';
import 'package:safetysystem/core/l10n/generated/app_localizations.dart';

void main() {
  final english = lookupAppLocalizations(AppLanguage.english.locale);
  final urdu = lookupAppLocalizations(AppLanguage.urdu.locale);

  group('Route distances (FR-13)', () {
    test('under 1 km, in whole metres', () {
      expect(distanceOf(english, 0), '0 m');
      expect(distanceOf(english, 849.6), '850 m');
      expect(distanceOf(english, 999.4), '999 m');
    });

    test('from 1 km, in kilometres to one decimal place', () {
      expect(distanceOf(english, 999.5), '1.0 km');
      expect(distanceOf(english, 1000), '1.0 km');
      expect(distanceOf(english, 12431.7), '12.4 km');
      expect(distanceOf(english, 12460), '12.5 km');
    });

    test('UI-6 in Urdu', () {
      expect(distanceOf(urdu, 850), urdu.distanceMeters(850));
      expect(distanceOf(urdu, 12431.7), urdu.distanceKilometers('12.4'));
    });
  });

  group('Travel times (FR-17)', () {
    test('under an hour, in minutes rounded up', () {
      expect(travelTimeOf(english, Duration.zero), '0 min');
      expect(travelTimeOf(english, const Duration(seconds: 1)), '1 min');
      expect(travelTimeOf(english, const Duration(minutes: 25)), '25 min');
      expect(
        travelTimeOf(english, const Duration(minutes: 24, seconds: 57)),
        '25 min',
      );
      expect(
        travelTimeOf(english, const Duration(minutes: 59, seconds: 1)),
        '1 h',
      );
    });

    test('whole hours', () {
      expect(travelTimeOf(english, const Duration(hours: 2)), '2 h');
    });

    test('hours and minutes', () {
      expect(
        travelTimeOf(english, const Duration(hours: 1, minutes: 5)),
        '1 h 5 min',
      );
      expect(
        travelTimeOf(
          english,
          const Duration(hours: 1, minutes: 59, seconds: 30),
        ),
        '2 h',
      );
    });

    test('UI-6 in Urdu', () {
      expect(
        travelTimeOf(urdu, const Duration(hours: 1, minutes: 5)),
        urdu.travelHoursMinutes(1, 5),
      );
    });
  });
}
