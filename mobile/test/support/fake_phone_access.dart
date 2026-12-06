import 'package:safetysystem/core/platform/phone_access.dart';

/// Stands in for the phone's permission controls. Every item starts as given
/// (allowed, by default); a request gets the answer set for it, as if the user
/// had chosen it in the phone's prompt.
final class FakePhoneAccess implements PhoneAccess {
  FakePhoneAccess({
    AccessStatus initially = AccessStatus.granted,
    Set<RequiredAccess> notOnThisPhone = const {},
  }) : _statuses = {
         for (final access in RequiredAccess.values)
           access: notOnThisPhone.contains(access)
               ? AccessStatus.notApplicable
               : initially,
       };

  final Map<RequiredAccess, AccessStatus> _statuses;

  /// What the user answers to each request; by default, allow.
  final answers = <RequiredAccess, AccessStatus>{};

  final requested = <RequiredAccess>[];
  final settingsOpened = <RequiredAccess>[];

  /// The user changes [access] in the phone's settings.
  void set(RequiredAccess access, AccessStatus status) =>
      _statuses[access] = status;

  @override
  Future<AccessStatus> statusOf(RequiredAccess access) async =>
      _statuses[access]!;

  @override
  Future<AccessStatus> request(RequiredAccess access) async {
    requested.add(access);
    if (_statuses[access] == AccessStatus.notApplicable) {
      return AccessStatus.notApplicable;
    }
    return _statuses[access] = answers[access] ?? AccessStatus.granted;
  }

  @override
  Future<void> openSettings(RequiredAccess access) async =>
      settingsOpened.add(access);
}
