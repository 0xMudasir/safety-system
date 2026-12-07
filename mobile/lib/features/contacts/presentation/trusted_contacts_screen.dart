import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_tabler_icons/flutter_tabler_icons.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:safetysystem/core/l10n/l10n.dart';
import 'package:safetysystem/core/routing/app_route.dart';
import 'package:safetysystem/core/theme/app_colors.dart';
import 'package:safetysystem/core/theme/app_dimensions.dart';
import 'package:safetysystem/core/theme/app_text_styles.dart';
import 'package:safetysystem/core/widgets/app_button.dart';
import 'package:safetysystem/core/widgets/app_card.dart';
import 'package:safetysystem/core/widgets/app_header.dart';
import 'package:safetysystem/core/widgets/banners.dart';
import 'package:safetysystem/core/widgets/inline_error.dart';
import 'package:safetysystem/core/widgets/screen_body.dart';
import 'package:safetysystem/features/contacts/domain/contact_failure.dart';
import 'package:safetysystem/features/contacts/domain/trusted_contact.dart';
import 'package:safetysystem/features/contacts/presentation/add_contact_screen.dart';
import 'package:safetysystem/features/contacts/presentation/contact_messages.dart';
import 'package:safetysystem/features/contacts/presentation/contact_row.dart';
import 'package:safetysystem/features/contacts/presentation/contacts_controller.dart';

/// SCR-16 Trusted contacts: each contact with their status and what they
/// get, Resend for a pending invite, the link to the invitations the user got,
/// and Add contact (FR-26, FR-52, UC-13, BR-18). Opening it takes the
/// statuses from the backend.
class TrustedContactsScreen extends ConsumerStatefulWidget {
  const TrustedContactsScreen({super.key});

  @override
  ConsumerState<TrustedContactsScreen> createState() =>
      _TrustedContactsScreenState();
}

class _TrustedContactsScreenState extends ConsumerState<TrustedContactsScreen> {
  /// What the last invite came to, under the intro.
  Widget? _notice;
  bool _resending = false;

  @override
  void initState() {
    super.initState();
    unawaited(ref.read(contactsProvider.notifier).refresh());
  }

  Future<void> _add() async {
    final result = await context.push<InviteResult>(AppRoute.addContact.path);
    if (result != null && mounted) {
      _showOutcome(result.outcome, result.name);
    }
  }

  Future<void> _resend(TrustedContact contact) async {
    if (_resending) {
      return;
    }
    setState(() => _resending = true);
    try {
      final outcome = await ref
          .read(contactsProvider.notifier)
          .resend(contact.id);
      if (mounted) {
        _showOutcome(outcome, contact.name);
      }
    } on ContactFailure catch (failure) {
      if (mounted) {
        _show(
          InlineError(message: contactFailureMessage(context.l10n, failure)),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _resending = false);
      }
    }
  }

  void _showOutcome(InviteOutcome outcome, String name) {
    final message = inviteOutcomeMessage(context.l10n, outcome, name);
    _show(
      message == null
          ? null
          : NoteBanner(
              icon: outcome == InviteOutcome.sent
                  ? TablerIcons.circle_check
                  : TablerIcons.info_circle,
              message: message,
              announce: true,
            ),
    );
  }

  void _show(Widget? notice) => setState(() => _notice = notice);

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final notice = _notice;
    return Scaffold(
      appBar: AppHeader(title: l10n.contactsTitle),
      body: ScreenBody(
        content: [
          Text(l10n.contactsIntro, style: AppTextStyles.intro),
          const SizedBox(height: AppSpacing.lg),
          if (notice != null) ...[
            notice,
            const SizedBox(height: AppSpacing.lg),
          ],
          ..._contacts(ref.watch(contactsProvider)),
          const SizedBox(height: AppSpacing.sm),
          _InvitationsLink(
            onPressed: () => context.push(AppRoute.invitations.path),
          ),
        ],
        actions: [
          AppButton(
            label: l10n.addContact,
            icon: TablerIcons.user_plus,
            onPressed: _add,
          ),
        ],
      ),
    );
  }

  List<Widget> _contacts(AsyncValue<List<TrustedContact>> contacts) {
    final l10n = context.l10n;
    final list = contacts.value;
    if (list == null) {
      return contacts.hasError
          ? [InlineError(message: l10n.errorUnexpected)]
          : const [];
    }
    if (list.isEmpty) {
      return [Text(l10n.contactsEmpty, style: AppTextStyles.note)];
    }
    return [
      AppListCard(
        rows: [
          for (final contact in list)
            ContactRow(
              contact: contact,
              onOpen: () => context.push(AppRoute.contactDetailsOf(contact.id)),
              onResend: () => _resend(contact),
            ),
        ],
      ),
    ];
  }
}

/// "Invitations for you", which opens SCR-19.
class _InvitationsLink extends StatelessWidget {
  const _InvitationsLink({required this.onPressed});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    child: InkWell(
      onTap: onPressed,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: AppSizes.minTouchTarget),
        child: Row(
          children: [
            const Icon(
              TablerIcons.mail,
              size: AppSizes.rowIcon,
              color: AppColors.ink,
            ),
            const SizedBox(width: AppSpacing.sm),
            Flexible(
              child: Text(
                context.l10n.contactsInvitations,
                style: AppTextStyles.link,
              ),
            ),
          ],
        ),
      ),
    ),
  );
}
