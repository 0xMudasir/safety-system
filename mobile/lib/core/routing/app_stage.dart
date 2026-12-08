import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:safetysystem/features/account/domain/account_stage.dart';
import 'package:safetysystem/features/account/presentation/account_controller.dart';
import 'package:safetysystem/features/emergency/domain/emergency_state.dart';
import 'package:safetysystem/features/emergency/presentation/emergency_controller.dart';
import 'package:safetysystem/features/onboarding/domain/access_check.dart';
import 'package:safetysystem/features/onboarding/presentation/access_controller.dart';

/// Where the user is in the app: the [AccountStage], then, once signed in, an
/// emergency or a safety check, the mandatory onboarding and the permission
/// checks (UC-01, UC-02, UC-07, FR-50, FR-55). Each stage has its own
/// screens, and the router shows no others.
enum AppStage {
  signedOut,
  emailNotVerified,
  profileMissing,

  /// Signed in, while the phone is being checked. The user stays on the
  /// screen they are on.
  checking,

  /// SCR-07 Before you start, after the first sign-in on this phone (UC-01
  /// 5a).
  onboarding,

  /// SCR-08 App blocked: an item is off (FR-55).
  blocked,

  /// The app itself.
  ready,

  /// SCR-12 Safety check, while a check waits for the user's answer (UC-07).
  /// Like an emergency, it comes before every check of the phone.
  safetyCheck,

  /// SCR-13 Emergency active, while an emergency is going on (UC-02). It
  /// comes before every check, so nothing hides an emergency. A quiet one,
  /// started by the discreet SOS, leaves the user where they are until it is
  /// shown (FR-3).
  emergency;

  static AppStage of(
    AccountStage account,
    AccessCheck? access,
    EmergencyState emergency,
  ) => switch (account) {
    AccountStage.signedOut => signedOut,
    AccountStage.emailNotVerified => emailNotVerified,
    AccountStage.profileMissing => profileMissing,
    AccountStage.signedIn => switch ((emergency, access)) {
      (EmergencyActive(quiet: false), _) => AppStage.emergency,
      (SafetyCheckPending(), _) => AppStage.safetyCheck,
      (_, null) => checking,
      (_, AccessCheck(onboardingConfirmed: false)) => onboarding,
      (_, AccessCheck(isBlocked: true)) => blocked,
      _ => ready,
    },
  };
}

final appStageProvider = Provider<AppStage>(
  (ref) => AppStage.of(
    ref.watch(accountProvider),
    ref.watch(accessProvider),
    ref.watch(emergencyProvider),
  ),
);
