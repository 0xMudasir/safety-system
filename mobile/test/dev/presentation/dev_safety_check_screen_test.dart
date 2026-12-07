import 'dart:ui';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:safetysystem/app.dart';
import 'package:safetysystem/core/di/core_providers.dart';
import 'package:safetysystem/core/domain/enums.dart';
import 'package:safetysystem/core/routing/app_route.dart';
import 'package:safetysystem/core/routing/app_router.dart';
import 'package:safetysystem/dev/dev_safety_check.dart';
import 'package:safetysystem/features/emergency/presentation/safety_check_screen.dart';
import 'package:safetysystem/features/home/presentation/home_screen.dart';

import '../../support/account_app.dart';
import '../../support/account_harness.dart';
import '../../support/fake_timers.dart';

void main() {
  late AccountHarness harness;

  setUp(() => harness = AccountHarness());
  tearDown(() => harness.close());

  group('Safety check trigger (E3, debug builds only)', () {
    testWidgets('E3 the trigger goes Home, then starts a risk_threshold check '
        'after its wait', (tester) async {
      tester.view
        ..physicalSize = const Size(1080, 2340)
        ..devicePixelRatio = 3;
      addTearDown(tester.view.reset);
      final user = harness.auth.addAccount(
        email: testEmail,
        password: testPassword,
      );
      harness.backend.addProfile(user);
      await harness.confirmOnboardingHere(user.id);
      await harness.service.signIn(email: testEmail, password: testPassword);
      final app = AccountApp(
        tester,
        harness,
        overrides: [timerStarterProvider.overrideWithValue(FakeTimers().start)],
      );
      await app.start();
      await app.restore();
      ProviderScope.containerOf(tester.element(find.byType(PingoApp)))
          .read(routerProvider)
          .go(AppRoute.devSafetyCheck.path);
      await tester.pumpAndSettle();

      await app.tapButton(DevSafetyCheck.start);
      expect(find.byType(HomeScreen), findsOneWidget);
      await tester.pump(DevSafetyCheck.wait);
      await tester.pumpAndSettle();

      expect(find.byType(SafetyCheckScreen), findsOneWidget);
      expect(
        harness.safetyCheckSync.riskEvents.single.reason,
        RiskEventReason.riskThreshold,
      );
    });
  });
}
