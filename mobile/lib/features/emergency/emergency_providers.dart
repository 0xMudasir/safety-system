import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:safetysystem/core/di/core_providers.dart';
import 'package:safetysystem/core/di/sync_providers.dart';
import 'package:safetysystem/features/account/auth_providers.dart';
import 'package:safetysystem/features/emergency/data/incident_store.dart';
import 'package:safetysystem/features/emergency/data/queued_incident_sync.dart';
import 'package:safetysystem/features/emergency/domain/emergency_service.dart';
import 'package:safetysystem/features/emergency/domain/emergency_sources.dart';
import 'package:safetysystem/features/emergency/domain/incident.dart';

/// The hand-over from M1 to M4 (FR-22, FR-23).
final emergencyCommunicatorProvider = Provider<EmergencyCommunicator>(
  // TODO(C1): the alert orchestration, which tells the trusted contacts.
  (ref) => const _NoAlertsYet(),
);

final emergencyServiceProvider = Provider<EmergencyService>(
  (ref) => EmergencyService(
    auth: ref.watch(authServiceProvider),
    local: IncidentStore(ref.watch(appDatabaseProvider)),
    sync: QueuedIncidentSync(ref.watch(syncQueueProvider)),
    communicator: ref.watch(emergencyCommunicatorProvider),
    location: ref.watch(locationSourceProvider),
    ids: ref.watch(idGeneratorProvider),
    clock: ref.watch(clockProvider),
    logger: ref.watch(appLoggerProvider),
  ),
);

/// Until C1 builds the alerts, a started emergency reaches no one.
final class _NoAlertsYet implements EmergencyCommunicator {
  const _NoAlertsYet();

  @override
  Future<void> emergencyStarted(Incident incident) async {}
}
