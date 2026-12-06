import 'package:flutter_test/flutter_test.dart';
import 'package:safetysystem/features/push/domain/received_push.dart';

void main() {
  group('ReceivedPush (CI-4, D-016)', () {
    test('CI-4 reads an emergency alert as the backend sends it', () {
      final push = ReceivedPush.of({
        'event': 'emergency_alert',
        'incidentId': 'incident-1',
        'ownerName': 'Ayesha Khan',
        'latitude': '33.6844',
        'longitude': '73.0479',
        'accuracyMeters': '12',
      })!;

      expect(push.event, PushEvent.emergencyAlert);
      expect(push.incidentId, 'incident-1');
      expect(push.ownerName, 'Ayesha Khan');
    });

    test('FR-1 reads the notice that the person is safe', () {
      final push = ReceivedPush.of({
        'event': 'user_safe',
        'incidentId': 'incident-1',
        'ownerName': 'Ayesha Khan',
      })!;

      expect(push.event, PushEvent.userSafe);
    });

    test('CI-4 an event the app does not know is ignored', () {
      expect(
        ReceivedPush.of({
          'event': 'journey_shared',
          'incidentId': 'incident-1',
          'ownerName': 'Ayesha Khan',
        }),
        isNull,
      );
    });

    test('CI-4 a push without its incident or name is ignored', () {
      expect(
        ReceivedPush.of({'event': 'emergency_alert', 'ownerName': 'Ayesha'}),
        isNull,
      );
      expect(
        ReceivedPush.of({'event': 'user_safe', 'incidentId': 'incident-1'}),
        isNull,
      );
      expect(ReceivedPush.of({}), isNull);
    });
  });
}
