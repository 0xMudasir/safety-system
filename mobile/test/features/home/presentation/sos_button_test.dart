import 'package:flutter/gestures.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:safetysystem/core/l10n/app_language.dart';
import 'package:safetysystem/core/l10n/generated/app_localizations.dart';
import 'package:safetysystem/core/theme/app_colors.dart';
import 'package:safetysystem/features/home/presentation/sos_button.dart';

import '../../../support/themed_app.dart';

final _english = lookupAppLocalizations(AppLanguage.english.locale);

/// What the button paints around itself.
Finder _ring() => find.descendant(
  of: find.byType(SosButton),
  matching: find.byType(CustomPaint),
);

/// The light red ring under the large button. A paint keeps its colour less
/// precisely, so the colours are compared as ARGB values.
bool _tintedRing(Symbol method, List<dynamic> arguments) =>
    method == #drawOval &&
    (arguments[1] as Paint).color.toARGB32() ==
        AppColors.emergencyTint.toARGB32();

void main() {
  group('SosButton (FR-1, SRS 4.5)', () {
    testWidgets('SRS 4.5 the large SOS on Home sits in a light red ring and '
        'says to hold it', (tester) async {
      await pumpThemed(tester, SosButton(onActivate: () {}));

      expect(_ring(), paints..something(_tintedRing));
      expect(find.text(_english.sosButton), findsOneWidget);
      expect(find.text(_english.sosHold), findsOneWidget);
    });

    testWidgets('SRS 4.5 the small SOS on Active journey says "SOS" alone, '
        'with no ring until it is held', (tester) async {
      await pumpThemed(
        tester,
        SosButton(onActivate: () {}, size: SosButtonSize.small),
      );

      expect(_ring(), isNot(paints..something(_tintedRing)));
      expect(_ring(), isNot(paints..arc(color: AppColors.emergency)));
      expect(find.text(_english.sosButton), findsOneWidget);
      expect(find.text(_english.sosHold), findsNothing);

      final finger = await tester.startGesture(
        tester.getCenter(find.byType(SosButton)),
      );
      await tester.pump(kPressTimeout);
      await tester.pump(const Duration(milliseconds: 500));

      expect(_ring(), paints..arc(color: AppColors.emergency));
      expect(_ring(), isNot(paints..something(_tintedRing)));
      await finger.up();
    });
  });
}
