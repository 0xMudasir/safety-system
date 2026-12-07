import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_tabler_icons/flutter_tabler_icons.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:safetysystem/core/formatting/phone_number.dart';
import 'package:safetysystem/core/l10n/l10n.dart';
import 'package:safetysystem/core/theme/app_dimensions.dart';
import 'package:safetysystem/core/theme/app_text_styles.dart';
import 'package:safetysystem/core/widgets/app_button.dart';
import 'package:safetysystem/core/widgets/app_card.dart';
import 'package:safetysystem/core/widgets/app_dialog.dart';
import 'package:safetysystem/core/widgets/app_header.dart';
import 'package:safetysystem/core/widgets/app_switch.dart';
import 'package:safetysystem/core/widgets/icon_tile.dart';
import 'package:safetysystem/core/widgets/initials_avatar.dart';
import 'package:safetysystem/core/widgets/inline_error.dart';
import 'package:safetysystem/core/widgets/screen_body.dart';
import 'package:safetysystem/core/widgets/screen_heading.dart';
import 'package:safetysystem/features/contacts/domain/contact_failure.dart';
import 'package:safetysystem/features/contacts/domain/trusted_contact.dart';
import 'package:safetysystem/features/contacts/presentation/contact_messages.dart';
import 'package:safetysystem/features/contacts/presentation/contacts_controller.dart';

/// SCR-18 Contact details: the contact's name, number and status, the SOS
/// alerts and SOS voice switches, and Remove contact (FR-30, FR-52, UC-13 2a,
/// 2b). Each change is saved on the phone and queued for the backend.
class ContactDetailsScreen extends ConsumerStatefulWidget {
  const ContactDetailsScreen({required this.contactId, super.key});

  final String contactId;

  @override
  ConsumerState<ContactDetailsScreen> createState() =>
      _ContactDetailsScreenState();
}

class _ContactDetailsScreenState extends ConsumerState<ContactDetailsScreen> {
  ContactFailure? _failure;
  bool _saving = false;

  /// Runs [change]; returns whether it succeeded.
  Future<bool> _save(
    Future<void> Function(ContactsController contacts) change,
  ) async {
    if (_saving) {
      return false;
    }
    setState(() {
      _saving = true;
      _failure = null;
    });
    try {
      await change(ref.read(contactsProvider.notifier));
      return true;
    } on ContactFailure catch (failure) {
      if (mounted) {
        setState(() => _failure = failure);
      }
      return false;
    } finally {
      if (mounted) {
        setState(() => _saving = false);
      }
    }
  }

  Future<void> _remove(TrustedContact contact) async {
    final l10n = context.l10n;
    final confirmed = await showAppDialog<bool>(
      context: context,
      builder: (dialogContext) => AppDialog(
        icon: TablerIcons.trash,
        title: l10n.contactRemoveTitle(contact.name),
        message: l10n.contactRemoveMessage,
        actions: [
          AppButton(
            label: l10n.cancel,
            kind: AppButtonKind.outline,
            onPressed: () => Navigator.of(dialogContext).pop(false),
          ),
          AppButton(
            label: l10n.contactRemoveConfirm,
            onPressed: () => Navigator.of(dialogContext).pop(true),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) {
      return;
    }
    final removed = await _save((contacts) => contacts.remove(contact.id));
    if (removed && mounted) {
      context.pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final contacts = ref.watch(contactsProvider).value;
    final contact = contacts
        ?.where((contact) => contact.id == widget.contactId)
        .firstOrNull;
    if (contact == null) {
      return const Scaffold();
    }
    final l10n = context.l10n;
    final failure = _failure;
    return Scaffold(
      appBar: AppHeader(title: contact.name, onBack: () => context.pop()),
      body: ScreenBody(
        content: [
          Center(
            child: InitialsAvatar(name: contact.name, size: AvatarSize.profile),
          ),
          const SizedBox(height: AppSpacing.md),
          Center(child: ScreenHeading(contact.name)),
          const SizedBox(height: AppSpacing.xxs),
          Center(
            child: Text(
              readablePhoneNumber(contact.phoneNumber),
              style: AppTextStyles.intro,
              textDirection: TextDirection.ltr,
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          Center(child: contactStatusChip(l10n, contact)),
          const SizedBox(height: AppSpacing.xl),
          AppListCard(
            rows: [
              _switchRow(
                icon: TablerIcons.bell,
                title: l10n.contactSosAlerts,
                subtitle: l10n.contactSosAlertsDetail,
                value: contact.sosSharing,
                onChanged: (on) => _save(
                  (contacts) => contacts.setSosSharing(contact.id, on: on),
                ),
              ),
              _switchRow(
                icon: TablerIcons.microphone,
                title: l10n.contactSosVoice,
                subtitle: l10n.contactSosVoiceDetail,
                value: contact.voiceAuthorized,
                onChanged: (on) => _save(
                  (contacts) => contacts.setVoiceAuthorized(contact.id, on: on),
                ),
              ),
            ],
          ),
          if (failure != null) ...[
            const SizedBox(height: AppSpacing.stack),
            InlineError(message: contactFailureMessage(l10n, failure)),
          ],
        ],
        actions: [
          AppButton(
            label: l10n.contactRemove,
            kind: AppButtonKind.outline,
            icon: TablerIcons.trash,
            onPressed: _saving ? null : () => _remove(contact),
          ),
        ],
      ),
    );
  }

  Widget _switchRow({
    required IconData icon,
    required String title,
    required String subtitle,
    required bool value,
    required ValueChanged<bool> onChanged,
  }) => AppListRow(
    leading: IconTile(icon: icon),
    title: title,
    subtitle: subtitle,
    trailing: AppSwitch(value: value, onChanged: onChanged),
    onTap: () => onChanged(!value),
  );
}
