import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:safetysystem/core/di/core_providers.dart';
import 'package:safetysystem/core/platform/map_view.dart';
import 'package:safetysystem/core/theme/app_dimensions.dart';

/// A map with rounded corners, [height] high and as wide as its place, that
/// shows [scene]. Screen readers read [label] for it, as a map can't be read.
class AppMap extends ConsumerWidget {
  const AppMap({
    required this.scene,
    required this.label,
    required this.height,
    super.key,
  });

  final MapScene scene;
  final String label;
  final double height;

  @override
  Widget build(BuildContext context, WidgetRef ref) => Semantics(
    label: label,
    image: true,
    child: ExcludeSemantics(
      child: ClipRRect(
        borderRadius: const BorderRadius.all(Radius.circular(AppRadii.map)),
        child: SizedBox(
          height: height,
          width: double.infinity,
          child: ref.watch(mapViewProvider)(scene),
        ),
      ),
    ),
  );
}
