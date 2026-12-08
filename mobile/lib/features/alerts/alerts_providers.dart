import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:safetysystem/core/di/core_providers.dart';
import 'package:safetysystem/core/di/sync_providers.dart';
import 'package:safetysystem/core/platform/sms_sender.dart';
import 'package:safetysystem/features/alerts/data/alert_store.dart';
import 'package:safetysystem/features/alerts/data/emergencies_api.dart';
import 'package:safetysystem/features/alerts/data/push_alert_api.dart';
import 'package:safetysystem/features/alerts/domain/alert_orchestrator.dart';
import 'package:safetysystem/features/alerts/domain/alert_sources.dart';
import 'package:safetysystem/features/alerts/domain/received_emergency.dart';
import 'package:safetysystem/features/emergency/domain/incident.dart';

/// The push alerts through the backend (FR-22, API-18).
final pushAlertChannelProvider = Provider<PushAlertChannel>(
  (ref) => PushAlertApi(ref.watch(apiClientProvider)),
);

/// The SMS alerts from the phone (FR-23).
final smsAlertChannelProvider = Provider<SmsAlertChannel>(
  // TODO(C3): the SMS with the location and a Google Maps link (CI-5).
  (ref) => const _NoSmsAlertsYet(),
);

/// What SCR-20 shows of an emergency this user was alerted to (API-21).
final receivedEmergencyReaderProvider = Provider<ReceivedEmergencyReader>(
  (ref) => ReceivedEmergencyReader(
    emergencies: EmergenciesApi(ref.watch(apiClientProvider)),
    logger: ref.watch(appLoggerProvider),
  ),
);

/// Alerts the contacts selected for SOS sharing when an emergency starts
/// (FR-22, FR-23, FR-26).
final alertOrchestratorProvider = Provider<AlertOrchestrator>(
  (ref) => AlertOrchestrator(
    local: AlertStore(ref.watch(appDatabaseProvider)),
    connectivity: ref.watch(connectivityMonitorProvider),
    push: ref.watch(pushAlertChannelProvider),
    sms: ref.watch(smsAlertChannelProvider),
    ids: ref.watch(idGeneratorProvider),
    clock: ref.watch(clockProvider),
    logger: ref.watch(appLoggerProvider),
  ),
);

/// Until C3 writes the SMS, none can go, so the alerts wait as pending.
final class _NoSmsAlertsYet implements SmsAlertChannel {
  const _NoSmsAlertsYet();

  @override
  Future<bool> isAvailable() async => false;

  @override
  Future<SmsOutcome> send(Incident incident, AlertRecipient recipient) async =>
      SmsOutcome.failed;
}
