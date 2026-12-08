import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:safetysystem/core/di/core_providers.dart';
import 'package:safetysystem/core/di/sync_providers.dart';
import 'package:safetysystem/features/account/auth_providers.dart';
import 'package:safetysystem/features/emergency/data/incident_store.dart';
import 'package:safetysystem/features/emergency/data/queued_incident_sync.dart';
import 'package:safetysystem/features/emergency/data/queued_safety_check_sync.dart';
import 'package:safetysystem/features/emergency/data/safe_audience_store.dart';
import 'package:safetysystem/features/emergency/data/safety_check_store.dart';
import 'package:safetysystem/features/emergency/domain/emergency_service.dart';
import 'package:safetysystem/features/emergency/domain/emergency_sources.dart';
import 'package:safetysystem/features/emergency/domain/incident.dart';
import 'package:safetysystem/features/emergency/domain/power_button_sos_service.dart';
import 'package:safetysystem/features/emergency/domain/safe_notice.dart';
import 'package:safetysystem/features/emergency/domain/safety_check_service.dart';
import 'package:safetysystem/features/emergency/presentation/localized_safe_texts.dart';
import 'package:safetysystem/features/emergency/presentation/safety_check_notification.dart';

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
    safeNotice: SafeNotice(
      connectivity: ref.watch(connectivityMonitorProvider),
      audience: SafeAudienceStore(ref.watch(appDatabaseProvider)),
      sms: ref.watch(smsSenderProvider),
      texts: const LocalizedSafeTexts(),
      logger: ref.watch(appLoggerProvider),
    ),
    location: ref.watch(locationSourceProvider),
    ids: ref.watch(idGeneratorProvider),
    clock: ref.watch(clockProvider),
    logger: ref.watch(appLoggerProvider),
  ),
);

final safetyCheckServiceProvider = Provider<SafetyCheckService>(
  (ref) => SafetyCheckService(
    auth: ref.watch(authServiceProvider),
    local: SafetyCheckStore(ref.watch(appDatabaseProvider)),
    sync: QueuedSafetyCheckSync(ref.watch(syncQueueProvider)),
    notice: SafetyCheckNotification(ref.watch(localNotificationsProvider)),
    emergencies: ref.watch(emergencyServiceProvider),
    ids: ref.watch(idGeneratorProvider),
    clock: ref.watch(clockProvider),
    logger: ref.watch(appLoggerProvider),
  ),
);

/// Power-button SOS on this phone (FR-2, D-037).
final powerButtonSosServiceProvider = Provider<PowerButtonSosService>(
  (ref) => PowerButtonSosService(
    button: ref.watch(powerButtonProvider),
    logger: ref.watch(appLoggerProvider),
  ),
);

/// Until C1 builds the alerts, a started emergency reaches no one.
final class _NoAlertsYet implements EmergencyCommunicator {
  const _NoAlertsYet();

  @override
  Future<void> emergencyStarted(Incident incident) async {}
}
