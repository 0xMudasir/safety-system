import 'package:safetysystem/core/platform/push_messaging.dart';

/// What a push tells the app: the backend's `PushEvent` (D-016).
enum PushEvent {
  /// A person who chose this user as a trusted contact started an emergency
  /// (FR-22, API-18).
  emergencyAlert('emergency_alert'),

  /// That person ended it with "I'm safe" (FR-1, API-12).
  userSafe('user_safe');

  const PushEvent(this.wireName);

  /// The `event` value in the push data.
  final String wireName;
}

/// A push from the backend about one person's emergency (CI-4).
final class ReceivedPush {
  const ReceivedPush({
    required this.event,
    required this.incidentId,
    required this.ownerName,
  });

  final PushEvent event;
  final String incidentId;

  /// The name of the person whose emergency it is.
  final String ownerName;

  /// Reads [data]; null when it is not a push this app knows, so it is
  /// ignored. SCR-20 reads the latest location from the backend (API-21).
  static ReceivedPush? of(PushData data) {
    if (data case {
      _Field.event: final String eventName,
      _Field.incidentId: final String incidentId,
      _Field.ownerName: final String ownerName,
    }) {
      for (final event in PushEvent.values) {
        if (event.wireName == eventName) {
          return ReceivedPush(
            event: event,
            incidentId: incidentId,
            ownerName: ownerName,
          );
        }
      }
    }
    return null;
  }
}

/// The push data fields the app reads (D-016, D-017).
abstract final class _Field {
  static const event = 'event';
  static const incidentId = 'incidentId';
  static const ownerName = 'ownerName';
}
