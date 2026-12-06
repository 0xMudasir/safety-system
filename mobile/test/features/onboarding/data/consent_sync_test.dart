import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:safetysystem/core/database/app_database.dart';
import 'package:safetysystem/core/domain/enums.dart';
import 'package:safetysystem/core/network/api_request.dart';
import 'package:safetysystem/core/sync/queue_processor.dart';
import 'package:safetysystem/core/sync/queued_operation_store.dart';
import 'package:safetysystem/core/sync/sync_queue.dart';
import 'package:safetysystem/features/account/domain/account.dart';
import 'package:safetysystem/features/onboarding/data/consent_sync.dart';

import '../../../support/fake_backend.dart';
import '../../../support/fake_clock.dart';
import '../../../support/fake_connectivity_monitor.dart';
import '../../../support/fake_timers.dart';
import '../../../support/recording_logger.dart';

void main() {
  late AppDatabase database;
  late FakeBackend backend;
  late FakeConnectivityMonitor connectivity;
  late SyncQueue queue;

  setUp(() async {
    database = AppDatabase(NativeDatabase.memory());
    backend = FakeBackend();
    connectivity = FakeConnectivityMonitor(connected: false);
    final clock = FakeClock(DateTime.utc(2026, 12, 5, 9));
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
      startTimer: FakeTimers().start,
    );
    await queue.start();
  });
  tearDown(() async {
    await queue.dispose();
    await connectivity.close();
    await database.close();
  });

  group('ConsentSync (API-05, FR-44, FR-57)', () {
    test('API-05 the consent is queued as PUT /me/consent, with the time in '
        'UTC', () async {
      await ConsentSync(queue).send(
        'uid-1',
        AccountConsent(
          onboardingConfirmedAt: DateTime.utc(2026, 12, 5, 9, 30),
          profileBackupEnabled: false,
        ),
      );

      final row = await database.select(database.queuedOperations).getSingle();
      expect(row.id, consentOperationId('uid-1'));
      expect(row.type, OperationType.settingsChange);
      expect(row.priority, OperationPriority.normal);

      connectivity.connect();
      await queue.idle;
      final sent = backend.received.single;
      expect(sent.method, HttpMethod.put);
      expect(sent.path, '/me/consent');
      expect(sent.body, {
        'onboardingConfirmedAt': '2026-12-05T09:30:00.000Z',
        'profileBackupEnabled': false,
      });
    });

    test('FR-44 a newer consent replaces one still waiting, and each user '
        'has their own', () async {
      final consent = AccountConsent(
        onboardingConfirmedAt: DateTime.utc(2026, 12, 5, 9, 30),
        profileBackupEnabled: false,
      );
      final sync = ConsentSync(queue);

      await sync.send('uid-1', consent);
      await sync.send('uid-1', consent);
      await sync.send('uid-2', consent);

      final rows = await database.select(database.queuedOperations).get();
      expect(rows.map((row) => row.id), [
        consentOperationId('uid-1'),
        consentOperationId('uid-2'),
      ]);
    });
  });
}
