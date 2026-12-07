import 'package:safetysystem/core/domain/enums.dart';
import 'package:safetysystem/core/logging/app_logger.dart';
import 'package:safetysystem/core/network/api_client.dart';
import 'package:safetysystem/core/network/api_failure.dart';
import 'package:safetysystem/core/network/api_paths.dart';
import 'package:safetysystem/core/network/api_request.dart';
import 'package:safetysystem/features/contacts/domain/contact_failure.dart';
import 'package:safetysystem/features/contacts/domain/contacts_sources.dart';
import 'package:safetysystem/features/contacts/domain/trusted_contact.dart';

/// [ContactsBackend] and [InvitationsBackend] over the REST API. The user
/// waits for each answer on screen, so these go straight to the backend
/// rather than through the offline queue.
final class ContactsApi implements ContactsBackend, InvitationsBackend {
  const ContactsApi({required this._client, required this._logger});

  final ApiClient _client;
  final AppLogger _logger;

  @override
  Future<List<TrustedContact>> list() => _attempt(() async {
    final answer = await _client.send(const ApiRequest.get(ApiPath.contacts));
    if (answer is! List<Object?>) {
      throw const FormatException('Not an API-06 contact list.');
    }
    return answer.map(contactOf).toList();
  }, refusals: const {});

  @override
  Future<TrustedContact> put(TrustedContact contact) => _attempt(
    () async => contactOf(await _client.send(contactRequest(contact))),
    refusals: const {ApiErrorCode.conflict: ContactFailure.alreadyAdded},
  );

  @override
  Future<String> preview(String inviteCode) => _attempt(
    () async => _ownerNameOf(
      await _client.send(
        ApiRequest.post(ApiPath.invitesPreview, {
          _Field.inviteCode: inviteCode,
        }),
      ),
    ),
    refusals: _inviteRefusals,
  );

  @override
  Future<String> accept(String inviteCode) => _attempt(
    () async => _ownerNameOf(
      await _client.send(
        ApiRequest.post(ApiPath.invitesAccept, {_Field.inviteCode: inviteCode}),
      ),
    ),
    refusals: _inviteRefusals,
  );

  /// How the backend refuses a code (API-09, API-36). Before sending, the
  /// app checks that the code has the right form, so a 400 means the user's
  /// own invite (D-014).
  static const _inviteRefusals = {
    ApiErrorCode.validationFailed: ContactFailure.ownInvite,
    ApiErrorCode.notFound: ContactFailure.unknownInvite,
    ApiErrorCode.conflict: ContactFailure.inviteUsed,
  };

  /// Runs [request]; the backend's [refusals] become their failures, and any
  /// other refusal is logged as unexpected.
  Future<T> _attempt<T>(
    Future<T> Function() request, {
    required Map<ApiErrorCode, ContactFailure> refusals,
  }) async {
    try {
      return await request();
    } on ApiUnreachable catch (_, stackTrace) {
      Error.throwWithStackTrace(ContactFailure.noConnection, stackTrace);
    } on ApiError catch (error, stackTrace) {
      final failure = refusals[error.code];
      if (failure != null) {
        Error.throwWithStackTrace(failure, stackTrace);
      }
      _logger.error('Contacts request refused', error, stackTrace);
      Error.throwWithStackTrace(ContactFailure.unexpected, stackTrace);
    } on FormatException catch (error, stackTrace) {
      _logger.error('Contacts answer not understood', error, stackTrace);
      Error.throwWithStackTrace(ContactFailure.unexpected, stackTrace);
    }
  }
}

/// API-07 `PUT /contacts/{id}`: the contact's name, number and what they get
/// (FR-30, FR-52, BR-7). The status stays the backend's.
ApiRequest contactRequest(TrustedContact contact) =>
    ApiRequest.put(ApiPath.contact(contact.id), {
      _Field.contactName: contact.name,
      _Field.phoneNumber: contact.phoneNumber,
      _Field.sosSharing: contact.sosSharing,
      _Field.voiceAuthorized: contact.voiceAuthorized,
    });

/// Reads a contact of API-06 or API-07. Throws a [FormatException] for
/// anything else.
TrustedContact contactOf(Object? json) {
  if (json case {
    _Field.id: final String id,
    _Field.contactName: final String contactName,
    _Field.phoneNumber: final String phoneNumber,
    _Field.status: final String status,
    _Field.sosSharing: final bool sosSharing,
    _Field.voiceAuthorized: final bool voiceAuthorized,
  }) {
    final inviteCode = json[_Field.inviteCode];
    if (inviteCode is! String?) {
      throw const FormatException('Not an invite code.');
    }
    return TrustedContact(
      id: id,
      name: contactName,
      phoneNumber: phoneNumber,
      status: _statusOf(status),
      sosSharing: sosSharing,
      voiceAuthorized: voiceAuthorized,
      inviteCode: inviteCode,
    );
  }
  throw const FormatException('Not an API-06 or API-07 contact.');
}

String _ownerNameOf(Object? json) {
  if (json case {_Field.ownerName: final String ownerName}) {
    return ownerName;
  }
  throw const FormatException('Not an API-09 or API-36 answer.');
}

/// The statuses as the backend writes them (SRS 4.4 TrustedContact).
const _statusWireNames = {
  'invite_pending': ContactStatus.invitePending,
  'invite_failed': ContactStatus.inviteFailed,
  'active': ContactStatus.active,
};

ContactStatus _statusOf(String wireName) =>
    _statusWireNames[wireName] ??
    (throw FormatException('Not a contact status: $wireName'));

/// The JSON fields of API-06 to API-09 and API-36.
abstract final class _Field {
  static const id = 'id';
  static const contactName = 'contactName';
  static const phoneNumber = 'phoneNumber';
  static const status = 'status';
  static const sosSharing = 'sosSharing';
  static const voiceAuthorized = 'voiceAuthorized';
  static const inviteCode = 'inviteCode';
  static const ownerName = 'ownerName';
}
