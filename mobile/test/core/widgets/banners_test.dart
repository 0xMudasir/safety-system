import 'package:flutter_tabler_icons/flutter_tabler_icons.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:safetysystem/core/theme/app_colors.dart';
import 'package:safetysystem/core/theme/app_dimensions.dart';
import 'package:safetysystem/core/widgets/banners.dart';

import '../../support/themed_app.dart';

void main() {
  group('Banners (UI-1, FR-42)', () {
    testWidgets('UI-1 a note is grey with its icon and message', (
      tester,
    ) async {
      await pumpThemed(
        tester,
        const NoteBanner(
          icon: TablerIcons.alert_circle,
          message:
              "If you forget the passphrase, the backup can't be restored.",
        ),
      );

      expect(find.byIcon(TablerIcons.alert_circle), findsOneWidget);
      final box = tester.widget<DecoratedBox>(
        find
            .descendant(
              of: find.byType(NoteBanner),
              matching: find.byType(DecoratedBox),
            )
            .first,
      );
      expect((box.decoration as BoxDecoration).color, AppColors.subtle);
    });

    testWidgets('UI-5 a note that appears after an action is announced; a '
        'note that is always there is not', (tester) async {
      final semantics = tester.ensureSemantics();
      for (final announce in [false, true]) {
        await pumpThemed(
          tester,
          NoteBanner(
            icon: TablerIcons.mail_check,
            message: 'We sent a reset link to your email.',
            announce: announce,
          ),
        );

        expect(
          tester.getSemantics(find.text('We sent a reset link to your email.')),
          isSemantics(
            label: 'We sent a reset link to your email.',
            isLiveRegion: announce,
          ),
          reason: 'announce: $announce',
        );
      }
      semantics.dispose();
    });

    testWidgets('FR-42 the offline strip is dark, shows the no-connection '
        'icon, and screen readers announce it when it appears', (tester) async {
      final semantics = tester.ensureSemantics();
      await pumpThemed(
        tester,
        const OfflineBanner(
          message: "You're offline. Monitoring continues on your phone.",
        ),
      );

      expect(find.byIcon(TablerIcons.wifi_off), findsOneWidget);
      expect(
        tester.getSize(find.byType(OfflineBanner)).height,
        AppSizes.offlineStripHeight,
      );
      expect(
        tester.getSemantics(
          find.text("You're offline. Monitoring continues on your phone."),
        ),
        isSemantics(isLiveRegion: true),
      );
      semantics.dispose();
    });
  });
}
