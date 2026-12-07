import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_tabler_icons/flutter_tabler_icons.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:safetysystem/core/l10n/l10n.dart';
import 'package:safetysystem/core/theme/app_colors.dart';
import 'package:safetysystem/core/theme/app_dimensions.dart';
import 'package:safetysystem/core/theme/app_text_styles.dart';
import 'package:safetysystem/core/widgets/app_button.dart';
import 'package:safetysystem/core/widgets/app_card.dart';
import 'package:safetysystem/core/widgets/app_header.dart';
import 'package:safetysystem/core/widgets/app_text_field.dart';
import 'package:safetysystem/core/widgets/banners.dart';
import 'package:safetysystem/core/widgets/initials_avatar.dart';
import 'package:safetysystem/core/widgets/inline_error.dart';
import 'package:safetysystem/core/widgets/screen_body.dart';
import 'package:safetysystem/features/contacts/contacts_providers.dart';
import 'package:safetysystem/features/contacts/domain/contact_failure.dart';
import 'package:safetysystem/features/contacts/domain/contacts_service.dart';
import 'package:safetysystem/features/contacts/presentation/contact_messages.dart';

/// SCR-19 Invitations, for the invited person: they type the code from the
/// SMS, see who invited them and what accepting allows, and tap Accept
/// (FR-52, UC-13 step 6, BR-18; the code is typed, D-031).
class InvitationsScreen extends ConsumerStatefulWidget {
  const InvitationsScreen({super.key});

  @override
  ConsumerState<InvitationsScreen> createState() => _InvitationsScreenState();
}

class _InvitationsScreenState extends ConsumerState<InvitationsScreen> {
  final _code = TextEditingController();

  /// The inviter of the typed code, once the user asked to see the invite.
  String? _inviterName;

  /// The inviter whose invite the user has just accepted.
  String? _acceptedName;
  ContactFailure? _failure;
  bool _sending = false;

  @override
  void dispose() {
    _code.dispose();
    super.dispose();
  }

  /// A new code needs its own look before it can be accepted.
  void _codeChanged(String _) {
    if (_inviterName != null || _acceptedName != null || _failure != null) {
      setState(() {
        _inviterName = null;
        _acceptedName = null;
        _failure = null;
      });
    }
  }

  Future<void> _showInvite() => _send((invitations) async {
    final name = await invitations.preview(_code.text);
    return () => _inviterName = name;
  });

  Future<void> _accept() => _send((invitations) async {
    final name = await invitations.accept(_code.text);
    return () {
      _inviterName = null;
      _acceptedName = name;
      _code.clear();
    };
  });

  /// Runs [request], one at a time, then applies the change it returns.
  Future<void> _send(
    Future<VoidCallback> Function(InvitationService invitations) request,
  ) async {
    if (_sending) {
      return;
    }
    setState(() {
      _sending = true;
      _failure = null;
    });
    try {
      final change = await request(ref.read(invitationServiceProvider));
      if (mounted) {
        setState(change);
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
    final inviterName = _inviterName;
    final acceptedName = _acceptedName;
    return Scaffold(
      appBar: AppHeader(
        title: l10n.invitationsTitle,
        onBack: () => context.pop(),
      ),
      body: ScreenBody(
        content: [
          Text(l10n.invitationsIntro, style: AppTextStyles.intro),
          const SizedBox(height: AppSpacing.lg),
          AppTextField(
            label: l10n.invitationCode,
            icon: TablerIcons.ticket,
            controller: _code,
            keyboardType: TextInputType.visiblePassword,
            textInputAction: TextInputAction.done,
            onChanged: _codeChanged,
            onSubmitted: (_) => inviterName == null ? _showInvite() : null,
            errorText: failure == ContactFailure.invalidCode
                ? contactFailureMessage(l10n, failure!)
                : null,
          ),
          if (failure != null && failure != ContactFailure.invalidCode) ...[
            const SizedBox(height: AppSpacing.stack),
            InlineError(message: contactFailureMessage(l10n, failure)),
          ],
          if (inviterName != null) ...[
            const SizedBox(height: AppSpacing.xl),
            _InvitationCard(inviterName: inviterName),
          ],
          if (acceptedName != null) ...[
            const SizedBox(height: AppSpacing.xl),
            NoteBanner(
              icon: TablerIcons.circle_check,
              message: l10n.invitationAccepted(acceptedName),
              announce: true,
            ),
          ],
        ],
        actions: [
          if (inviterName == null)
            AppButton(
              label: l10n.invitationShow,
              icon: TablerIcons.search,
              onPressed: _sending ? null : _showInvite,
            )
          else
            AppButton(
              label: l10n.invitationAccept,
              icon: TablerIcons.check,
              onPressed: _sending ? null : _accept,
            ),
        ],
      ),
    );
  }
}

/// Who invited the user, and what accepting allows (SRS 4.5, Fig. 5.19).
class _InvitationCard extends StatelessWidget {
  const _InvitationCard({required this.inviterName});

  final String inviterName;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          MergeSemantics(
            child: Row(
              children: [
                InitialsAvatar(name: inviterName),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(inviterName, style: AppTextStyles.rowTitle),
                      Text(
                        l10n.invitationWants,
                        style: AppTextStyles.rowSubtitle,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          _InvitationPoint(icon: TablerIcons.bell, text: l10n.invitationAlerts),
          const SizedBox(height: AppSpacing.md),
          _InvitationPoint(
            icon: TablerIcons.microphone,
            text: l10n.invitationVoice,
          ),
          const SizedBox(height: AppSpacing.md),
          _InvitationPoint(
            icon: TablerIcons.file_text,
            text: l10n.invitationIncidents,
          ),
        ],
      ),
    );
  }
}

class _InvitationPoint extends StatelessWidget {
  const _InvitationPoint({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) => Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Icon(icon, size: AppSizes.rowIcon, color: AppColors.ink),
      const SizedBox(width: AppSpacing.sm),
      Expanded(child: Text(text, style: AppTextStyles.note)),
    ],
  );
}
