import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_tabler_icons/flutter_tabler_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:safetysystem/core/di/sync_providers.dart';
import 'package:safetysystem/core/formatting/clock_time.dart';
import 'package:safetysystem/core/l10n/l10n.dart';
import 'package:safetysystem/core/theme/app_dimensions.dart';
import 'package:safetysystem/core/theme/app_text_styles.dart';
import 'package:safetysystem/core/widgets/app_header.dart';
import 'package:safetysystem/core/widgets/banners.dart';
import 'package:safetysystem/core/widgets/connection_chip.dart';
import 'package:safetysystem/core/widgets/screen_body.dart';
import 'package:safetysystem/features/emergency/domain/emergency_state.dart';
import 'package:safetysystem/features/emergency/presentation/emergency_controller.dart';

/// SCR-13 Emergency active: shown while an emergency is going on, with no
/// back arrow and no bottom navigation (UC-02, USE-2).
class EmergencyActiveScreen extends ConsumerWidget {
  const EmergencyActiveScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final emergency = ref.watch(emergencyProvider);
    return Scaffold(
      appBar: AppHeader(title: l10n.emergencyActiveTitle),
      body: switch (emergency) {
        EmergencyActive() => ScreenBody(
          content: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    l10n.emergencyStartedAt(
                      clockTimeOf(context, emergency.incident.startedAt),
                    ),
                    style: AppTextStyles.body,
                  ),
                ),
                const SizedBox(width: AppSpacing.md),
                switch (ref.watch(connectionProvider)) {
                  AsyncData(:final value) => ConnectionChip(online: value),
                  AsyncError() => const ConnectionChip(online: null),
                  _ => const SizedBox.shrink(),
                },
              ],
            ),
            if (!emergency.savedOnPhone) ...[
              const SizedBox(height: AppSpacing.md),
              NoteBanner(
                icon: TablerIcons.alert_triangle,
                message: l10n.emergencyNotSaved,
                announce: true,
              ),
            ],
            // TODO(E2): the location card, the alert status per contact and
            // "I'm safe" (FR-1, FR-27); and what to do when no contact gets
            // the alerts (FR-1).
          ],
          actions: const [],
        ),
        NoEmergency() => const SizedBox.shrink(),
      },
    );
  }
}
