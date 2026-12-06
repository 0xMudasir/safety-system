import 'package:safetysystem/core/platform/phone_access.dart';
import 'package:safetysystem/core/time/clock.dart';
import 'package:safetysystem/features/account/domain/account.dart';
import 'package:safetysystem/features/account/domain/auth_service.dart';
import 'package:safetysystem/features/onboarding/domain/access_check.dart';
import 'package:safetysystem/features/onboarding/domain/onboarding_sources.dart';

/// The mandatory onboarding and the checks after it (FR-50, FR-55, BR-16,
/// UC-01 5a, UC-14 E1–E2). It is used only while a user is signed in.
final class OnboardingService {
  OnboardingService({
    required this._phone,
    required this._auth,
    required this._local,
    required this._consent,
    required this._clock,
  });

  final PhoneAccess _phone;
  final AuthService _auth;
  final LocalOnboarding _local;
  final ConsentBackend _consent;
  final Clock _clock;

  /// The items the user refused since the app started.
  final _refused = <RequiredAccess>{};

  String get _userId =>
      _auth.currentUser?.id ??
      (throw StateError('Onboarding is checked only while signed in.'));

  /// Reads every item from the phone, and the user's onboarding and safety
  /// activity from the local database.
  Future<AccessCheck> check() async {
    final userId = _userId;
    final statuses = <RequiredAccess, AccessStatus>{};
    for (final access in RequiredAccess.values) {
      final status = await _phone.statusOf(access);
      if (status != AccessStatus.notApplicable) {
        statuses[access] = status;
      }
    }
    return AccessCheck(
      statuses: statuses,
      onboardingConfirmed: await _local.isConfirmed(userId),
      safetyActivityRunning: await _local.hasSafetyActivity(userId),
    );
  }

  /// "Allow" or "Turn off" on SCR-07: asks the phone. Where the phone no
  /// longer asks (UC-14 E2), or the user already refused once, the phone's
  /// settings open instead, so the user always has a way forward (FR-50,
  /// FR-55). Returns the status afterwards.
  Future<AccessStatus> allow(RequiredAccess access) async {
    if (_refused.contains(access)) {
      await _phone.openSettings(access);
      return _phone.statusOf(access);
    }
    final status = await _phone.request(access);
    if (status == AccessStatus.permanentlyDenied) {
      await _phone.openSettings(access);
    }
    if (status != AccessStatus.granted) {
      _refused.add(access);
    }
    return status;
  }

  /// "Open phone settings" on SCR-08 App blocked.
  Future<void> openSettings(RequiredAccess access) =>
      _phone.openSettings(access);

  /// Continue on SCR-07: records the confirmation on the phone and sends it to
  /// the backend with the backup choice (FR-50, FR-57, API-05). Returns false,
  /// recording nothing, if an item is not done after all.
  Future<bool> confirm() async {
    if (!(await check()).allDone) {
      return false;
    }
    final userId = _userId;
    final confirmedAt = _clock.now();
    // Queued first: should the app stop in between, the user only confirms
    // again, and the backend takes the same request twice (BR-13).
    await _consent.send(
      userId,
      AccountConsent(
        onboardingConfirmedAt: confirmedAt,
        profileBackupEnabled: await _local.profileBackupEnabled(userId),
      ),
    );
    await _local.confirm(userId, confirmedAt);
    return true;
  }

  /// Fires when an emergency or a journey starts or ends, so the check runs
  /// again (FR-55).
  Stream<void> safetyActivityChanges() => _local.safetyActivityChanges();
}
