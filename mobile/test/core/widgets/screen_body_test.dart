import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:safetysystem/core/l10n/app_language.dart';
import 'package:safetysystem/core/l10n/generated/app_localizations.dart';
import 'package:safetysystem/core/theme/app_dimensions.dart';
import 'package:safetysystem/core/theme/app_theme.dart';
import 'package:safetysystem/core/widgets/app_button.dart';
import 'package:safetysystem/core/widgets/screen_body.dart';
import 'package:safetysystem/core/widgets/screen_heading.dart';

/// [body] as a whole screen of [size], with a header.
Future<void> _pumpScreen(
  WidgetTester tester,
  Widget body, {
  Size size = const Size(360, 780),
  double textScale = 1,
}) async {
  tester.view
    ..physicalSize = size
    ..devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    MaterialApp(
      theme: buildAppTheme(),
      locale: AppLanguage.english.locale,
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      builder: (context, app) => MediaQuery(
        data: MediaQuery.of(context)
            .copyWith(textScaler: TextScaler.linear(textScale)),
        child: app!,
      ),
      home: Scaffold(appBar: AppBar(), body: body),
    ),
  );
}

ScreenBody _body() => ScreenBody(
  content: [
    const ScreenHeading('Welcome back'),
    for (var line = 0; line < 3; line++) const Text('Sign in to continue.'),
  ],
  actions: [AppButton(label: 'Sign in', onPressed: () {})],
);

void main() {
  group('Screen body (UI-3, UI-7)', () {
    testWidgets('UI-3 the buttons stay at the bottom of the screen', (
      tester,
    ) async {
      await _pumpScreen(tester, _body());

      expect(
        tester.getBottomLeft(find.byType(AppButton)).dy,
        780 - AppSpacing.screen,
      );
      expect(
        tester.getTopLeft(find.byType(ScreenHeading)),
        const Offset(AppSpacing.screen, kToolbarHeight + AppSpacing.screen),
      );
    });

    testWidgets('UI-1 a screen that starts with its explanation starts '
        'closer to the header, as SCR-07 does', (tester) async {
      await _pumpScreen(
        tester,
        const ScreenBody(
          contentTopPadding: AppSpacing.lg,
          content: [ScreenHeading('Before you start')],
          actions: [],
        ),
      );

      expect(
        tester.getTopLeft(find.byType(ScreenHeading)).dy,
        kToolbarHeight + AppSpacing.lg,
      );
    });

    testWidgets('UI-7 at a large text size the content and buttons scroll '
        'together instead of clipping', (tester) async {
      await _pumpScreen(
        tester,
        _body(),
        size: const Size(320, 400),
        textScale: 3,
      );

      expect(tester.takeException(), isNull);
      await tester.scrollUntilVisible(
        find.byType(AppButton),
        100,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.pumpAndSettle();
      expect(
        tester.getBottomLeft(find.byType(AppButton)).dy,
        lessThanOrEqualTo(400 - AppSpacing.screen),
      );
    });

    testWidgets('UI-7 screen readers can jump to the heading', (tester) async {
      final semantics = tester.ensureSemantics();
      await _pumpScreen(tester, _body());

      expect(
        tester.getSemantics(find.text('Welcome back')),
        isSemantics(label: 'Welcome back', isHeader: true),
      );
      semantics.dispose();
    });
  });
}
