import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:safetysystem/app.dart';
import 'package:safetysystem/core/platform/phone_access.dart';
import 'package:safetysystem/features/account/domain/account_stage.dart';
import 'package:safetysystem/features/account/presentation/welcome_screen.dart';
import 'package:safetysystem/features/home/presentation/home_screen.dart';
import 'package:safetysystem/features/onboarding/domain/access_check.dart';
import 'package:safetysystem/features/onboarding/presentation/app_blocked_screen.dart';
import 'package:safetysystem/features/onboarding/presentation/before_you_start_screen.dart';

import 'support/account_stage.dart';

Future<void> _startSignedIn(WidgetTester tester, AccessCheck check) async {
  await tester.pumpWidget(
    ProviderScope(
      overrides: [accountAt(AccountStage.signedIn), accessAt(check)],
      child: const PingoApp(),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('OE-1 OE-2 FR-53 the app starts on SCR-01 Welcome when no one '
      'is signed in', (tester) async {
    await tester.pumpWidget(const ProviderScope(child: PingoApp()));
    await tester.pumpAndSettle();

    expect(find.byType(WelcomeScreen), findsOneWidget);
  });

  testWidgets('OE-1 OE-2 FR-53 the app starts on the Home screen (SCR-09) '
      'when the user is signed in and every item is on', (tester) async {
    await _startSignedIn(tester, accessCheck());

    expect(find.byType(HomeScreen), findsOneWidget);
  });

  testWidgets('UC-01 5a the app starts on SCR-07 Before you start until the '
      'user finishes onboarding on this phone', (tester) async {
    await _startSignedIn(tester, accessCheck(onboardingConfirmed: false));

    expect(find.byType(BeforeYouStartScreen), findsOneWidget);
  });

  testWidgets('FR-55 UC-14 E1 the app starts on SCR-08 App blocked when an '
      'item was turned off', (tester) async {
    await _startSignedIn(
      tester,
      accessCheck(
        statuses: {
          RequiredAccess.location: AccessStatus.granted,
          RequiredAccess.microphone: AccessStatus.denied,
        },
      ),
    );

    expect(find.byType(AppBlockedScreen), findsOneWidget);
  });
}
