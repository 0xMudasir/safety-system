import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:intl/intl.dart';
import 'package:safetysystem/core/l10n/app_language.dart';
import 'package:safetysystem/core/platform/location_source.dart';
import 'package:safetysystem/features/alerts/presentation/localized_alert_texts.dart';

final _location = LocationFix(
  latitude: 33.68441,
  longitude: 73.04789,
  accuracyMeters: 12,
  recordedAt: DateTime.utc(2026, 12, 7, 22, 31, 5),
);

const _mapLink =
    'https://www.google.com/maps/search/?api=1&query=33.6844%2C73.0479';

// Unicode direction marks (UAX #9): the start of an isolate that takes the
// direction of its first letter, of a left-to-right one, and their end.
const _firstStrong = '\u2068';
const _leftToRight = '\u2066';
const _end = '\u2069';

void main() {
  // bootstrap.dart loads them at start-up.
  setUpAll(initializeDateFormatting);

  const texts = LocalizedAlertTexts();

  /// The time of [_location] on the phone's clock, as [language] shows it.
  String localTimeIn(AppLanguage language) =>
      DateFormat.jm(language.code).format(_location.recordedAt.toLocal());

  group('LocalizedAlertTexts (FR-23, CI-5)', () {
    test('CI-5 the alert SMS in English: who needs help, the time of the '
        'location, its coordinates and a Google Maps link to it', () {
      expect(
        texts.emergency(
          language: AppLanguage.english,
          userName: 'Sara Owner',
          location: _location,
        ),
        'Sara Owner needs help. They started an emergency on PINGO. Location '
        'at ${localTimeIn(AppLanguage.english)}: 33.6844, 73.0479 $_mapLink',
      );
    });

    test("CI-5 UI-6 the alert SMS in Urdu, the user's language, reads right "
        'to left: the name, even in English letters, does not turn it around, '
        'and the time and coordinates stay left to right', () {
      expect(
        texts.emergency(
          language: AppLanguage.urdu,
          userName: 'Sara Owner',
          location: _location,
        ),
        '${_firstStrong}Sara Owner$_end کو مدد کی ضرورت ہے۔ انہوں نے PINGO پر '
        'ایمرجنسی شروع کی ہے۔ '
        '$_leftToRight${localTimeIn(AppLanguage.urdu)}$_end پر مقام: '
        '${_leftToRight}33.6844, 73.0479$_end $_mapLink',
      );
    });

    test('FR-23 without a location, the SMS says it is not available', () {
      expect(
        texts.emergency(
          language: AppLanguage.english,
          userName: 'Sara Owner',
          location: null,
        ),
        'Sara Owner needs help. They started an emergency on PINGO. Their '
        "location isn't available.",
      );
      expect(
        texts.emergency(
          language: AppLanguage.urdu,
          userName: 'سارہ',
          location: null,
        ),
        '$_firstStrongسارہ$_end کو مدد کی ضرورت ہے۔ انہوں نے PINGO پر ایمرجنسی '
        'شروع کی ہے۔ ان کا مقام دستیاب نہیں ہے۔',
      );
    });
  });
}
