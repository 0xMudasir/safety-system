import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:safetysystem/core/routing/app_route.dart';
import 'package:safetysystem/core/routing/app_stage.dart';
import 'package:safetysystem/dev/presentation/widget_gallery_screen.dart';
import 'package:safetysystem/features/account/presentation/profile_screen.dart';
import 'package:safetysystem/features/account/presentation/reset_password_screen.dart';
import 'package:safetysystem/features/account/presentation/sign_in_screen.dart';
import 'package:safetysystem/features/account/presentation/sign_up_screen.dart';
import 'package:safetysystem/features/account/presentation/verify_email_screen.dart';
import 'package:safetysystem/features/account/presentation/welcome_screen.dart';
import 'package:safetysystem/features/contacts/presentation/add_contact_screen.dart';
import 'package:safetysystem/features/contacts/presentation/contact_details_screen.dart';
import 'package:safetysystem/features/contacts/presentation/invitations_screen.dart';
import 'package:safetysystem/features/contacts/presentation/trusted_contacts_screen.dart';
import 'package:safetysystem/features/home/presentation/home_screen.dart';
import 'package:safetysystem/features/onboarding/presentation/app_blocked_screen.dart';
import 'package:safetysystem/features/onboarding/presentation/before_you_start_screen.dart';

/// The app's navigation (DECISIONS A3.2). Each screen belongs to a stage, and
/// whenever the stage changes the user is moved to the screens of the new one
/// (UC-01, FR-50, FR-55).
final routerProvider = Provider<GoRouter>((ref) {
  final stage = ValueNotifier(ref.read(appStageProvider));
  ref.listen(appStageProvider, (_, next) => stage.value = next);
  final router = GoRouter(
    initialLocation: AppRoute.home.path,
    refreshListenable: stage,
    redirect: (context, state) => redirectFor(stage.value, state.uri.path),
    routes: [
      _route(AppRoute.home, const HomeScreen()),
      _route(AppRoute.welcome, const WelcomeScreen()),
      _route(AppRoute.signUp, const SignUpScreen()),
      _route(AppRoute.verifyEmail, const VerifyEmailScreen()),
      _route(AppRoute.signIn, const SignInScreen()),
      _route(AppRoute.resetPassword, const ResetPasswordScreen()),
      _route(AppRoute.profile, const ProfileScreen()),
      _route(AppRoute.beforeYouStart, const BeforeYouStartScreen()),
      _route(AppRoute.appBlocked, const AppBlockedScreen()),
      _route(AppRoute.trustedContacts, const TrustedContactsScreen()),
      _route(AppRoute.addContact, const AddContactScreen()),
      GoRoute(
        path: AppRoute.contactDetails.path,
        name: AppRoute.contactDetails.name,
        builder: (context, state) => ContactDetailsScreen(
          contactId:
              state.uri.queryParameters[AppRoute.contactIdParameter] ?? '',
        ),
      ),
      _route(AppRoute.invitations, const InvitationsScreen()),
      // Left out of release builds, so the gallery is never shipped.
      if (kDebugMode)
        _route(AppRoute.widgetGallery, const WidgetGalleryScreen()),
    ],
  );
  ref.onDispose(() {
    router.dispose();
    stage.dispose();
  });
  return router;
});

GoRoute _route(AppRoute route, Widget screen) => GoRoute(
  path: route.path,
  name: route.name,
  builder: (context, state) => screen,
);
