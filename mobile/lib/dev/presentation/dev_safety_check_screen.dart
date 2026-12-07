import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:safetysystem/core/domain/enums.dart';
import 'package:safetysystem/core/routing/app_route.dart';
import 'package:safetysystem/core/theme/app_text_styles.dart';
import 'package:safetysystem/core/widgets/app_button.dart';
import 'package:safetysystem/core/widgets/app_header.dart';
import 'package:safetysystem/core/widgets/screen_body.dart';
import 'package:safetysystem/dev/dev_safety_check.dart';
import 'package:safetysystem/features/emergency/presentation/emergency_controller.dart';

/// Starts a safety check after [DevSafetyCheck.wait], then goes Home, so the
/// app can be sent to the background before the check starts. Debug builds
/// only: `--route /dev/safety-check`.
class DevSafetyCheckScreen extends ConsumerWidget {
  const DevSafetyCheckScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) => Scaffold(
    appBar: const AppHeader(title: DevSafetyCheck.title),
    body: ScreenBody(
      content: const [
        Text(DevSafetyCheck.explanation, style: AppTextStyles.intro),
      ],
      actions: [
        AppButton(
          label: DevSafetyCheck.start,
          onPressed: () {
            final controller = ref.read(emergencyProvider.notifier);
            Timer(
              DevSafetyCheck.wait,
              () => unawaited(
                controller.startSafetyCheck(RiskEventReason.riskThreshold),
              ),
            );
            context.go(AppRoute.home.path);
          },
        ),
      ],
    ),
  );
}
