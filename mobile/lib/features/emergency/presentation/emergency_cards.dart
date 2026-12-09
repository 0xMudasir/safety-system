import 'package:flutter_tabler_icons/flutter_tabler_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:safetysystem/core/domain/enums.dart';
import 'package:safetysystem/core/formatting/clock_time.dart';
import 'package:safetysystem/core/formatting/name_list.dart';
import 'package:safetysystem/core/l10n/generated/app_localizations.dart';
import 'package:safetysystem/core/l10n/l10n.dart';
import 'package:safetysystem/core/platform/map_view.dart';
import 'package:safetysystem/core/theme/app_colors.dart';
import 'package:safetysystem/core/theme/app_dimensions.dart';
import 'package:safetysystem/core/theme/app_text_styles.dart';
import 'package:safetysystem/core/widgets/app_card.dart';
import 'package:safetysystem/core/widgets/app_map.dart';
import 'package:safetysystem/core/widgets/initials_avatar.dart';
import 'package:safetysystem/core/widgets/status_chip.dart';
import 'package:safetysystem/features/emergency/domain/emergency_overview.dart';
import 'package:safetysystem/features/emergency/domain/incident.dart';

/// SCR-13's location card: who sees the user's location, and when it was
/// last taken (FR-24, FR-36). Screen readers read it as one item.
class EmergencyLocationCard extends StatelessWidget {
  const EmergencyLocationCard({required this.overview, super.key});

  final EmergencyOverview overview;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final names = [for (final alert in overview.alerts) alert.contactName];
    final status = switch (overview.location) {
      null => l10n.emergencyLocationFinding,
      LocationEvidence(isAvailable: false) => l10n.emergencyLocationUnavailable,
      final LocationEvidence taken => l10n.emergencyLocationUpdated(
        clockTimeOf(context, taken.recordedAt),
      ),
    };
    final fix = overview.location?.fix;
    return MergeSemantics(
      child: AppCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                const Icon(
                  TablerIcons.map_pin,
                  size: AppSizes.cardIcon,
                  color: AppColors.ink,
                ),
                const SizedBox(width: AppSpacing.marker),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        names.isEmpty
                            ? l10n.emergencyLocationOwn
                            : l10n.emergencyLocationSharing,
                        style: AppTextStyles.rowTitle,
                      ),
                      if (names.isNotEmpty)
                        Text(
                          l10n.emergencyLocationWith(nameListOf(names, l10n)),
                          style: AppTextStyles.rowSubtitle,
                        ),
                      Text(status, style: AppTextStyles.rowSubtitle),
                    ],
                  ),
                ),
              ],
            ),
            if (fix != null) ...[
              const SizedBox(height: AppSpacing.md),
              AppMap(
                scene: MapScene([
                  MapMarker(
                    MapMarkerKind.sharedLocation,
                    latitude: fix.latitude,
                    longitude: fix.longitude,
                  ),
                ]),
                label: l10n.sharedLocationMapLabel,
                height: AppSizes.cardMapHeight,
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// SCR-13's alerts card: each contact's alert and its status, which changes
/// as the alert is sent (FR-27).
class EmergencyAlertsCard extends StatelessWidget {
  const EmergencyAlertsCard({required this.alerts, super.key});

  final List<ContactAlert> alerts;

  @override
  Widget build(BuildContext context) => AppCard(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        Semantics(
          header: true,
          child: Text(
            context.l10n.emergencyAlertsTitle,
            style: AppTextStyles.rowTitle,
          ),
        ),
        for (final alert in alerts) ...[
          const SizedBox(height: AppSpacing.lg),
          _AlertRow(alert: alert),
        ],
      ],
    ),
  );
}

/// One contact's alert: who, how it was sent, and its status at the end of
/// the row. When the status doesn't fit beside the name, as at a large text
/// size, it moves under it (UI-3).
class _AlertRow extends StatelessWidget {
  const _AlertRow({required this.alert});

  final ContactAlert alert;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final status = _statusOf(alert, l10n);
    return MergeSemantics(
      child: Row(
        children: [
          InitialsAvatar(name: alert.contactName, size: AvatarSize.small),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: AppSpacing.md,
              runSpacing: AppSpacing.xs,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(alert.contactName, style: AppTextStyles.rowTitle),
                    Text(switch (alert.channel) {
                      AlertChannel.push => l10n.emergencyAlertPush,
                      AlertChannel.sms => l10n.emergencyAlertSms,
                      null => l10n.emergencyAlertNotSent,
                    }, style: AppTextStyles.rowSubtitle),
                  ],
                ),
                StatusChip(
                  icon: status.icon,
                  label: status.label,
                  tone: status.tone,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// A push that succeeded has reached the contact's app; an SMS that succeeded
/// has only left the phone, so it reads Sent (Figma).
({IconData icon, String label, StatusTone tone}) _statusOf(
  ContactAlert alert,
  AppLocalizations l10n,
) => switch ((alert.status, alert.channel)) {
  (AlertStatus.successful, AlertChannel.push) => (
    icon: TablerIcons.check,
    label: l10n.alertDelivered,
    tone: StatusTone.positive,
  ),
  (AlertStatus.successful, _) => (
    icon: TablerIcons.check,
    label: l10n.alertSent,
    tone: StatusTone.neutral,
  ),
  (AlertStatus.pending, _) => (
    icon: TablerIcons.clock,
    label: l10n.alertPending,
    tone: StatusTone.neutral,
  ),
  (AlertStatus.retrying, _) => (
    icon: TablerIcons.refresh,
    label: l10n.alertRetrying,
    tone: StatusTone.neutral,
  ),
  (AlertStatus.failed, _) => (
    icon: TablerIcons.x,
    label: l10n.alertFailed,
    tone: StatusTone.neutral,
  ),
};
