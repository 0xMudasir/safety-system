import 'package:flutter_test/flutter_test.dart';
import 'package:safetysystem/core/domain/enums.dart';
import 'package:safetysystem/core/network/api_failure.dart';
import 'package:safetysystem/core/network/api_request.dart';
import 'package:safetysystem/core/platform/location_source.dart';
import 'package:safetysystem/features/alerts/data/push_alert_api.dart';
import 'package:safetysystem/features/alerts/domain/alert_sources.dart';
import 'package:safetysystem/features/alerts/domain/emergency_alert.dart';
import 'package:safetysystem/features/emergency/domain/incident.dart';

import '../../../support/database_rows.dart';
import '../../../support/fake_backend.dart';

const _incidentPath = '/incidents/incident-1';
const _alertsPath = '/incidents/incident-1/alerts';

void main() {
  final incident = Incident(
    id: 'incident-1',
    trigger: IncidentTrigger.discreet,
    startedAt: testTime,
  );

  late FakeBackend backend;
  late PushAlertApi api;

  setUp(() {
    backend = FakeBackend();
    api = PushAlertApi(backend);
    backend.answers[_alertsPath] = [
      {
        'trustedContactId': 'contact-1',
        'emergencyAlertId': 'server-1',
        'status': 'successful',
      },
      {
        'trustedContactId': 'contact-2',
        'emergencyAlertId': 'server-2',
        'status': 'failed',
      },
    ];
  });

  Future<List<PushAlertResult>> send({
    LocationFix? location,
    List<EmergencyAlert> reachedBySms = const [],
  }) => api.send(
    incident,
    attemptId: 'attempt-1',
    location: location,
    reachedBySms: reachedBySms,
  );

  /// An SMS alert the phone sent to [trustedContactId], kept under [id].
  EmergencyAlert sentSms(String id, String trustedContactId) => EmergencyAlert(
    id: id,
    incidentId: incident.id,
    trustedContactId: trustedContactId,
    channel: AlertChannel.sms,
    status: AlertStatus.successful,
    attemptCount: 2,
    createdAt: testTime,
    lastAttemptAt: testTime.add(const Duration(seconds: 5)),
  );

  group('PushAlertApi (FR-22, API-18)', () {
    test('API-18 the incident reaches the backend first, then the alert with '
        'the attempt ID and the location', () async {
      await send(
        location: LocationFix(
          latitude: 33.6844,
          longitude: 73.0479,
          accuracyMeters: 12,
          recordedAt: testTime,
        ),
      );

      expect(backend.receivedPaths, [_incidentPath, _alertsPath]);
      expect(backend.received.first.method, HttpMethod.put);
      expect(backend.received.first.body, {
        'trigger': 'discreet',
        'startedAt': '2026-12-05T09:30:00.000Z',
        'endedAt': null,
      });
      expect(backend.received.last.method, HttpMethod.post);
      expect(backend.received.last.body, {
        'alertId': 'attempt-1',
        'latitude': 33.6844,
        'longitude': 73.0479,
        'accuracyMeters': 12.0,
      });
    });

    test('FR-25 API-19 the SMS alerts that reached their contacts reach the '
        'backend before the push request, so it pushes to neither', () async {
      await send(
        reachedBySms: [sentSms('sms-1', 'contact-1'), sentSms('sms-2', 'c-2')],
      );

      expect(backend.receivedPaths, [
        _incidentPath,
        '/emergency-alerts/sms-1',
        '/emergency-alerts/sms-2',
        _alertsPath,
      ]);
      expect(backend.received[1].method, HttpMethod.put);
      expect(backend.received[1].body, {
        'incidentId': 'incident-1',
        'trustedContactId': 'contact-1',
        'channel': 'sms',
        'status': 'successful',
        'attemptCount': 2,
        'lastAttemptAt': '2026-12-05T09:30:05.000Z',
        'failureReason': null,
      });
    });

    test("FR-25 when an SMS alert can't reach the backend, no push is asked "
        'for', () async {
      backend.failures['/emergency-alerts/sms-1'] = const ApiUnreachable(
        'offline',
      );

      await expectLater(
        send(reachedBySms: [sentSms('sms-1', 'contact-1')]),
        throwsA(isA<ApiUnreachable>()),
      );
      expect(backend.receivedPaths, [_incidentPath]);
    });

    test('API-18 without a location, its fields are all null', () async {
      await send();

      expect(backend.received.last.body, {
        'alertId': 'attempt-1',
        'latitude': null,
        'longitude': null,
        'accuracyMeters': null,
      });
    });

    test(
      "API-18 FR-27 each contact's result, with the backend's alert ID",
      () async {
        final results = await send();

        expect(
          [
            for (final result in results)
              (result.trustedContactId, result.alertId, result.status),
          ],
          [
            ('contact-1', 'server-1', AlertStatus.successful),
            ('contact-2', 'server-2', AlertStatus.failed),
          ],
        );
      },
    );

    test('API-18 reads every alert status', () async {
      backend.answers[_alertsPath] = [
        for (final status in ['pending', 'successful', 'failed', 'retrying'])
          {
            'trustedContactId': 'contact-$status',
            'emergencyAlertId': 'server-$status',
            'status': status,
          },
      ];

      final results = await send();

      expect(results.map((result) => result.status), [
        AlertStatus.pending,
        AlertStatus.successful,
        AlertStatus.failed,
        AlertStatus.retrying,
      ]);
    });

    test("FR-22 throws when the backend can't be reached, and no alert is "
        'asked for', () async {
      backend.failures[_incidentPath] = const ApiUnreachable('offline');

      await expectLater(send(), throwsA(isA<ApiUnreachable>()));
      expect(backend.received, isEmpty);
    });

    test('API-18 throws when the backend refuses the alert', () async {
      backend.failures[_alertsPath] = apiError(404, ApiErrorCode.notFound);

      await expectLater(send(), throwsA(isA<ApiError>()));
    });

    test('API-18 throws on an answer it does not understand', () async {
      for (final answer in <Object?>[
        null,
        {'trustedContactId': 'contact-1'},
        [
          {'trustedContactId': 'contact-1', 'emergencyAlertId': 'server-1'},
        ],
        [
          {
            'trustedContactId': 'contact-1',
            'emergencyAlertId': 'server-1',
            'status': 'delivered',
          },
        ],
      ]) {
        backend.answers[_alertsPath] = answer;

        await expectLater(send(), throwsFormatException, reason: '$answer');
      }
    });
  });
}
