import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:safetysystem/features/journey/presentation/active_journey_controller.dart';
import 'package:safetysystem/features/journey/presentation/active_journey_screen.dart';
import 'package:safetysystem/features/journey/presentation/start_journey_screen.dart';

/// The Journey tab: SCR-11 Active journey while a journey goes on, else
/// SCR-10 Start journey (FR-13, FR-14). It changes by itself as a journey
/// starts or ends, so the end option shows only while one goes on.
class JourneyTabScreen extends ConsumerWidget {
  const JourneyTabScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) =>
      ref.watch(activeJourneyProvider) == null
      ? const StartJourneyScreen()
      : const ActiveJourneyScreen();
}
