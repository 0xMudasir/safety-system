import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_tabler_icons/flutter_tabler_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:safetysystem/core/l10n/app_language.dart';
import 'package:safetysystem/core/l10n/l10n.dart';
import 'package:safetysystem/core/theme/app_dimensions.dart';
import 'package:safetysystem/core/theme/app_text_styles.dart';
import 'package:safetysystem/core/widgets/app_button.dart';
import 'package:safetysystem/core/widgets/app_header.dart';
import 'package:safetysystem/core/widgets/app_text_field.dart';
import 'package:safetysystem/core/widgets/initials_avatar.dart';
import 'package:safetysystem/core/widgets/screen_body.dart';
import 'package:safetysystem/features/account/domain/account.dart';
import 'package:safetysystem/features/account/domain/account_fields.dart';
import 'package:safetysystem/features/account/presentation/account_controller.dart';
import 'package:safetysystem/features/account/presentation/account_messages.dart';
import 'package:safetysystem/features/account/presentation/account_request.dart';

/// SCR-06 Profile after the first sign-in: the full name and the phone number
/// in international format; the email comes from the account (FR-53, UC-01
/// 1a). "Save and continue" sends them with this phone's details (API-03).
/// The back arrow signs out, back to SCR-01 Welcome.
class ProfileScreen extends ConsumerStatefulWidget {
  const ProfileScreen({super.key});

  @override
  ConsumerState<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends ConsumerState<ProfileScreen>
    with AccountRequest {
  final _name = TextEditingController();
  final _phoneNumber = TextEditingController();
  late final _email = TextEditingController(
    text: ref.read(accountProvider.notifier).email,
  );
  FieldProblem? _nameProblem;
  FieldProblem? _phoneNumberProblem;

  @override
  void dispose() {
    _name.dispose();
    _phoneNumber.dispose();
    _email.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    setState(() {
      _nameProblem = checkName(_name.text);
      _phoneNumberProblem = checkPhoneNumber(_phoneNumber.text);
    });
    final phoneNumber = e164PhoneNumberOf(_phoneNumber.text);
    if (_nameProblem != null || phoneNumber == null) {
      clearFailure();
      return;
    }
    final details = ProfileDetails(
      name: _name.text.trim(),
      phoneNumber: phoneNumber,
      language: AppLanguage.of(Localizations.localeOf(context)),
    );
    await send((account) => account.saveProfile(details));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Scaffold(
      appBar: AppHeader(
        title: l10n.profileTitle,
        onBack: () => send((account) => account.signOut()),
      ),
      body: AutofillGroup(
        child: ScreenBody(
          content: [
            Center(
              child: ListenableBuilder(
                listenable: _name,
                builder: (context, _) =>
                    InitialsAvatar(name: _name.text, size: AvatarSize.profile),
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            AppTextField(
              label: l10n.fullNameLabel,
              icon: TablerIcons.user,
              controller: _name,
              textInputAction: TextInputAction.next,
              autofillHints: const [AutofillHints.name],
              errorText: fieldMessage(l10n, AccountField.name, _nameProblem),
              onChanged: (_) => setState(() => _nameProblem = null),
            ),
            const SizedBox(height: AppSpacing.stack),
            AppTextField(
              label: l10n.emailLabel,
              icon: TablerIcons.mail,
              controller: _email,
              readOnly: true,
            ),
            const SizedBox(height: AppSpacing.stack),
            AppTextField(
              label: l10n.phoneNumberLabel,
              icon: TablerIcons.phone,
              controller: _phoneNumber,
              keyboardType: TextInputType.phone,
              textInputAction: TextInputAction.done,
              autofillHints: const [AutofillHints.telephoneNumber],
              errorText: fieldMessage(
                l10n,
                AccountField.phoneNumber,
                _phoneNumberProblem,
              ),
              onChanged: (_) => setState(() => _phoneNumberProblem = null),
              onSubmitted: (_) => _save(),
            ),
            const SizedBox(height: AppSpacing.md),
            Text(l10n.phoneNumberHelp, style: AppTextStyles.note),
            ...failureMessage(),
          ],
          actions: [
            AppButton(
              label: l10n.saveAndContinue,
              onPressed: sending ? null : _save,
            ),
          ],
        ),
      ),
    );
  }
}
