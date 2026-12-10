import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:safetysystem/core/theme/app_text_styles.dart';
import 'package:safetysystem/core/widgets/app_button.dart';
import 'package:safetysystem/core/widgets/app_header.dart';
import 'package:safetysystem/core/widgets/screen_body.dart';
import 'package:safetysystem/dev/dev_journey_trail.dart';

/// Shows the trail kept for the journey going on, to check PER-2 on a phone.
/// Debug builds only: `--route /dev/journey`.
class DevJourneyScreen extends ConsumerWidget {
  const DevJourneyScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final trail = ref.watch(devJourneyTrailProvider).value;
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
