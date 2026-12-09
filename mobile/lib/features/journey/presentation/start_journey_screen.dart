import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_tabler_icons/flutter_tabler_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:safetysystem/core/l10n/l10n.dart';
import 'package:safetysystem/core/theme/app_colors.dart';
import 'package:safetysystem/core/theme/app_dimensions.dart';
import 'package:safetysystem/core/widgets/app_card.dart';
import 'package:safetysystem/core/widgets/app_header.dart';
import 'package:safetysystem/core/widgets/app_map.dart';
import 'package:safetysystem/core/widgets/app_text_field.dart';
import 'package:safetysystem/core/widgets/banners.dart';
import 'package:safetysystem/core/widgets/screen_body.dart';
import 'package:safetysystem/features/journey/domain/destination.dart';
import 'package:safetysystem/features/journey/presentation/start_journey_controller.dart';

/// SCR-10 Start journey (FR-13): the destination search, the places it finds
/// and the map with the user and the chosen destination.
class StartJourneyScreen extends ConsumerStatefulWidget {
  const StartJourneyScreen({super.key});

  @override
  ConsumerState<StartJourneyScreen> createState() => _StartJourneyScreenState();
}

class _StartJourneyScreenState extends ConsumerState<StartJourneyScreen> {
  final _search = TextEditingController();

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final journey = ref.watch(startJourneyProvider);
    final controller = ref.read(startJourneyProvider.notifier);
    return Scaffold(
      appBar: AppHeader(title: l10n.startJourney),
      body: ScreenBody(
        content: [
          AppTextField(
            label: l10n.destinationSearchLabel,
            icon: TablerIcons.search,
            labelInside: true,
            controller: _search,
            textInputAction: TextInputAction.search,
            onChanged: controller.type,
            onSubmitted: controller.submit,
            onClear: () {
              _search.clear();
              controller.clear();
            },
          ),
          const SizedBox(height: AppSpacing.md),
          // One place for whatever the search shows, so the map below keeps
          // its place in the list and isn't made again.
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: _searchResult(context, journey),
          ),
          AppMap(
            scene: journey.scene,
            label: l10n.journeyMapLabel,
            height: AppSizes.journeyMapHeight,
          ),
          // TODO(J2): the driving route on the map, its distance and arrival
          // time, the note that the route is kept on the phone, and Start
          // monitoring.
        ],
        actions: const [],
      ),
    );
  }

  List<Widget> _searchResult(BuildContext context, StartJourneyState journey) {
    final l10n = context.l10n;
    final note = switch (journey.status) {
      DestinationSearchStatus.idle || DestinationSearchStatus.found => null,
      DestinationSearchStatus.searching => l10n.destinationSearching,
      DestinationSearchStatus.nothingFound => l10n.destinationNotFound,
      DestinationSearchStatus.unreachable => l10n.destinationSearchOffline,
      DestinationSearchStatus.unavailable => l10n.destinationSearchUnavailable,
    };
    return [
      if (note != null)
        NoteBanner(
          icon: TablerIcons.info_circle,
          message: note,
          announce: true,
        ),
      if (journey.status == DestinationSearchStatus.found)
        AppListCard(
          rows: [
            for (final place in journey.places)
              AppListRow(
                title: place.name,
                subtitle: place.address.isEmpty ? null : place.address,
                leading: const Icon(
                  TablerIcons.map_pin,
                  size: AppSizes.rowIcon,
                  color: AppColors.ink,
                ),
                onTap: () => _choose(place),
              ),
          ],
        ),
      if (note != null || journey.status == DestinationSearchStatus.found)
        const SizedBox(height: AppSpacing.md),
    ];
  }

  void _choose(Destination place) {
    _search.text = place.name;
    FocusScope.of(context).unfocus();
    ref.read(startJourneyProvider.notifier).choose(place);
  }
}
