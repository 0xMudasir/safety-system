import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:safetysystem/core/database/app_database.dart';
import 'package:safetysystem/core/domain/enums.dart';
import 'package:safetysystem/core/network/api_request.dart';
import 'package:safetysystem/core/sync/queue_processor.dart';
import 'package:safetysystem/core/sync/queued_operation_store.dart';
import 'package:safetysystem/core/sync/sync_queue.dart';
import 'package:safetysystem/features/emergency/data/queued_safety_check_sync.dart';
import 'package:safetysystem/features/emergency/domain/safety_check.dart';
import 'package:safetysystem/features/journey/data/journey_store.dart';
import 'package:safetysystem/features/journey/data/queued_journey_sync.dart';
import 'package:safetysystem/features/journey/domain/destination.dart';
import 'package:safetysystem/features/journey/domain/journey_service.dart';

import '../../support/counting_ids.dart';
import '../../support/fake_auth_service.dart';
import '../../support/fake_backend.dart';
import '../../support/fake_clock.dart';
import '../../support/fake_connectivity_monitor.dart';
import '../../support/fake_location_source.dart';
import '../../support/fake_route_source.dart';
import '../../support/recording_logger.dart';

const _airUniversity = Destination(
  name: 'Air University',
  address: 'Islamabad Capital Territory, Pakistan',
  latitude: 33.7138,
  longitude: 73.0247,
);

/// J5 done when: a journey made offline syncs its summary by itself when
/// internet returns. The real queue, journey store and service, with a fake
/// backend.
void main() {
  late AppDatabase database;
  late FakeConnectivityMonitor connectivity;
  late FakeBackend backend;
  late FakeClock clock;
  late SyncQueue queue;
  late JourneyService journeys;

  setUp(() async {
    database = AppDatabase(NativeDatabase.memory());
    connectivity = FakeConnectivityMonitor(connected: false);
    backend = FakeBackend();
    clock = FakeClock(DateTime.utc(2026, 12, 10, 17, 30));
    final logger = RecordingLogger();
    final store = QueuedOperationStore(database);
    queue = SyncQueue(
      store: store,
      processor: QueueProcessor(
        store: store,
        apiClient: backend,
        clock: clock,
        logger: logger,
      ),
      connectivity: connectivity,
      clock: clock,
      logger: logger,
    );
    await queue.start();
    const email = 'ayesha.khan@example.com';
    journeys = JourneyService(
      auth: FakeAuthService()
        ..addAccount(email: email, password: 'safe-journey-26')
        ..restoreSignIn(email),
      local: JourneyStore(database),
      routes: FakeRouteSource(),
      location: FakeLocationSource(),
      sync: QueuedJourneySync(queue),
      ids: CountingIds('journey'),
      clock: clock,
      logger: logger,
    );
  });
  tearDown(() async {
    await queue.dispose();
    await connectivity.close();
    await database.close();
  });

  /// The safety check of a route deviation on the journey [journeyId],
  /// answered "I'm safe", queued as journey monitoring and SCR-12 queue it.
  Future<void> answeredCheck(String journeyId) async {
    final checks = QueuedSafetyCheckSync(queue);
    final check = SafetyCheck(
      id: 'check-1',
      reason: RiskEventReason.routeDeviation,
      journeyId: journeyId,
      occurredAt: clock.now(),
    );
    await checks.putRiskEvent(check);
    clock.advance(const Duration(seconds: 20));
    await checks.putRiskEvent(
      check.closedAs(SafetyCheckOutcome.safe, respondedAt: clock.now()),
    );
  }

  Future<void> reconnect() async {
    connectivity.connect();
    await pumpEventQueue();
    await queue.idle;
  }

  group('A journey made offline (FR-14, FR-20, FR-21, PER-6, REL-5)', () {
    test('FR-21 PER-6 its summary, ended, then its safety check, reach the '
        'backend by themselves as soon as internet returns', () async {
      final journey = (await journeys.start(_airUniversity, testRoute))!;
      clock.advance(const Duration(minutes: 5));
      await answeredCheck(journey.id);
      clock.advance(const Duration(minutes: 15));
      await journeys.end(journey.id);
      await queue.idle;
      expect(backend.received, isEmpty);

      await reconnect();

      expect(backend.receivedPaths, [
        '/journeys/journey-1',
        '/risk-events/check-1',
      ]);
      expect(backend.records['/journeys/journey-1'], {
        'destinationName': 'Air University',
        'destinationLatitude': 33.7138,
        'destinationLongitude': 73.0247,
        'startedAt': '2026-12-10T17:30:00.000Z',
        'endedAt': '2026-12-10T17:50:20.000Z',
        'status': 'ended',
      });
      expect(
        backend.records['/risk-events/check-1'],
        containsPair('outcome', 'safe'),
      );
      expect(await database.select(database.queuedOperations).get(), isEmpty);
    });

    test('FR-21 a journey whose start was sent, then ended offline, sends '
        'its end when internet returns', () async {
      connectivity.connect();
      final journey = (await journeys.start(_airUniversity, testRoute))!;
      await queue.idle;
      connectivity.disconnect();
      clock.advance(const Duration(minutes: 20));
      await answeredCheck(journey.id);

      await journeys.end(journey.id);
      await queue.idle;
      expect(backend.receivedPaths, ['/journeys/journey-1']);

      await reconnect();

      expect(backend.receivedPaths, [
        '/journeys/journey-1',
        '/risk-events/check-1',
        '/journeys/journey-1',
      ]);
      expect(backend.received.last.method, HttpMethod.put);
      expect(
        backend.records['/journeys/journey-1'],
        containsPair('status', 'ended'),
      );
    });

    test('REL-5 FR-21 a send that fails stays queued and goes again, with '
        'no duplicate', () async {
      final journey = (await journeys.start(_airUniversity, testRoute))!;
      await journeys.end(journey.id);
      backend.unreachable = true;

      await reconnect();
      expect(backend.received, isEmpty);
      backend.unreachable = false;
      connectivity.disconnect();
      await reconnect();

      expect(backend.receivedPaths, ['/journeys/journey-1']);
      expect(
        backend.records['/journeys/journey-1'],
        containsPair('status', 'ended'),
      );
    });
  });
}
