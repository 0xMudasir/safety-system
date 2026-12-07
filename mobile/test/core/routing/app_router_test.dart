import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:safetysystem/core/di/core_providers.dart';
import 'package:safetysystem/core/routing/app_route.dart';
import 'package:safetysystem/core/routing/app_router.dart';
import 'package:safetysystem/core/widgets/app_navigation_bar.dart';

import '../../support/fake_app_foreground.dart';

void main() {
  group('routerProvider (SRS 4.5)', () {
    late List<RouteBase> topLevel;

    setUp(() {
      final container = ProviderContainer(
        overrides: [
          appForegroundProvider.overrideWithValue(FakeAppForeground()),
        ],
      );
      addTearDown(container.dispose);
      topLevel = container.read(routerProvider).configuration.routes;
    });

    test('gives every AppRoute a screen, and has no other route', () {
      final routes = [
        for (final route in topLevel)
          if (route is ShellRoute) ...route.routes else route,
      ].cast<GoRoute>();

      expect(
        routes.map((route) => route.name),
        unorderedEquals(AppRoute.values.map((route) => route.name)),
      );
      for (final route in routes) {
        expect(route.path, AppRoute.values.byName(route.name!).path);
      }
    });

    test('SRS 4.5 the five main screens share the bottom navigation, and the '
        'screens opened from them cover it', () {
      final shell = topLevel.whereType<ShellRoute>().single;

      expect(
        shell.routes.cast<GoRoute>().map((route) => route.path),
        AppTab.values.map((tab) => tab.route.path),
      );
      expect(
        topLevel.whereType<GoRoute>().map((route) => route.path),
        isNot(anyElement(isIn(AppTab.values.map((tab) => tab.route.path)))),
      );
    });
  });
}
