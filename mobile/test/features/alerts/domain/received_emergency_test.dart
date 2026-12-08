import 'package:flutter_test/flutter_test.dart';
import 'package:safetysystem/core/network/api_failure.dart';
import 'package:safetysystem/core/platform/location_source.dart';
import 'package:safetysystem/features/alerts/domain/received_emergency.dart';

import '../../../support/database_rows.dart';
import '../../../support/fake_backend.dart';
import '../../../support/fake_received_emergencies.dart';
import '../../../support/recording_logger.dart';

void main() {
  final emergency = ReceivedEmergency(
    incidentId: 'incident-1',
    userName: 'Sara Owner',
    startedAt: testTime,
    latestLocation: LocationFix(
      latitude: 33.6844,
      longitude: 73.0479,
      accuracyMeters: 12,
      recordedAt: testTime,
    ),
  );

  late FakeReceivedEmergencies emergencies;
  late RecordingLogger logger;
  late ReceivedEmergencyReader reader;

  setUp(() {
    emergencies = FakeReceivedEmergencies();
    logger = RecordingLogger();
    reader = ReceivedEmergencyReader(emergencies: emergencies, logger: logger);
  });

  Future<ReceivedEmergencyView> refresh(ReceivedEmergencyView shown) =>
      reader.refresh('incident-1', shown: shown);

  group('ReceivedEmergencyView (FR-24)', () {
    test('FR-24 a view that may be out of date differs from a current one, '
        'so SCR-20 shows the change', () {
      expect(
        ReceivedEmergencyOngoing(emergency),
        ReceivedEmergencyOngoing(emergency),
      );
      expect(
        ReceivedEmergencyOngoing(emergency),
        isNot(ReceivedEmergencyOngoing(emergency, current: false)),
      );
      expect(
        ReceivedEmergencyOngoing(emergency),
        isNot(
          ReceivedEmergencyOngoing(
            ReceivedEmergency(
              incidentId: emergency.incidentId,
              userName: emergency.userName,
              startedAt: emergency.startedAt,
            ),
          ),
        ),
      );
    });
  });

  group('ReceivedEmergencyReader (FR-24, API-21)', () {
    test('FR-24 an emergency the backend lists is going on, with its latest '
        'location', () async {
      emergencies.going = [
        ReceivedEmergency(
          incidentId: 'incident-2',
          userName: 'Ali',
          startedAt: testTime,
        ),
        emergency,
      ];

      expect(
        await refresh(const ReceivedEmergencyLoading()),
        ReceivedEmergencyOngoing(emergency),
      );
      expect(
        await refresh(ReceivedEmergencyOngoing(emergency, current: false)),
        ReceivedEmergencyOngoing(emergency),
      );
    });

    test('BR-7 an emergency the backend no longer lists is over: ended, or '
        'no longer shared with this user', () async {
      emergencies.going = [
        ReceivedEmergency(
          incidentId: 'incident-2',
          userName: 'Ali',
          startedAt: testTime,
        ),
      ];

      expect(
        await refresh(ReceivedEmergencyOngoing(emergency)),
        isA<ReceivedEmergencyOver>(),
      );
      expect(
        await refresh(const ReceivedEmergencyUnreachable()),
        isA<ReceivedEmergencyOver>(),
      );
    });

    test('FR-24 without a connection, the emergency shown stays, marked out '
        'of date, and nothing is logged', () async {
      emergencies.failure = const ApiUnreachable('offline');

      expect(
        await refresh(ReceivedEmergencyOngoing(emergency)),
        ReceivedEmergencyOngoing(emergency, current: false),
      );
      expect(
        await refresh(const ReceivedEmergencyLoading()),
        isA<ReceivedEmergencyUnreachable>(),
      );
      expect(
        await refresh(const ReceivedEmergencyUnreachable()),
        isA<ReceivedEmergencyUnreachable>(),
      );
      expect(
        await refresh(const ReceivedEmergencyOver()),
        isA<ReceivedEmergencyOver>(),
      );
      expect(logger.entries, isEmpty);
    });

    test('SEC-8 a refusal or an answer it does not understand keeps what is '
        'shown and is logged, without the location', () async {
      final failures = <Exception>[
        apiError(500, ApiErrorCode.internalError),
        const FormatException('Not an API-21 answer.'),
      ];
      for (final failure in failures) {
        emergencies.failure = failure;

        expect(
          await refresh(ReceivedEmergencyOngoing(emergency)),
          ReceivedEmergencyOngoing(emergency, current: false),
        );
      }
      expect(logger.entries, [
        (LogLevel.error, 'The emergency could not be refreshed'),
        (LogLevel.error, 'The emergency could not be refreshed'),
      ]);
    });
  });
}
