import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:safetysystem/core/di/core_providers.dart';
import 'package:safetysystem/core/domain/enums.dart';
import 'package:safetysystem/features/account/domain/account_stage.dart';
import 'package:safetysystem/features/journey/domain/destination.dart';
import 'package:safetysystem/features/journey/journey_providers.dart';
import 'package:safetysystem/features/journey/presentation/active_journey_controller.dart';

import '../../../support/account_harness.dart';
import '../../../support/account_stage.dart';
import '../../../support/fake_route_source.dart';

const _airUniversity = Destination(
  name: 'Air University',
  address: 'Islamabad Capital Territory, Pakistan',
  latitude: 33.7138,
  longitude: 73.0247,
);

void main() {
  late AccountHarness harness;
  late ProviderContainer container;

  setUp(() async {
    harness = AccountHarness();
    harness.auth.addAccount(email: testEmail, password: testPassword);
    harness.auth.restoreSignIn(testEmail);
    container = ProviderContainer(
      overrides: [
        ...harness.overrides,
        accountAt(AccountStage.signedIn),
        clockProvider.overrideWithValue(harness.clock),
      ],
    );
    await container.read(activeJourneyProvider.notifier).restore();
  });
  tearDown(() async {
    container.dispose();
    await harness.close();
  });

  Future<String> startJourney() async {
    final journey = await container
        .read(journeyServiceProvider)
        .start(_airUniversity, testRoute);
    await pumpEventQueue();
    return journey!.id;
  }

  group('ActiveJourneyController ending (FR-14)', () {
    test('FR-14 ends the journey going on, which then goes on no '
        'longer', () async {
      await startJourney();

      final ended = await container
          .read(activeJourneyProvider.notifier)
          .endJourney();
      await pumpEventQueue();

      expect(ended, isTrue);
      expect(container.read(activeJourneyProvider), isNull);
      expect(harness.journeySync.journeys.last.status, JourneyStatus.ended);
    });

    test('FR-14 with no journey going on, there is nothing to end', () async {
      final ended = await container
          .read(activeJourneyProvider.notifier)
          .endJourney();

      expect(ended, isTrue);
      expect(harness.journeySync.journeys, isEmpty);
    });

    test('FR-14 SCR-11 and Home read the journey going on, and nothing once '
        'it ends', () async {
      final journeyId = await startJourney();
      final overview = await container.read(journeyOverviewProvider.future);

      expect(overview?.id, journeyId);
      expect(overview?.destinationName, 'Air University');

      await container.read(activeJourneyProvider.notifier).endJourney();
      await pumpEventQueue();

      expect(await container.read(journeyOverviewProvider.future), isNull);
    });
  });
}
