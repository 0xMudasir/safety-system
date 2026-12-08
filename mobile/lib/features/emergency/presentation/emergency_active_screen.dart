import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_tabler_icons/flutter_tabler_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:safetysystem/core/di/sync_providers.dart';
import 'package:safetysystem/core/formatting/clock_time.dart';
import 'package:safetysystem/core/l10n/l10n.dart';
import 'package:safetysystem/core/theme/app_dimensions.dart';
import 'package:safetysystem/core/theme/app_text_styles.dart';
import 'package:safetysystem/core/widgets/app_button.dart';
import 'package:safetysystem/core/widgets/app_dialog.dart';
import 'package:safetysystem/core/widgets/app_header.dart';
import 'package:safetysystem/core/widgets/banners.dart';
import 'package:safetysystem/core/widgets/connection_chip.dart';
import 'package:safetysystem/core/widgets/screen_body.dart';
import 'package:safetysystem/features/alerts/presentation/alert_retry_controller.dart';
import 'package:safetysystem/features/emergency/domain/emergency_state.dart';
import 'package:safetysystem/features/emergency/presentation/emergency_cards.dart';
import 'package:safetysystem/features/emergency/presentation/emergency_controller.dart';
import 'package:safetysystem/features/emergency/presentation/end_emergency_dialog.dart';

/// SCR-13 Emergency active: shown while an emergency is going on, with no
/// back arrow and no bottom navigation (UC-02, USE-2). Each contact's alert
/// shows as it changes, with a note while one waits for a retry (FR-27,
/// FR-25). "I'm safe" asks to confirm on SCR-15, then ends the emergency
/// (FR-1).
class EmergencyActiveScreen extends ConsumerWidget {
  const EmergencyActiveScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final emergency = ref.watch(emergencyProvider);
    return Scaffold(
      appBar: AppHeader(
        title: context.l10n.emergencyActiveTitle,
        emergencyDot: true,
      ),
      body: switch (emergency) {
        EmergencyActive() => _ActiveEmergency(emergency: emergency),
        NoEmergency() || SafetyCheckPending() => const SizedBox.shrink(),
      },
    );
  }
}

class _ActiveEmergency extends ConsumerWidget {
  const _ActiveEmergency({required this.emergency});

  final EmergencyActive emergency;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final overview = ref.watch(emergencyOverviewProvider).value;
    final contactsGetAlerts = overview == null || overview.alerts.isNotEmpty;
    return ScreenBody(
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
        if (!contactsGetAlerts) ...[
          const SizedBox(height: AppSpacing.md),
          NoteBanner(
            icon: TablerIcons.users,
            message: l10n.emergencyNoContacts,
            announce: true,
          ),
        ],
        if (overview != null) ...[
          const SizedBox(height: AppSpacing.md),
          EmergencyLocationCard(overview: overview),
          if (overview.alerts.isNotEmpty) ...[
            if (ref.watch(alertRetryProvider)) ...[
              const SizedBox(height: AppSpacing.md),
              NoteBanner(
                icon: TablerIcons.phone_call,
                message: l10n.emergencyAlertsWaiting,
                announce: true,
              ),
            ],
            const SizedBox(height: AppSpacing.md),
            EmergencyAlertsCard(alerts: overview.alerts),
          ],
        ],
        const SizedBox(height: AppSpacing.md),
        // TODO(V2): Hold to talk above "I'm safe", once SOS voice is built.
        // TODO(I2): Add details beside "I'm safe", once incident details are
        // built.
        AppButton(
          kind: AppButtonKind.safe,
          icon: TablerIcons.circle_check,
          label: l10n.imSafe,
          onPressed: () => unawaited(
            _confirmEnd(context, ref, contactsGetAlerts: contactsGetAlerts),
          ),
        ),
      ],
      actions: const [],
    );
  }

  /// SCR-15: the emergency ends only when the user confirms (FR-1).
  Future<void> _confirmEnd(
    BuildContext context,
    WidgetRef ref, {
    required bool contactsGetAlerts,
  }) async {
    final confirmed = await showAppDialog<bool>(
      context: context,
      builder: (context) =>
          EndEmergencyDialog(contactsGetAlerts: contactsGetAlerts),
    );
    if ((confirmed ?? false) && context.mounted) {
      await ref.read(emergencyProvider.notifier).endEmergency();
    }
  }
}
