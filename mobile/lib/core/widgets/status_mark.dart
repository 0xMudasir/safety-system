import 'package:flutter/widgets.dart';
import 'package:flutter_tabler_icons/flutter_tabler_icons.dart';
import 'package:safetysystem/core/theme/app_colors.dart';
import 'package:safetysystem/core/theme/app_dimensions.dart';

/// The round mark at the end of an item: a white check on green when it is
/// done, as the Figma shows for statuses that are fine, or a white cross on
/// grey when it is off. Screen readers read [label].
class StatusMark extends StatelessWidget {
  const StatusMark({required this.done, required this.label, super.key});

  final bool done;
  final String label;

  @override
  Widget build(BuildContext context) => Semantics(
    label: label,
    child: Container(
      width: AppSizes.statusMark,
      height: AppSizes.statusMark,
      decoration: BoxDecoration(
        color: done ? AppColors.safe : AppColors.offMark,
        shape: BoxShape.circle,
      ),
      child: Icon(
        done ? TablerIcons.check : TablerIcons.x,
        size: done ? AppSizes.doneMarkIcon : AppSizes.offMarkIcon,
        color: AppColors.onInk,
      ),
    ),
  );
}
