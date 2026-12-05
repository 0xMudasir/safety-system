import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:safetysystem/core/routing/app_route.dart';
import 'package:safetysystem/dev/presentation/widget_gallery_screen.dart';
import 'package:safetysystem/features/account/presentation/account_controller.dart';
import 'package:safetysystem/features/account/presentation/profile_screen.dart';
import 'package:safetysystem/features/account/presentation/reset_password_screen.dart';
import 'package:safetysystem/features/account/presentation/sign_in_screen.dart';
import 'package:safetysystem/features/account/presentation/sign_up_screen.dart';
import 'package:safetysystem/features/account/presentation/verify_email_screen.dart';
import 'package:safetysystem/features/account/presentation/welcome_screen.dart';
import 'package:safetysystem/features/home/presentation/home_screen.dart';

/// The app's navigation (DECISIONS A3.2). Each screen belongs to an account
/// stage, and whenever the stage changes the user is moved to the screens of
/// the new one (UC-01). The redirects for onboarding and App blocked come
/// with those screens (F7).
final routerProvider = Provider<GoRouter>((ref) {
  final stage = ValueNotifier(ref.read(accountProvider));
  ref.listen(accountProvider, (_, next) => stage.value = next);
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
