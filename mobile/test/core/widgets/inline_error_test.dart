import 'package:flutter_tabler_icons/flutter_tabler_icons.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:safetysystem/core/theme/app_colors.dart';
import 'package:safetysystem/core/widgets/inline_error.dart';

import '../../support/themed_app.dart';

const _message = "We couldn't sign you in. Check your email and password.";

void main() {
  group('Inline error (UI-5, D-027)', () {
    testWidgets('D-027 shows the message in black after an alert icon, never '
        'in red', (tester) async {
      await pumpThemed(tester, const InlineError(message: _message));

      final icon = tester.widget<Icon>(find.byIcon(TablerIcons.alert_circle));
      expect(icon.color, AppColors.ink);
      expect(
        tester.widget<Text>(find.text(_message)).style?.color,
        AppColors.ink,
      );
    });

    testWidgets('UI-5 screen readers announce it when it appears', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      await pumpThemed(tester, const InlineError(message: _message));

      expect(
        tester.getSemantics(find.text(_message)),
        isSemantics(isLiveRegion: true, label: _message),
      );
      semantics.dispose();
    });
  });
}
