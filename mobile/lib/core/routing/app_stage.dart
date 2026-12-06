import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:safetysystem/features/account/domain/account_stage.dart';
import 'package:safetysystem/features/account/presentation/account_controller.dart';
import 'package:safetysystem/features/onboarding/domain/access_check.dart';
import 'package:safetysystem/features/onboarding/presentation/access_controller.dart';

/// Where the user is in the app: the [AccountStage], then, once signed in,
/// the mandatory onboarding and the permission checks (UC-01, FR-50, FR-55).
/// Each stage has its own screens, and the router shows no others.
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
  ready;

  static AppStage of(AccountStage account, AccessCheck? access) =>
      switch (account) {
        AccountStage.signedOut => signedOut,
        AccountStage.emailNotVerified => emailNotVerified,
        AccountStage.profileMissing => profileMissing,
        AccountStage.signedIn => switch (access) {
          null => checking,
          AccessCheck(onboardingConfirmed: false) => onboarding,
          AccessCheck(isBlocked: true) => blocked,
          _ => ready,
        },
      };
}

final appStageProvider = Provider<AppStage>(
  (ref) => AppStage.of(ref.watch(accountProvider), ref.watch(accessProvider)),
);
