import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:safetysystem/core/di/core_providers.dart';
import 'package:safetysystem/core/di/sync_providers.dart';
import 'package:safetysystem/core/platform/sms_sender.dart';
import 'package:safetysystem/features/alerts/data/alert_store.dart';
import 'package:safetysystem/features/alerts/domain/alert_orchestrator.dart';
import 'package:safetysystem/features/alerts/domain/alert_sources.dart';
import 'package:safetysystem/features/emergency/domain/incident.dart';

/// The push alerts through the backend (FR-22).
final pushAlertChannelProvider = Provider<PushAlertChannel>(
  // TODO(C2): API-18 with the attempt ID and the latest location.
  (ref) => const _NoPushAlertsYet(),
);

/// The SMS alerts from the phone (FR-23).
final smsAlertChannelProvider = Provider<SmsAlertChannel>(
  // TODO(C3): the SMS with the location and a Google Maps link (CI-5).
  (ref) => const _NoSmsAlertsYet(),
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

/// Until C2 calls API-18, a push reaches no one.
final class _NoPushAlertsYet implements PushAlertChannel {
  const _NoPushAlertsYet();

  @override
  Future<List<PushAlertResult>> send(
    Incident incident, {
    required String attemptId,
  }) async => const [];
}

/// Until C3 writes the SMS, none can go, so the alerts wait as pending.
final class _NoSmsAlertsYet implements SmsAlertChannel {
  const _NoSmsAlertsYet();

  @override
  Future<bool> isAvailable() async => false;

  @override
  Future<SmsOutcome> send(Incident incident, AlertRecipient recipient) async =>
      SmsOutcome.failed;
}
