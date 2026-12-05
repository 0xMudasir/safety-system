import 'package:flutter_tabler_icons/flutter_tabler_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:safetysystem/core/l10n/generated/app_localizations.dart';
import 'package:safetysystem/core/l10n/l10n.dart';
import 'package:safetysystem/core/theme/app_colors.dart';
import 'package:safetysystem/core/theme/app_dimensions.dart';
import 'package:safetysystem/core/theme/app_text_styles.dart';

/// The five main screens, in the order of the bottom navigation (SRS 4.5).
enum AppTab {
  home(TablerIcons.home),
  journey(TablerIcons.route),
  contacts(TablerIcons.users),
  incidents(TablerIcons.file_text),
  settings(TablerIcons.settings);

  const AppTab(this.icon);

  final IconData icon;

  String label(AppLocalizations l10n) => switch (this) {
    home => l10n.tabHome,
    journey => l10n.tabJourney,
    contacts => l10n.tabContacts,
    incidents => l10n.tabIncidents,
    settings => l10n.tabSettings,
  };
}

/// The black bottom navigation of the main screens. The tab on screen is
/// white on a grey pill; the others are grey (SRS 4.5).
class AppNavigationBar extends StatelessWidget {
  const AppNavigationBar({
    required this.selected,
    required this.onSelected,
    super.key,
  });

  final AppTab selected;
  final ValueChanged<AppTab> onSelected;

  @override
  Widget build(BuildContext context) => Material(
    color: AppColors.ink,
    child: SafeArea(
      top: false,
      child: Row(
        children: [
          for (final tab in AppTab.values)
            Expanded(
              child: _TabButton(
                tab: tab,
                isSelected: tab == selected,
                onTap: () => onSelected(tab),
              ),
            ),
        ],
      ),
    ),
  );
}

class _TabButton extends StatelessWidget {
  const _TabButton({
    required this.tab,
    required this.isSelected,
    required this.onTap,
  });

  final AppTab tab;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = isSelected ? AppColors.onInk : AppColors.inactive;
    return Semantics(
      container: true,
      button: true,
      selected: isSelected,
      child: InkResponse(
        onTap: onTap,
        containedInkWell: true,
        highlightShape: BoxShape.rectangle,
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            minHeight: AppSizes.navigationBarHeight,
          ),
          child: Center(
            heightFactor: 1,
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: AppSpacing.xxs),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: AppSizes.navigationIndicatorWidth,
                    height: AppSizes.navigationIndicatorHeight,
                    decoration: isSelected
                        ? const ShapeDecoration(
                            shape: StadiumBorder(),
                            color: AppColors.navigationIndicator,
                          )
                        : null,
                    child: Icon(
                      tab.icon,
                      size: AppSizes.navigationIcon,
                      color: color,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xxs),
                  Text(
                    tab.label(context.l10n),
                    style: AppTextStyles.navigationLabel.copyWith(color: color),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
