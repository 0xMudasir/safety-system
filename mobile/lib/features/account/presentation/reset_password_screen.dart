import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_tabler_icons/flutter_tabler_icons.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:safetysystem/core/l10n/l10n.dart';
import 'package:safetysystem/core/theme/app_dimensions.dart';
import 'package:safetysystem/core/theme/app_text_styles.dart';
import 'package:safetysystem/core/widgets/app_button.dart';
import 'package:safetysystem/core/widgets/app_header.dart';
import 'package:safetysystem/core/widgets/app_text_field.dart';
import 'package:safetysystem/core/widgets/banners.dart';
import 'package:safetysystem/core/widgets/screen_body.dart';
import 'package:safetysystem/core/widgets/screen_heading.dart';
import 'package:safetysystem/features/account/domain/account_fields.dart';
import 'package:safetysystem/features/account/presentation/account_messages.dart';
import 'package:safetysystem/features/account/presentation/account_request.dart';

/// SCR-05 Reset password: Firebase Authentication emails a link for setting a
/// new password (FR-53, UC-01 2a). The screen never says whether an account
/// uses the address.
class ResetPasswordScreen extends ConsumerStatefulWidget {
  const ResetPasswordScreen({super.key});

  @override
  ConsumerState<ResetPasswordScreen> createState() =>
      _ResetPasswordScreenState();
}

class _ResetPasswordScreenState extends ConsumerState<ResetPasswordScreen>
    with AccountRequest {
  final _email = TextEditingController();
  FieldProblem? _emailProblem;
  bool _linkSent = false;

  @override
  void dispose() {
    _email.dispose();
    super.dispose();
  }

  Future<void> _sendResetLink() async {
    setState(() {
      _emailProblem = checkEmail(_email.text);
      _linkSent = false;
    });
    if (_emailProblem != null) {
      clearFailure();
      return;
    }
    final sent = await send(
      (account) => account.sendPasswordReset(_email.text.trim()),
    );
    if (sent && mounted) {
      setState(() => _linkSent = true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Scaffold(
      appBar: AppHeader(
        title: l10n.resetPasswordTitle,
        onBack: context.canPop() ? context.pop : null,
      ),
      body: AutofillGroup(
        child: ScreenBody(
          content: [
            ScreenHeading(l10n.resetPasswordHeading),
            const SizedBox(height: AppSpacing.stack),
            Text(l10n.resetPasswordIntro, style: AppTextStyles.intro),
            const SizedBox(height: AppSpacing.stack),
            AppTextField(
              label: l10n.emailLabel,
              icon: TablerIcons.mail,
              controller: _email,
              keyboardType: TextInputType.emailAddress,
              textInputAction: TextInputAction.done,
              autofillHints: const [AutofillHints.email],
              errorText: fieldMessage(l10n, AccountField.email, _emailProblem),
              onChanged: (_) => setState(() => _emailProblem = null),
              onSubmitted: (_) => _sendResetLink(),
            ),
            if (_linkSent) ...[
              const SizedBox(height: AppSpacing.stack),
              NoteBanner(
                icon: TablerIcons.mail_check,
                message: l10n.resetLinkSent,
                announce: true,
              ),
            ],
            ...failureMessage(),
          ],
          actions: [
            AppButton(
              label: l10n.sendResetLink,
              onPressed: sending ? null : _sendResetLink,
            ),
          ],
        ),
      ),
    );
  }
}
