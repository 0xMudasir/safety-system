import 'package:flutter_tabler_icons/flutter_tabler_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:safetysystem/core/l10n/l10n.dart';
import 'package:safetysystem/core/widgets/status_chip.dart';

/// Whether the phone is online, as a status chip (FR-49).
class ConnectionChip extends StatelessWidget {
  const ConnectionChip({required this.online, super.key});

  /// Null when the phone can't tell: the chip then says Unknown (FR-49).
  final bool? online;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return switch (online) {
      true => StatusChip(
        icon: TablerIcons.wifi,
        label: l10n.connectionOnline,
        tone: StatusTone.positive,
      ),
      false => StatusChip(
        icon: TablerIcons.wifi_off,
        label: l10n.connectionOffline,
      ),
      null => StatusChip(
        icon: TablerIcons.help_circle,
        label: l10n.connectionUnknown,
      ),
    };
  }
}
