import 'dart:async';

import 'package:flutter_tabler_icons/flutter_tabler_icons.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:safetysystem/core/theme/app_colors.dart';
import 'package:safetysystem/core/widgets/app_button.dart';
import 'package:safetysystem/core/widgets/app_dialog.dart';

import '../../support/themed_app.dart';

/// A screen with a button that opens the "End the emergency?" dialog and
/// records the choice made.
Future<List<String?>> _pumpDialogOpener(
  WidgetTester tester, {
  double textScale = 1,
}) async {
  final choices = <String?>[];
  await pumpThemed(
    tester,
    textScale: textScale,
    Builder(
      builder: (context) => AppButton(
        label: 'Open',
        onPressed: () => unawaited(
          showAppDialog<String>(
            context: context,
            builder: (context) => AppDialog(
              icon: TablerIcons.shield_check,
              iconColor: AppColors.safe,
              title: 'End the emergency?',
              message: "Your contacts will be told you're safe.",
              actions: [
                AppButton(
                  kind: AppButtonKind.outline,
                  label: 'Cancel',
                  onPressed: () => Navigator.pop(context, 'cancel'),
                ),
                AppButton(
                  kind: AppButtonKind.safe,
                  label: "Yes, I'm safe",
                  onPressed: () => Navigator.pop(context, 'safe'),
                ),
              ],
            ),
          ).then(choices.add),
        ),
      ),
    ),
  );
  await tester.tap(find.text('Open'));
  await tester.pumpAndSettle();
  return choices;
}

void main() {
  group('Dialog (SRS 4.5, UI-7)', () {
    testWidgets('SRS 4.5 a dialog shows its icon, title, message and the '
        'choices side by side, over a darkened screen', (tester) async {
      await _pumpDialogOpener(tester);

      expect(find.byIcon(TablerIcons.shield_check), findsOneWidget);
      expect(find.text('End the emergency?'), findsOneWidget);
      expect(
        find.text("Your contacts will be told you're safe."),
        findsOneWidget,
      );
      expect(
        tester.getCenter(find.text('Cancel')).dy,
        tester.getCenter(find.text("Yes, I'm safe")).dy,
      );
      final barrier = tester.widget<ModalBarrier>(
        find.byType(ModalBarrier).last,
      );
      expect(barrier.color, AppColors.scrim);
    });

    testWidgets('SRS 4.5 a choice closes the dialog and is returned', (
      tester,
    ) async {
      final choices = await _pumpDialogOpener(tester);

      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();

      expect(find.byType(AppDialog), findsNothing);
      expect(choices, ['cancel']);
    });

    testWidgets('UI-7 screen readers hear the title as a heading that names '
        'the dialog', (tester) async {
      final semantics = tester.ensureSemantics();
      await _pumpDialogOpener(tester);

      expect(
        tester.getSemantics(find.text('End the emergency?')),
        isSemantics(
          label: 'End the emergency?',
          isHeader: true,
          namesRoute: true,
        ),
      );
      semantics.dispose();
    });

    testWidgets('UI-3 on a small phone at twice the text size the dialog '
        'scrolls to its choices instead of overflowing', (tester) async {
      tester.view
        ..physicalSize = const Size(640, 960)
        ..devicePixelRatio = 2;
      addTearDown(tester.view.reset);
      await _pumpDialogOpener(tester, textScale: 2);

      expect(tester.takeException(), isNull);
      await tester.scrollUntilVisible(
        find.text("Yes, I'm safe"),
        100,
        scrollable: find.descendant(
          of: find.byType(AppDialog),
          matching: find.byType(Scrollable),
        ),
      );
      expect(find.text("Yes, I'm safe").hitTestable(), findsOneWidget);
    });
  });
}
