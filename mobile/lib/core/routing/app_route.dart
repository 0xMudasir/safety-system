import 'package:safetysystem/core/routing/app_stage.dart';
import 'package:safetysystem/core/widgets/app_navigation_bar.dart';

/// Every screen's route, and the stage at which the user can reach it
/// (UC-01). Screens are added step by step, following the SRS 4.5 navigation
/// flow.
enum AppRoute {
  /// SCR-09 Home.
  home('/', AppStage.ready),

  /// SCR-01 Welcome.
  welcome('/welcome', AppStage.signedOut),

  /// SCR-02 Sign up.
  signUp('/sign-up', AppStage.signedOut),

  /// SCR-03 Verify your email.
  verifyEmail('/verify-email', AppStage.emailNotVerified),

  /// SCR-04 Sign in.
  signIn('/sign-in', AppStage.signedOut),

  /// SCR-05 Reset password.
  resetPassword('/reset-password', AppStage.signedOut),

  /// SCR-06 Profile, after the first sign-in. Settings opens it too (P2).
  profile('/profile', AppStage.profileMissing),

  /// SCR-07 Before you start: the mandatory onboarding (FR-50).
  beforeYouStart('/before-you-start', AppStage.onboarding),

  /// SCR-08 App blocked (FR-55).
  appBlocked('/app-blocked', AppStage.blocked),

  /// The main screen of the Journey tab: SCR-11 Active journey while a
  /// journey goes on, else SCR-10 Start journey.
  journey('/journey', AppStage.ready),

  /// SCR-16 Trusted contacts (FR-52), the main screen of the Contacts tab.
  trustedContacts('/contacts', AppStage.ready),

  /// SCR-22 Incidents, the main screen of the Incidents tab (I1).
  incidents('/incidents', AppStage.ready),

  /// SCR-26 Settings, the main screen of the Settings tab (P2).
  settings('/settings', AppStage.ready),

  /// SCR-17 Add contact.
  addContact('/contacts/add', AppStage.ready),

  /// SCR-18 Contact details, for the contact named by [contactIdParameter].
  contactDetails('/contacts/details', AppStage.ready),

  /// SCR-19 Invitations: accepting someone else's invite.
  invitations('/invitations', AppStage.ready),

  /// SCR-20 Emergency alert received, for the incident named by
  /// [incidentIdParameter]: on a trusted contact's phone.
  emergencyAlert('/emergency-alert', AppStage.ready),

  /// SCR-27 Safety settings, opened from SCR-26 Settings.
  safetySettings('/settings/safety', AppStage.ready),

  /// SCR-12 Safety check (FR-5, FR-6).
  safetyCheck('/safety-check', AppStage.safetyCheck),

  /// SCR-13 Emergency active (FR-1, USE-2).
  emergencyActive('/emergency', AppStage.emergency),

  /// The widget gallery, in debug builds only (F2, DECISIONS D-027), at any
  /// stage.
  widgetGallery('/dev/widgets', null),

  /// Starts a safety check, in debug builds only (E3, DECISIONS D-036).
  devSafetyCheck('/dev/safety-check', AppStage.ready),

  /// The trail of the journey going on, in debug builds only (J3, PER-2,
  /// DECISIONS D-046).
  devJourney('/dev/journey', AppStage.ready);

  const AppRoute(this.path, this.stage);

  final String path;

  /// The only stage at which the screen can be reached; null for any stage.
  final AppStage? stage;

  /// The query parameter of [contactDetails]: the contact's ID. A query
  /// parameter keeps the path the same, so the stage check still applies.
  static const contactIdParameter = 'id';

  /// Where SCR-18 shows the contact with ID [contactId].
  static String contactDetailsOf(String contactId) => Uri(
    path: contactDetails.path,
    queryParameters: {contactIdParameter: contactId},
  ).toString();

  /// The query parameter of [emergencyAlert]: the incident's ID.
  static const incidentIdParameter = 'incident';

  /// Where SCR-20 shows the emergency [incidentId].
  static String emergencyAlertOf(String incidentId) => Uri(
    path: emergencyAlert.path,
    queryParameters: {incidentIdParameter: incidentId},
  ).toString();

  /// The route at [path], or null when there is none.
  static AppRoute? at(String path) {
    for (final route in values) {
      if (route.path == path) {
        return route;
      }
    }
    return null;
  }

  /// Where the user lands at [stage]; null while the phone is being checked,
  /// so the user stays where they are.
  static AppRoute? startOf(AppStage stage) => switch (stage) {
    AppStage.signedOut => welcome,
    AppStage.emailNotVerified => verifyEmail,
    AppStage.profileMissing => profile,
    AppStage.checking => null,
    AppStage.onboarding => beforeYouStart,
    AppStage.blocked => appBlocked,
    AppStage.ready => home,
    AppStage.safetyCheck => safetyCheck,
    AppStage.emergency => emergencyActive,
  };
}

/// Where to go instead of [path] at [stage], or null to stay: a screen of
/// another stage is never shown (FR-53, FR-55, SEC-1). "I'm safe" on a
/// safety check returns to SCR-11 Active journey while a journey goes on
/// ([journeyGoingOn]), and to Home otherwise (SRS 4.5).
String? redirectFor(
  AppStage stage,
  String path, {
  bool journeyGoingOn = false,
}) {
  final route = AppRoute.at(path);
  if (route == null || route.stage == null || route.stage == stage) {
    return null;
  }
  if (route == AppRoute.safetyCheck &&
      stage == AppStage.ready &&
      journeyGoingOn) {
    return AppRoute.journey.path;
  }
  return AppRoute.startOf(stage)?.path;
}

/// The main screen of each tab of the bottom navigation (SRS 4.5).
extension AppTabRoute on AppTab {
  AppRoute get route => switch (this) {
    AppTab.home => AppRoute.home,
    AppTab.journey => AppRoute.journey,
    AppTab.contacts => AppRoute.trustedContacts,
    AppTab.incidents => AppRoute.incidents,
    AppTab.settings => AppRoute.settings,
  };

  /// The tab whose main screen is at [path], or null for any other screen.
  static AppTab? at(String path) {
    for (final tab in AppTab.values) {
      if (tab.route.path == path) {
        return tab;
      }
    }
    return null;
  }
}
