import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_tabler_icons/flutter_tabler_icons.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:safetysystem/core/l10n/l10n.dart';
import 'package:safetysystem/core/routing/app_route.dart';
import 'package:safetysystem/core/theme/app_dimensions.dart';
import 'package:safetysystem/core/theme/app_text_styles.dart';
import 'package:safetysystem/core/widgets/app_button.dart';
import 'package:safetysystem/core/widgets/app_header.dart';
import 'package:safetysystem/core/widgets/app_text_field.dart';
import 'package:safetysystem/core/widgets/prompt_link.dart';
import 'package:safetysystem/core/widgets/screen_body.dart';
import 'package:safetysystem/core/widgets/screen_heading.dart';
import 'package:safetysystem/features/account/domain/account_fields.dart';
import 'package:safetysystem/features/account/presentation/account_messages.dart';
import 'package:safetysystem/features/account/presentation/account_request.dart';

/// SCR-04 Sign in (FR-53, UC-01). A failed sign-in never says whether the
/// email or the password was wrong (E1).
class SignInScreen extends ConsumerStatefulWidget {
  const SignInScreen({super.key});

  @override
  ConsumerState<SignInScreen> createState() => _SignInScreenState();
}

class _SignInScreenState extends ConsumerState<SignInScreen>
    with AccountRequest {
  final _email = TextEditingController();
  final _password = TextEditingController();
  FieldProblem? _emailProblem;
  FieldProblem? _passwordProblem;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _signIn() async {
    setState(() {
      _emailProblem = checkEmail(_email.text);
      _passwordProblem = checkPassword(_password.text);
    });
    if (_emailProblem != null || _passwordProblem != null) {
      clearFailure();
      return;
    }
    await send(
      (account) =>
          account.signIn(email: _email.text.trim(), password: _password.text),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Scaffold(
      appBar: AppHeader(title: l10n.signIn),
      body: AutofillGroup(
        child: ScreenBody(
          actionsBottomPadding: AppSpacing.xxs,
          content: [
            ScreenHeading(l10n.signInHeading),
            const SizedBox(height: AppSpacing.stack),
            Text(l10n.signInIntro, style: AppTextStyles.intro),
            const SizedBox(height: AppSpacing.stack),
            AppTextField(
              label: l10n.emailLabel,
              icon: TablerIcons.mail,
              controller: _email,
              keyboardType: TextInputType.emailAddress,
              textInputAction: TextInputAction.next,
              autofillHints: const [AutofillHints.email],
              errorText: fieldMessage(l10n, AccountField.email, _emailProblem),
              onChanged: (_) => setState(() => _emailProblem = null),
            ),
            const SizedBox(height: AppSpacing.stack),
            AppTextField(
              label: l10n.passwordLabel,
              icon: TablerIcons.lock,
              controller: _password,
              isPassword: true,
              textInputAction: TextInputAction.done,
              autofillHints: const [AutofillHints.password],
              errorText: fieldMessage(
                l10n,
                AccountField.password,
                _passwordProblem,
              ),
              onChanged: (_) => setState(() => _passwordProblem = null),
              onSubmitted: (_) => _signIn(),
            ),
            Align(
              alignment: AlignmentDirectional.centerEnd,
              child: TextButton(
                style: TextButton.styleFrom(padding: EdgeInsets.zero),
                onPressed: () => context.push(AppRoute.resetPassword.path),
                child: Text(l10n.forgotPassword),
              ),
            ),
            ...failureMessage(),
          ],
          actions: [
            AppButton(label: l10n.signIn, onPressed: sending ? null : _signIn),
            PromptLink(
              prompt: l10n.newHerePrompt,
              link: l10n.createAccount,
              onPressed: () => context.push(AppRoute.signUp.path),
            ),
          ],
        ),
      ),
    );
  }
}
