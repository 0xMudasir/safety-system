import 'package:safetysystem/features/alerts/domain/alert_sources.dart';
import 'package:safetysystem/features/alerts/domain/emergency_alert.dart';

/// Stands in for the queue of SMS alert results for the backend (API-19):
/// keeps each one in order.
final class RecordingAlertSync implements AlertSync {
  /// Every result queued, in order.
  final queued = <EmergencyAlert>[];

  /// Each queueing throws, as when the database can't be written.
  bool fail = false;

  @override
  Future<void> smsAlertChanged(EmergencyAlert alert) async {
    if (fail) {
      throw Exception('Database locked.');
    }
    queued.add(alert);
  }
}
