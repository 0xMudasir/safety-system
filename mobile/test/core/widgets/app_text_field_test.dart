import 'package:flutter_tabler_icons/flutter_tabler_icons.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:safetysystem/core/l10n/app_language.dart';
import 'package:safetysystem/core/theme/app_colors.dart';
import 'package:safetysystem/core/theme/app_dimensions.dart';
import 'package:safetysystem/core/widgets/app_text_field.dart';

import '../../support/themed_app.dart';

OutlineInputBorder _border(WidgetTester tester) =>
    tester.widget<TextField>(find.byType(TextField)).decoration!.enabledBorder!
        as OutlineInputBorder;

bool _obscured(WidgetTester tester) =>
    tester.widget<EditableText>(find.byType(EditableText)).obscureText;

void main() {
  group('Text fields (UI-1, UI-7)', () {
    testWidgets('UI-7 the label shows above the field and is read with it', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      await pumpThemed(
        tester,
        const AppTextField(label: 'Email', icon: TablerIcons.mail),
      );

      expect(
        tester.getTopLeft(find.text('Email')).dy,
        lessThan(tester.getTopLeft(find.byType(TextField)).dy),
      );
      expect(
        tester.getSemantics(find.byType(TextField)),
        isSemantics(label: 'Email', isTextField: true),
      );
      expect(
        tester.getSize(find.byType(TextField)).height,
        greaterThanOrEqualTo(AppSizes.fieldHeight),
      );
      semantics.dispose();
    });

    testWidgets('UI-7 a password stays hidden until the eye button shows it, '
        'and the button says what it does', (tester) async {
      await pumpThemed(
        tester,
        const AppTextField(
          label: 'Password',
          icon: TablerIcons.lock,
          isPassword: true,
        ),
      );

      expect(_obscured(tester), isTrue);
      expect(find.byTooltip('Show password'), findsOneWidget);

      await tester.tap(find.byIcon(TablerIcons.eye));
      await tester.pump();

      expect(_obscured(tester), isFalse);
      expect(find.byTooltip('Hide password'), findsOneWidget);
    });

    testWidgets("UI-6 the eye button's label is in Urdu when the app is", (
      tester,
    ) async {
      await pumpThemed(
        tester,
        const AppTextField(
          label: 'Password',
          icon: TablerIcons.lock,
          isPassword: true,
        ),
        language: AppLanguage.urdu,
      );

      expect(find.byTooltip('پاس ورڈ دکھائیں'), findsOneWidget);
    });

    testWidgets('UI-1 help shows under the field while there is no error', (
      tester,
    ) async {
      await pumpThemed(
        tester,
        const AppTextField(
          label: 'Phone number',
          icon: TablerIcons.phone,
          helperText: 'Used for SMS alerts.',
        ),
      );

      expect(find.text('Used for SMS alerts.'), findsOneWidget);
      expect(find.byIcon(TablerIcons.alert_circle), findsNothing);
      expect(_border(tester).borderSide.color, AppColors.fieldBorder);
    });

    testWidgets('D-027 an error turns the border black and thicker and shows '
        'the message with an alert icon, never in red', (tester) async {
      await pumpThemed(
        tester,
        const AppTextField(
          label: 'Email',
          icon: TablerIcons.mail,
          helperText: 'Used to sign in.',
          errorText: 'Enter an email address.',
        ),
      );

      expect(find.text('Enter an email address.'), findsOneWidget);
      expect(find.text('Used to sign in.'), findsNothing);
      expect(find.byIcon(TablerIcons.alert_circle), findsOneWidget);
      expect(_border(tester).borderSide.color, AppColors.ink);
      expect(_border(tester).borderSide.width, AppSizes.controlBorder);
      final message = tester.widget<Text>(find.text('Enter an email address.'));
      expect(message.style?.color, AppColors.ink);
    });

    testWidgets('SCR-06 a read-only field shows its value but cannot be '
        'changed', (tester) async {
      final email = TextEditingController(text: 'ayesha@example.com');
      addTearDown(email.dispose);
      await pumpThemed(
        tester,
        AppTextField(
          label: 'Email',
          icon: TablerIcons.mail,
          controller: email,
          readOnly: true,
        ),
      );

      expect(find.text('ayesha@example.com'), findsOneWidget);
      expect(
        tester.widget<EditableText>(find.byType(EditableText)).readOnly,
        isTrue,
      );
      await tester.enterText(find.byType(TextField), 'someone@example.com');
      expect(email.text, 'ayesha@example.com');
    });

    testWidgets("UI-7 the keyboard's action key sends the form", (
      tester,
    ) async {
      final submitted = <String>[];
      await pumpThemed(
        tester,
        AppTextField(
          label: 'Password',
          icon: TablerIcons.lock,
          textInputAction: TextInputAction.done,
          onSubmitted: submitted.add,
        ),
      );

      await tester.enterText(find.byType(TextField), 'safe-journey-26');
      await tester.testTextInput.receiveAction(TextInputAction.done);

      expect(submitted, ['safe-journey-26']);
    });
  });
}
