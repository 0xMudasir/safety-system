import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:safetysystem/core/routing/app_route.dart';
import 'package:safetysystem/dev/presentation/widget_gallery_screen.dart';
import 'package:safetysystem/features/home/presentation/home_screen.dart';

/// The app's navigation (DECISIONS A3.2). The redirects for sign-in, onboarding
/// and App blocked come with those screens (F6, F7).
final routerProvider = Provider<GoRouter>((ref) {
  final router = GoRouter(
    initialLocation: AppRoute.home.path,
    routes: [
      GoRoute(
        path: AppRoute.home.path,
        name: AppRoute.home.name,
        builder: (context, state) => const HomeScreen(),
      ),
      // Left out of release builds, so the gallery is never shipped.
      if (kDebugMode)
        GoRoute(
          path: AppRoute.widgetGallery.path,
          name: AppRoute.widgetGallery.name,
          builder: (context, state) => const WidgetGalleryScreen(),
        ),
    ],
  );
  ref.onDispose(router.dispose);
  return router;
});
