import 'package:flutter/semantics.dart';
import 'package:material_ui/material_ui.dart';
import 'package:safetysystem/core/l10n/l10n.dart';
import 'package:safetysystem/core/theme/app_dimensions.dart';
import 'package:safetysystem/core/theme/app_text_styles.dart';
import 'package:safetysystem/core/widgets/emphasis_text.dart';
import 'package:safetysystem/core/widgets/initials_avatar.dart';
import 'package:safetysystem/features/contacts/domain/trusted_contact.dart';
import 'package:safetysystem/features/contacts/presentation/contact_messages.dart';

/// A contact on SCR-16: avatar, name, what they get or where their invite
/// stands, and the Active or Pending chip. Tapping the row opens SCR-18. A
/// pending contact's line ends with Resend, which has its own full-size touch
/// area and is a screen-reader action of the row (UI-7).
class ContactRow extends StatelessWidget {
  const ContactRow({
    required this.contact,
    required this.onOpen,
    required this.onResend,
    super.key,
  });

  final TrustedContact contact;
  final VoidCallback onOpen;
  final VoidCallback onResend;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final pending = !contact.isActive;
    return MergeSemantics(
      child: Semantics(
        customSemanticsActions: pending
            ? {CustomSemanticsAction(label: l10n.contactResend): onResend}
            : null,
        child: InkWell(
          onTap: onOpen,
          child: Padding(
            padding: EdgeInsetsDirectional.only(
              start: AppSpacing.lg,
              end: AppSpacing.lg,
              top: AppSpacing.md,
              bottom: pending ? 0 : AppSpacing.md,
            ),
            child: Row(
              children: [
                InitialsAvatar(name: contact.name),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(contact.name, style: AppTextStyles.rowTitle),
                      if (pending)
                        _ResendLine(contact: contact, onResend: onResend)
                      else
                        Text(
                          contactDetailLine(l10n, contact),
                          style: AppTextStyles.rowSubtitle,
                        ),
                    ],
                  ),
                ),
                const SizedBox(width: AppSpacing.md),
                contactStatusChip(l10n, contact),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// "Invite sent · Resend": the whole line resends, as tall as a touch area.
class _ResendLine extends StatelessWidget {
  const _ResendLine({required this.contact, required this.onResend});

  final TrustedContact contact;
  final VoidCallback onResend;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return InkWell(
      onTap: onResend,
      excludeFromSemantics: true,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: AppSizes.minTouchTarget),
        child: Align(
          alignment: AlignmentDirectional.centerStart,
          heightFactor: 1,
          child: EmphasisText(
            text: l10n.contactSummary(
              contactDetailLine(l10n, contact),
              l10n.contactResend,
            ),
            emphasis: l10n.contactResend,
            style: AppTextStyles.rowSubtitle,
            emphasisStyle: AppTextStyles.rowLink,
          ),
        ),
      ),
    );
  }
}
