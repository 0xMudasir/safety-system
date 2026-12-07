import 'package:flutter_test/flutter_test.dart';
import 'package:safetysystem/core/domain/enums.dart';
import 'package:safetysystem/core/network/api_client.dart';
import 'package:safetysystem/core/network/api_failure.dart';
import 'package:safetysystem/core/network/api_request.dart';
import 'package:safetysystem/features/contacts/data/contacts_api.dart';
import 'package:safetysystem/features/contacts/domain/contact_failure.dart';
import 'package:safetysystem/features/contacts/domain/trusted_contact.dart';

import '../../../support/fake_backend.dart';
import '../../../support/recording_logger.dart';

/// Answers each path with what the test set, or its failure.
final class _ScriptedClient implements ApiClient {
  final answers = <String, Object?>{};
  final failures = <String, ApiFailure>{};
  final received = <ApiRequest>[];

  @override
  Future<Object?> send(ApiRequest request) async {
    received.add(request);
    final failure = failures[request.path];
    if (failure != null) {
      throw failure;
    }
    return answers[request.path];
  }
}

const _contact = TrustedContact(
  id: '6f1c2a34-0000-4000-8000-000000000001',
  name: 'Bilal Ahmed',
  phoneNumber: '+923334567890',
  status: ContactStatus.inviteFailed,
  sosSharing: true,
  voiceAuthorized: false,
);

const _contactPath = '/contacts/6f1c2a34-0000-4000-8000-000000000001';

Map<String, Object?> _json({String status = 'invite_pending'}) => {
  'id': _contact.id,
  'contactName': _contact.name,
  'phoneNumber': _contact.phoneNumber,
  'status': status,
  'sosSharing': true,
  'voiceAuthorized': false,
};

void main() {
  late _ScriptedClient client;
  late RecordingLogger logger;
  late ContactsApi api;

  setUp(() {
    client = _ScriptedClient();
    logger = RecordingLogger();
    api = ContactsApi(client: client, logger: logger);
  });

  group('ContactsApi (API-06, API-07)', () {
    test('API-06 reads the contacts and their statuses', () async {
      client.answers['/contacts'] = [_json(status: 'active'), _json()];

      final contacts = await api.list();

      expect(contacts.map((contact) => contact.status), [
        ContactStatus.active,
        ContactStatus.invitePending,
      ]);
      expect(contacts.first.name, 'Bilal Ahmed');
      expect(contacts.first.inviteCode, isNull);
    });

    test(
      'API-07 sends the name, number and switches, and reads the invite code',
      () async {
        client.answers[_contactPath] = {..._json(), 'inviteCode': 'K7MP2XQ9'};

        final stored = await api.put(_contact);

        final request = client.received.single;
        expect(request.method, HttpMethod.put);
        expect(request.body, {
          'contactName': 'Bilal Ahmed',
          'phoneNumber': '+923334567890',
          'sosSharing': true,
          'voiceAuthorized': false,
        });
        expect(stored.inviteCode, 'K7MP2XQ9');
        expect(stored.status, ContactStatus.invitePending);
      },
    );

    test('API-07 a number already added (409) is refused as such', () async {
      client.failures[_contactPath] = apiError(409, ApiErrorCode.conflict);

      await expectLater(
        api.put(_contact),
        throwsA(ContactFailure.alreadyAdded),
      );
      expect(logger.entries, isEmpty);
    });

    test('FR-42 without a connection, every call says so', () async {
      for (final path in [
        '/contacts',
        _contactPath,
        '/invites/preview',
        '/invites/accept',
      ]) {
        client.failures[path] = const ApiUnreachable('offline');
      }

      await expectLater(api.list(), throwsA(ContactFailure.noConnection));
      await expectLater(
        api.put(_contact),
        throwsA(ContactFailure.noConnection),
      );
      await expectLater(
        api.preview('K7MP2XQ9'),
        throwsA(ContactFailure.noConnection),
      );
      await expectLater(
        api.accept('K7MP2XQ9'),
        throwsA(ContactFailure.noConnection),
      );
    });

    test('SEC-8 another refusal is logged and unexpected', () async {
      client.failures['/contacts'] = apiError(500, ApiErrorCode.internalError);

      await expectLater(api.list(), throwsA(ContactFailure.unexpected));
      expect(logger.entries.single.$1, LogLevel.error);
    });

    test('SEC-8 an answer the app does not understand is logged', () async {
      client.answers['/contacts'] = [_json(status: 'accepted')];

      await expectLater(api.list(), throwsA(ContactFailure.unexpected));
      expect(logger.entries.single.$1, LogLevel.error);
    });
  });

  group('ContactsApi: invites (API-09, API-36)', () {
    test(
      'API-36 API-09 send the code in the body and return the inviter\'s name',
      () async {
        client
          ..answers['/invites/preview'] = {'ownerName': 'Ayesha Khan'}
          ..answers['/invites/accept'] = {
            'id': _contact.id,
            'ownerName': 'Ayesha Khan',
            'status': 'active',
            'acceptedAt': '2026-12-06T09:30:00.000Z',
          };

        expect(await api.preview('K7MP2XQ9'), 'Ayesha Khan');
        expect(await api.accept('K7MP2XQ9'), 'Ayesha Khan');

        for (final request in client.received) {
          expect(request.method, HttpMethod.post);
          expect(request.body, {'inviteCode': 'K7MP2XQ9'});
        }
        expect(client.received.map((request) => request.path), [
          '/invites/preview',
          '/invites/accept',
        ]);
      },
    );

    test(
      'API-09 the backend\'s refusals of a code become their failures',
      () async {
        final refusals = {
          apiError(400, ApiErrorCode.validationFailed):
              ContactFailure.ownInvite,
          apiError(404, ApiErrorCode.notFound): ContactFailure.unknownInvite,
          apiError(409, ApiErrorCode.conflict): ContactFailure.inviteUsed,
        };
        for (final MapEntry(key: error, value: failure) in refusals.entries) {
          client.failures['/invites/accept'] = error;
          client.failures['/invites/preview'] = error;

          await expectLater(api.accept('K7MP2XQ9'), throwsA(failure));
          await expectLater(api.preview('K7MP2XQ9'), throwsA(failure));
        }
        expect(logger.entries, isEmpty);
      },
    );
  });
}
