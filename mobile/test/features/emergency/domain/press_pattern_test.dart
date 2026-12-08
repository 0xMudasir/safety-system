import 'package:flutter_test/flutter_test.dart';
import 'package:safetysystem/core/constants.dart';
import 'package:safetysystem/features/emergency/domain/press_pattern.dart';

/// Presses at these times, from a fixed point.
List<bool> _pressAt(PressPattern pattern, List<int> milliseconds) => [
  for (final at in milliseconds) pattern.add(Duration(milliseconds: at)),
];

PressPattern _powerButton() => PressPattern(
  presses: AppConstants.powerButtonSosPresses,
  window: AppConstants.powerButtonSosWindow,
);

PressPattern _discreetTaps() => PressPattern(
  presses: AppConstants.discreetSosTaps,
  window: AppConstants.discreetSosWindow,
);

void main() {
  group('PressPattern for the power button (FR-2, UC-03, DECISIONS A5.9)', () {
    test('A5.9 3 presses within 3 seconds match on the third', () {
      expect(_pressAt(_powerButton(), [10000, 10400, 10800]), [
        false,
        false,
        true,
      ]);
    });

    test('A5.9 the third press exactly 3 seconds after the first matches', () {
      expect(_pressAt(_powerButton(), [10000, 11500, 13000]).last, true);
    });

    test('FR-2 a sequence that does not match starts nothing (UC-03 E2)', () {
      expect(
        _pressAt(_powerButton(), [10000, 11500, 13001]),
        everyElement(false),
      );
      expect(_pressAt(_powerButton(), [10000, 10400]), [false, false]);
    });

    test('A5.9 an old press drops out, and the newest 3 can still match', () {
      expect(_pressAt(_powerButton(), [0, 4000, 4500, 5000]), [
        false,
        false,
        false,
        true,
      ]);
    });

    test('A5.9 after a match, the count starts again', () {
      final pattern = _powerButton();

      expect(_pressAt(pattern, [0, 300, 600, 900, 1200]), [
        false,
        false,
        true,
        false,
        false,
      ]);
      expect(pattern.add(const Duration(milliseconds: 1500)), true);
    });
  });

  group('PressPattern for the discreet SOS (FR-3, D-038)', () {
    test('FR-3 3 taps within 1.5 seconds match on the third', () {
      expect(_pressAt(_discreetTaps(), [0, 250, 500]), [false, false, true]);
      expect(_pressAt(_discreetTaps(), [0, 750, 1500]).last, true);
    });

    test('FR-3 an incomplete or slower run of taps matches nothing', () {
      expect(_pressAt(_discreetTaps(), [0, 250]), [false, false]);
      expect(_pressAt(_discreetTaps(), [0, 750, 1501]), everyElement(false));
    });
  });

  test('PressPattern the number of presses and the window can be set', () {
    final pattern = PressPattern(
      presses: 2,
      window: const Duration(seconds: 1),
    );

    expect(_pressAt(pattern, [0, 1001, 1500]), [false, false, true]);
  });
}
