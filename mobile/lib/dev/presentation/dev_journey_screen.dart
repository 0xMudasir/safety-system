import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:safetysystem/core/theme/app_text_styles.dart';
import 'package:safetysystem/core/widgets/app_button.dart';
import 'package:safetysystem/core/widgets/app_header.dart';
import 'package:safetysystem/core/widgets/screen_body.dart';
import 'package:safetysystem/dev/dev_journey_trail.dart';
import 'package:safetysystem/features/journey/presentation/journey_progress_controller.dart';

/// Shows the trail kept for the journey going on and where the user is on
/// it, to check PER-2 and the journey's monitoring on a phone. Debug builds
/// only: `--route /dev/journey`.
class DevJourneyScreen extends ConsumerWidget {
  const DevJourneyScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final trail = ref.watch(devJourneyTrailProvider).value;
    final progress = ref.watch(journeyProgressProvider);
    return Scaffold(
      appBar: const AppHeader(title: DevJourneyTrail.title),
      body: ScreenBody(
        content: [
          const Text(DevJourneyTrail.explanation, style: AppTextStyles.intro),
          if (trail == null)
            const Text(DevJourneyTrail.noJourney)
          else ...[
            Text(trail.countText),
            Text(trail.largestGapText),
            Text(trail.overAllowedText),
            if (progress == null)
              const Text(DevJourneyProgress.waiting)
            else
              for (final text in DevJourneyProgress.textsOf(progress))
                Text(text),
            for (final text in trail.latestTexts) Text(text),
          ],
        ],
        actions: [
          AppButton(
            label: DevJourneyTrail.refresh,
            onPressed: () => ref.invalidate(devJourneyTrailProvider),
          ),
        ],
      ),
    );
  }
}
