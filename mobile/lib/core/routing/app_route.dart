import 'package:safetysystem/features/account/domain/account_stage.dart';

/// Every screen's route, and the account stage at which the user can reach it
/// (UC-01). Screens are added step by step, following the SRS 4.5 navigation
/// flow.
enum AppRoute {
  /// SCR-09 Home.
  home('/', AccountStage.signedIn),

  /// SCR-01 Welcome.
  welcome('/welcome', AccountStage.signedOut),

  /// SCR-02 Sign up.
  signUp('/sign-up', AccountStage.signedOut),

  /// SCR-03 Verify your email.
  verifyEmail('/verify-email', AccountStage.emailNotVerified),

  /// SCR-04 Sign in.
  signIn('/sign-in', AccountStage.signedOut),

  /// SCR-05 Reset password.
  resetPassword('/reset-password', AccountStage.signedOut),

  /// SCR-06 Profile, after the first sign-in. Settings opens it too (P2).
  profile('/profile', AccountStage.profileMissing),

  /// The widget gallery, in debug builds only (F2, DECISIONS D-027), at any
  /// stage.
  widgetGallery('/dev/widgets', null);

  const AppRoute(this.path, this.stage);

  final String path;

  /// The only stage at which the screen can be reached; null for any stage.
  final AccountStage? stage;

  /// The route at [path], or null when there is none.
  static AppRoute? at(String path) {
    for (final route in values) {
      if (route.path == path) {
        return route;
      }
    }
    return null;
  }

  /// Where the user lands at [stage].
  static AppRoute startOf(AccountStage stage) => switch (stage) {
    AccountStage.signedOut => welcome,
    AccountStage.emailNotVerified => verifyEmail,
    AccountStage.profileMissing => profile,
    // TODO(F7): mandatory onboarding comes first after the first sign-in.
    AccountStage.signedIn => home,
  };
}

/// Where to go instead of [path] at [stage], or null to stay: a screen of
/// another stage is never shown (FR-53, SEC-1).
String? redirectFor(AccountStage stage, String path) {
  final route = AppRoute.at(path);
  if (route == null || route.stage == null || route.stage == stage) {
    return null;
  }
  return AppRoute.startOf(stage).path;
}
