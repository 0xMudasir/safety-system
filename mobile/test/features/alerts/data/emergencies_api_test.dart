import 'package:flutter_test/flutter_test.dart';
import 'package:safetysystem/core/network/api_failure.dart';
import 'package:safetysystem/core/network/api_request.dart';
import 'package:safetysystem/core/platform/location_source.dart';
import 'package:safetysystem/features/alerts/data/emergencies_api.dart';
import 'package:safetysystem/features/alerts/domain/received_emergency.dart';

import '../../../support/fake_backend.dart';

const _emergenciesPath = '/emergencies';

Map<String, Object?> _emergency({
  String incidentId = 'incident-1',
  Object? latestLocation,
}) => {
  'userName': 'Sara Owner',
  'incidentId': incidentId,
  'startedAt': '2026-12-05T09:30:00.000Z',
  'latestLocation': latestLocation,
};

void main() {
  late FakeBackend backend;
  late EmergenciesApi api;

  setUp(() {
    backend = FakeBackend();
    api = EmergenciesApi(backend);
  });

  group('EmergenciesApi (FR-24, API-21)', () {
    test('API-21 asks GET /emergencies and reads each emergency with its '
        'latest location, in UTC', () async {
      backend.answers[_emergenciesPath] = [
        _emergency(
          latestLocation: {
            'latitude': 33.6844,
            'longitude': 73,
            'accuracyMeters': 12,
            'recordedAt': '2026-12-05T14:31:00+05:00',
          },
        ),
      ];

      final emergencies = await api.list();

      expect(backend.received.single.method, HttpMethod.get);
      expect(backend.receivedPaths, [_emergenciesPath]);
      expect(emergencies, [
        ReceivedEmergency(
          incidentId: 'incident-1',
          userName: 'Sara Owner',
          startedAt: DateTime.utc(2026, 12, 5, 9, 30),
          latestLocation: LocationFix(
            latitude: 33.6844,
            longitude: 73,
            accuracyMeters: 12,
            recordedAt: DateTime.utc(2026, 12, 5, 9, 31),
          ),
        ),
      ]);
      expect(emergencies.single.startedAt.isUtc, isTrue);
      expect(emergencies.single.latestLocation!.recordedAt.isUtc, isTrue);
    });

    test('API-21 an emergency whose phone has shared no location yet has '
        'none', () async {
      backend.answers[_emergenciesPath] = [
        _emergency(),
        _emergency(incidentId: 'incident-2'),
      ];

      final emergencies = await api.list();

      expect(emergencies.map((emergency) => emergency.incidentId), [
        'incident-1',
        'incident-2',
      ]);
      expect(
        emergencies.map((emergency) => emergency.latestLocation),
        everyElement(isNull),
      );
    });

    test('API-21 no emergency going on is an empty list', () async {
      backend.answers[_emergenciesPath] = <Object?>[];

      expect(await api.list(), isEmpty);
    });

    test('API-21 an answer it does not understand is a FormatException', () {
      final answers = <Object?>[
        null,
        {'incidentId': 'incident-1'},
        [
          {'incidentId': 'incident-1', 'userName': 'Sara Owner'},
        ],
        [_emergency(latestLocation: 'here')],
        [
          _emergency(
            latestLocation: {
              'latitude': '33.6844',
              'longitude': 73,
              'accuracyMeters': 12,
              'recordedAt': '2026-12-05T09:31:00.000Z',
            },
          ),
        ],
        [
          {..._emergency(), 'startedAt': 'yesterday'},
        ],
      ];
      for (final answer in answers) {
        backend.answers[_emergenciesPath] = answer;
        expect(api.list(), throwsFormatException, reason: '$answer');
      }
    });

    test('API-21 a backend that cannot be reached is an ApiUnreachable', () {
      backend.unreachable = true;

      expect(api.list(), throwsA(isA<ApiUnreachable>()));
    });
  });
}
