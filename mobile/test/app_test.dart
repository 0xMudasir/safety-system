import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:safetysystem/app.dart';
import 'package:safetysystem/features/account/domain/account_stage.dart';
import 'package:safetysystem/features/account/presentation/welcome_screen.dart';
import 'package:safetysystem/features/home/presentation/home_screen.dart';

import 'support/account_stage.dart';

void main() {
  testWidgets('OE-1 OE-2 FR-53 the app starts on SCR-01 Welcome when no one '
      'is signed in', (tester) async {
    await tester.pumpWidget(const ProviderScope(child: PingoApp()));
    await tester.pumpAndSettle();

    expect(find.byType(WelcomeScreen), findsOneWidget);
  });

  testWidgets('OE-1 OE-2 FR-53 the app starts on the Home screen (SCR-09) '
      'when the user is signed in', (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [accountAt(AccountStage.signedIn)],
        child: const PingoApp(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byType(HomeScreen), findsOneWidget);
  });
}
