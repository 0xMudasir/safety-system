import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:safetysystem/app.dart';
import 'package:safetysystem/core/routing/app_route.dart';
import 'package:safetysystem/core/routing/app_router.dart';
import 'package:safetysystem/core/widgets/app_button.dart';
import 'package:safetysystem/core/widgets/app_card.dart';
import 'package:safetysystem/core/widgets/app_dialog.dart';
import 'package:safetysystem/core/widgets/app_header.dart';
import 'package:safetysystem/core/widgets/app_navigation_bar.dart';
import 'package:safetysystem/core/widgets/app_radio.dart';
import 'package:safetysystem/core/widgets/app_switch.dart';
import 'package:safetysystem/core/widgets/app_text_field.dart';
import 'package:safetysystem/core/widgets/banners.dart';
import 'package:safetysystem/core/widgets/emphasis_text.dart';
import 'package:safetysystem/core/widgets/icon_tile.dart';
import 'package:safetysystem/core/widgets/initials_avatar.dart';
import 'package:safetysystem/core/widgets/inline_error.dart';
import 'package:safetysystem/core/widgets/prompt_link.dart';
import 'package:safetysystem/core/widgets/screen_heading.dart';
import 'package:safetysystem/core/widgets/status_chip.dart';
import 'package:safetysystem/core/widgets/status_mark.dart';
import 'package:safetysystem/dev/gallery_samples.dart';
import 'package:safetysystem/dev/presentation/widget_gallery_screen.dart';

/// Opens the gallery through the app's own router, on a screen tall enough to
/// show all of it at once.
Future<void> _openGallery(WidgetTester tester) async {
  tester.view
    ..devicePixelRatio = 1
    ..physicalSize = const Size(400, 5200);
  addTearDown(tester.view.reset);
  final container = ProviderContainer();
  addTearDown(container.dispose);
  await tester.pumpWidget(
    UncontrolledProviderScope(container: container, child: const PingoApp()),
  );
  container.read(routerProvider).go(AppRoute.widgetGallery.path);
  await tester.pumpAndSettle();
  final gallery = tester.state<ScrollableState>(
    find
        .descendant(
          of: find.byType(SingleChildScrollView),
          matching: find.byType(Scrollable),
        )
        .first,
  );
  expect(gallery.position.maxScrollExtent, 0, reason: 'All of it is shown.');
}

void main() {
  group('Widget gallery (F2, UI-1, UI-7)', () {
    testWidgets('UI-1 the gallery opens at /dev/widgets in development builds '
        'and shows every shared widget', (tester) async {
      await _openGallery(tester);

      expect(find.byType(WidgetGalleryScreen), findsOneWidget);
      for (final type in [
        AppButton,
        AppTextField,
        StatusChip,
        AppHeader,
        AppNavigationBar,
        AppListCard,
        AppListRow,
        RowChevron,
        AppSwitch,
        AppRadio,
        InitialsAvatar,
        IconTile,
        StatusMark,
        NoteBanner,
        OfflineBanner,
        ScreenHeading,
        EmphasisText,
        InlineError,
        PromptLink,
      ]) {
        expect(find.byType(type), findsWidgets, reason: '$type');
      }

      await tester.tap(find.text(GallerySamples.showDialog));
      await tester.pumpAndSettle();
      expect(find.byType(AppDialog), findsOneWidget);
    });

    testWidgets('UI-7 every control is large enough to tap and has a label '
        'for screen readers', (tester) async {
      final semantics = tester.ensureSemantics();
      await _openGallery(tester);

      await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
      await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
      semantics.dispose();
    });

    testWidgets('UI-7 text stands out clearly from its background', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      await _openGallery(tester);

      await expectLater(tester, meetsGuideline(textContrastGuideline));
      semantics.dispose();
    });

    testWidgets('UI-1 the gallery is not one of the app screens a user can '
        'reach: the app starts on Welcome', (tester) async {
      await tester.pumpWidget(const ProviderScope(child: PingoApp()));
      await tester.pumpAndSettle();

      expect(find.byType(WidgetGalleryScreen), findsNothing);
      final router =
          tester.widget<MaterialApp>(find.byType(MaterialApp)).routerConfig!
              as GoRouter;
      expect(router.state.uri.path, AppRoute.welcome.path);
    });
  });
}
