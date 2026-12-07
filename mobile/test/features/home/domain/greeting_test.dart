import 'package:flutter_test/flutter_test.dart';
import 'package:safetysystem/features/home/domain/greeting.dart';

DateTime _at(int hour, [int minute = 0]) => DateTime(2026, 12, 7, hour, minute);

void main() {
  group('DayPart (SCR-09)', () {
    test('SCR-09 the morning runs from 5:00 to 11:59', () {
      expect(DayPart.at(_at(5)), DayPart.morning);
      expect(DayPart.at(_at(11, 59)), DayPart.morning);
    });

    test('SCR-09 the afternoon runs from 12:00 to 16:59', () {
      expect(DayPart.at(_at(12)), DayPart.afternoon);
      expect(DayPart.at(_at(16, 59)), DayPart.afternoon);
    });

    test('SCR-09 the evening runs from 17:00 through the night to 4:59', () {
      expect(DayPart.at(_at(17)), DayPart.evening);
      expect(DayPart.at(_at(23, 59)), DayPart.evening);
      expect(DayPart.at(_at(0)), DayPart.evening);
      expect(DayPart.at(_at(4, 59)), DayPart.evening);
    });
  });
}
