import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:safetysystem/core/di/core_providers.dart';
import 'package:safetysystem/core/routing/app_route.dart';
import 'package:safetysystem/core/routing/app_router.dart';

import '../../support/fake_app_foreground.dart';

void main() {
  group('routerProvider (SRS 4.5)', () {
    test('gives every AppRoute a screen, and has no other route', () {
      final container = ProviderContainer(
        overrides: [
          appForegroundProvider.overrideWithValue(FakeAppForeground()),
        ],
      );
      addTearDown(container.dispose);

      final routes = container
          .read(routerProvider)
          .configuration
          .routes
          .whereType<GoRoute>();

      expect(
        routes.map((route) => route.path),
        AppRoute.values.map((route) => route.path),
      );
      expect(
        routes.map((route) => route.name),
        AppRoute.values.map((route) => route.name),
      );
    });
  });
}
