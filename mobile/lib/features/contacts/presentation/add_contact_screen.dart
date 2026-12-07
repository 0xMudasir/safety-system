import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_tabler_icons/flutter_tabler_icons.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:safetysystem/core/l10n/l10n.dart';
import 'package:safetysystem/core/platform/phone_contacts.dart';
import 'package:safetysystem/core/theme/app_dimensions.dart';
import 'package:safetysystem/core/theme/app_text_styles.dart';
import 'package:safetysystem/core/widgets/app_button.dart';
import 'package:safetysystem/core/widgets/app_card.dart';
import 'package:safetysystem/core/widgets/app_header.dart';
import 'package:safetysystem/core/widgets/app_radio.dart';
import 'package:safetysystem/core/widgets/app_text_field.dart';
import 'package:safetysystem/core/widgets/banners.dart';
import 'package:safetysystem/core/widgets/initials_avatar.dart';
import 'package:safetysystem/core/widgets/inline_error.dart';
import 'package:safetysystem/core/widgets/screen_body.dart';
import 'package:safetysystem/features/contacts/contacts_providers.dart';
import 'package:safetysystem/features/contacts/domain/contact_failure.dart';
import 'package:safetysystem/features/contacts/domain/contact_fields.dart';
import 'package:safetysystem/features/contacts/domain/trusted_contact.dart';
import 'package:safetysystem/features/contacts/presentation/contact_messages.dart';
import 'package:safetysystem/features/contacts/presentation/contacts_controller.dart';

/// What SCR-17 hands back to SCR-16 after an invite: how it went, and the
/// name to show it with.
typedef InviteResult = ({InviteOutcome outcome, String name});

/// SCR-17 Add contact: the user searches their phone contacts, picks one and
/// taps Send SMS invite; a note explains when the contact becomes active
/// (FR-52, UC-13 steps 2–5, BR-17, BR-18).
class AddContactScreen extends ConsumerStatefulWidget {
  const AddContactScreen({super.key});

  @override
  ConsumerState<AddContactScreen> createState() => _AddContactScreenState();
}

class _AddContactScreenState extends ConsumerState<AddContactScreen> {
  final _search = TextEditingController();
  PhoneContact? _selected;
  ContactFailure? _failure;
  bool _sending = false;

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  void _select(PhoneContact contact) => setState(() {
    _selected = contact;
    _failure = null;
  });

  Future<void> _send() async {
    final picked = _selected;
    if (picked == null || _sending) {
      return;
    }
    setState(() {
      _sending = true;
      _failure = null;
    });
    try {
      final outcome = await ref.read(contactsProvider.notifier).add(picked);
      if (mounted) {
        context.pop<InviteResult>((
          outcome: outcome,
          name: phoneContactTitle(picked),
        ));
      }
    } on ContactFailure catch (failure) {
      if (mounted) {
        setState(() => _failure = failure);
      }
    } finally {
      if (mounted) {
        setState(() => _sending = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final failure = _failure;
    return Scaffold(
      appBar: AppHeader(title: l10n.addContact, onBack: () => context.pop()),
      body: ScreenBody(
        content: [
          AppTextField(
            label: l10n.addContactSearch,
            icon: TablerIcons.search,
            controller: _search,
            labelInside: true,
            textInputAction: TextInputAction.search,
            onChanged: (_) => setState(() {}),
          ),
          const SizedBox(height: AppSpacing.lg),
          ..._phoneContacts(ref.watch(phoneContactListProvider)),
          const SizedBox(height: AppSpacing.lg),
          NoteBanner(
            icon: TablerIcons.info_circle,
            message: l10n.addContactNote,
          ),
          if (failure != null) ...[
            const SizedBox(height: AppSpacing.stack),
            InlineError(message: contactFailureMessage(l10n, failure)),
          ],
        ],
        actions: [
          AppButton(
            label: l10n.addContactSend,
            icon: TablerIcons.send,
            onPressed: _selected == null || _sending ? null : _send,
          ),
        ],
      ),
    );
  }

  List<Widget> _phoneContacts(AsyncValue<List<PhoneContact>> phoneContacts) {
    final l10n = context.l10n;
    if (phoneContacts.hasError) {
      return [InlineError(message: l10n.errorPhoneContactsUnreadable)];
    }
    final all = phoneContacts.value;
    if (all == null) {
      return const [Center(child: CircularProgressIndicator())];
    }
    if (all.isEmpty) {
      return [Text(l10n.addContactNoneOnPhone, style: AppTextStyles.note)];
    }
    final shown = [
      for (final contact in all)
        if (matchesSearch(contact, _search.text)) contact,
    ];
    if (shown.isEmpty) {
      return [Text(l10n.addContactNoMatch, style: AppTextStyles.note)];
    }
    return [
      AppListCard(
        rows: [
          for (final contact in shown)
            AppListRow(
              leading: InitialsAvatar(name: contact.name),
              title: phoneContactTitle(contact),
              subtitle: contact.phoneNumber,
              trailing: AppRadio(selected: contact == _selected),
              onTap: () => _select(contact),
            ),
        ],
      ),
    ];
  }
}
