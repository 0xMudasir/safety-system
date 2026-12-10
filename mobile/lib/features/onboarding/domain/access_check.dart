import 'package:safetysystem/core/platform/phone_access.dart';

/// Where the signed-in user's phone stands on the permissions and settings the
/// app needs (FR-50, FR-55, BR-16).
final class AccessCheck {
  const AccessCheck({
    required this.statuses,
    required this.onboardingConfirmed,
    required this.safetyActivityRunning,
  });

  /// The status of each item this phone has, in SCR-07 order. Items the phone
  /// doesn't have are left out, so the user is never asked for them.
  final Map<RequiredAccess, AccessStatus> statuses;

  /// Whether the user has finished SCR-07 Before you start on this phone.
  final bool onboardingConfirmed;

  /// Whether an emergency or a journey is going on (FR-55).
  final bool safetyActivityRunning;

  List<RequiredAccess> get items => statuses.keys.toList();

  /// The items still to do, in SCR-07 order.
  List<RequiredAccess> get missing => [
    for (final MapEntry(key: access, value: status) in statuses.entries)
      if (status != AccessStatus.granted) access,
  ];

  int get doneCount => statuses.length - missing.length;

  /// Whether [access] is on this phone and not done, such as location turned
  /// off during a journey, which goes on (FR-15, UC-06 E4).
  bool isOff(RequiredAccess access) {
    final status = statuses[access];
    return status != null && status != AccessStatus.granted;
  }

  /// Continue on SCR-07 is enabled only now (FR-50).
  bool get allDone => missing.isEmpty;

  /// FR-55: after onboarding, an item turned off blocks the app, but an
  /// emergency or a journey that is going on continues; the block comes once
  /// it ends.
  bool get isBlocked =>
      onboardingConfirmed && !allDone && !safetyActivityRunning;
}
