import 'package:flutter_test/flutter_test.dart';
import 'package:safetysystem/core/formatting/countdown.dart';

void main() {
  group('countdownOf (FR-6)', () {
    test('FR-6 the time left shows as minutes and two-digit seconds', () {
      expect(countdownOf(300), '5:00');
      expect(countdownOf(60), '1:00');
      expect(countdownOf(65), '1:05');
      expect(countdownOf(59), '0:59');
      expect(countdownOf(9), '0:09');
      expect(countdownOf(0), '0:00');
    });
  });
}
