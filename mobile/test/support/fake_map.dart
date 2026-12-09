import 'package:flutter_riverpod/misc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:safetysystem/core/di/core_providers.dart';
import 'package:safetysystem/core/platform/map_view.dart';

/// Stands in for the native map, which widget tests can't show; tests read
/// the scene it was given.
class FakeMap extends StatelessWidget {
  const FakeMap(this.scene, {super.key});

  final MapScene scene;

  @override
  Widget build(BuildContext context) => const SizedBox.expand();
}

/// Puts [FakeMap] in place of the app's maps.
final Override fakeMapOverride = mapViewProvider.overrideWithValue(FakeMap.new);

/// The scene of the one map on screen.
MapScene shownMap(WidgetTester tester) =>
    tester.widget<FakeMap>(find.byType(FakeMap)).scene;
