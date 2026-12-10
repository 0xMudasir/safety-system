import 'dart:ui';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:safetysystem/app.dart';
import 'package:safetysystem/core/di/core_providers.dart';
import 'package:safetysystem/core/platform/location_source.dart';
import 'package:safetysystem/core/routing/app_route.dart';
import 'package:safetysystem/core/routing/app_router.dart';
import 'package:safetysystem/dev/dev_journey_trail.dart';
import 'package:safetysystem/features/journey/domain/destination.dart';
import 'package:safetysystem/features/journey/journey_providers.dart';

import '../../support/account_app.dart';
import '../../support/account_harness.dart';
import '../../support/fake_route_source.dart';
import '../../support/fake_timers.dart';

void main() {
  late AccountHarness harness;

  setUp(() => harness = AccountHarness());
  tearDown(() => harness.close());

  Future<ProviderContainer> openTrail(WidgetTester tester) async {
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
    final container = ProviderScope.containerOf(
      tester.element(find.byType(PingoApp)),
    );
    container.read(routerProvider).go(AppRoute.devJourney.path);
    await tester.pumpAndSettle();
    return container;
  }

  group('Journey trail (J3, PER-2, debug builds only)', () {
    testWidgets('says when no journey goes on', (tester) async {
      await openTrail(tester);

      expect(find.text(DevJourneyTrail.title), findsOneWidget);
      expect(find.text(DevJourneyTrail.noJourney), findsOneWidget);
    });

    testWidgets('PER-2 shows the points kept for the journey going on, '
        'again on Refresh', (tester) async {
      final container = await openTrail(tester);

      final journeys = container.read(journeyServiceProvider);
      final journey = (await journeys.start(
        const Destination(
          name: 'Air University',
          address: 'Islamabad Capital Territory, Pakistan',
          latitude: 33.7138,
          longitude: 73.0247,
        ),
        testRoute,
      ))!;
      await tester.pumpAndSettle();
      expect(find.text('Points kept: 1'), findsOneWidget);
      expect(find.text('Gaps over 30 s: 0'), findsOneWidget);
      expect(find.text('On the route: yes'), findsOneWidget);
      expect(find.text('Left: 4328 m'), findsOneWidget);

      final first = harness.location.fix!;
      harness.location.fix = LocationFix(
        latitude: first.latitude,
        longitude: first.longitude,
        accuracyMeters: first.accuracyMeters,
        recordedAt: first.recordedAt.add(const Duration(seconds: 15)),
      );
      await journeys.recordLocation(journey.id);
      await tester.tap(find.text(DevJourneyTrail.refresh));
      await tester.pumpAndSettle();

      expect(find.text('Points kept: 2'), findsOneWidget);
      expect(find.text('Largest gap: 15 s'), findsOneWidget);
    });
  });
}
