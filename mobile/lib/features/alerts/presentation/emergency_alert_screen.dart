import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_tabler_icons/flutter_tabler_icons.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:safetysystem/core/formatting/clock_time.dart';
import 'package:safetysystem/core/formatting/coordinates.dart';
import 'package:safetysystem/core/l10n/l10n.dart';
import 'package:safetysystem/core/platform/location_source.dart';
import 'package:safetysystem/core/platform/map_view.dart';
import 'package:safetysystem/core/theme/app_dimensions.dart';
import 'package:safetysystem/core/theme/app_text_styles.dart';
import 'package:safetysystem/core/widgets/app_card.dart';
import 'package:safetysystem/core/widgets/app_header.dart';
import 'package:safetysystem/core/widgets/app_map.dart';
import 'package:safetysystem/core/widgets/banners.dart';
import 'package:safetysystem/core/widgets/screen_body.dart';
import 'package:safetysystem/features/alerts/domain/received_emergency.dart';
import 'package:safetysystem/features/alerts/presentation/received_emergency_controller.dart';

/// SCR-20 Emergency alert received: on a trusted contact's phone, whose
/// emergency it is, and their latest location and when it was taken, asked
/// for again while the screen is open (FR-22, FR-24, UC-08, UC-09).
class EmergencyAlertScreen extends ConsumerWidget {
  const EmergencyAlertScreen({required this.incidentId, super.key});

  final String incidentId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final view = ref.watch(receivedEmergencyProvider(incidentId));
    final offline = switch (view) {
      ReceivedEmergencyOngoing(current: false) ||
      ReceivedEmergencyUnreachable() => true,
      _ => false,
    };
    return Scaffold(
      appBar: switch (view) {
        ReceivedEmergencyOngoing(:final emergency) => AppHeader(
          title: l10n.pushEmergencyTitle(emergency.userName),
          emergencyDot: true,
          onBack: () => context.pop(),
        ),
        _ => AppHeader(
          title: l10n.emergencyAlertTitle,
          onBack: () => context.pop(),
        ),
      },
      body: Column(
        children: [
          if (offline) OfflineBanner(message: l10n.emergencyAlertOffline),
          Expanded(
            child: ScreenBody(
              content: switch (view) {
                ReceivedEmergencyLoading() => const [
                  Center(child: CircularProgressIndicator()),
                ],
                // TODO(V3): the SOS voice status, under the card.
                // TODO(V2): Hold to talk, under the SOS voice status.
                ReceivedEmergencyOngoing(:final emergency) => [
                  if (emergency.latestLocation case final location?) ...[
                    AppMap(
                      scene: MapScene([
                        MapMarker(
                          MapMarkerKind.sharedLocation,
                          latitude: location.latitude,
                          longitude: location.longitude,
                        ),
                      ]),
                      label: l10n.sharedLocationMapLabel,
                      height: AppSizes.journeyMapHeight,
                    ),
                    const SizedBox(height: AppSpacing.md),
                  ],
                  _LocationCard(location: emergency.latestLocation),
                ],
                ReceivedEmergencyOver() => [
                  NoteBanner(
                    icon: TablerIcons.info_circle,
                    message: l10n.emergencyAlertOver,
                    announce: true,
                  ),
                ],
                ReceivedEmergencyUnreachable() => const [],
              },
              actions: const [],
            ),
          ),
        ],
      ),
    );
  }
}

/// The latest location the person's phone shared, and when it was taken
/// (FR-24). Screen readers read it as one item.
class _LocationCard extends StatelessWidget {
  const _LocationCard({required this.location});

  final LocationFix? location;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final location = this.location;
    return MergeSemantics(
      child: AppCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              l10n.emergencyAlertLatestLocation,
              style: AppTextStyles.rowSubtitle,
            ),
            if (location == null)
              Text(
                l10n.emergencyAlertNoLocation,
                style: AppTextStyles.cardValue,
              )
            else ...[
              Text(
                coordinatesOf(location.latitude, location.longitude),
                style: AppTextStyles.cardValue,
                textDirection: TextDirection.ltr,
              ),
              const SizedBox(height: AppSpacing.xxs),
              Text(
                l10n.emergencyAlertRecordedAt(
                  clockTimeOf(context, location.recordedAt),
                ),
                style: AppTextStyles.rowSubtitle,
              ),
            ],
          ],
        ),
      ),
    );
  }
}
