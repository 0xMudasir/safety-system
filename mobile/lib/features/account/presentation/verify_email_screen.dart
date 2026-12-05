import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_tabler_icons/flutter_tabler_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:safetysystem/core/l10n/l10n.dart';
import 'package:safetysystem/core/theme/app_dimensions.dart';
import 'package:safetysystem/core/theme/app_text_styles.dart';
import 'package:safetysystem/core/widgets/app_button.dart';
import 'package:safetysystem/core/widgets/app_header.dart';
import 'package:safetysystem/core/widgets/banners.dart';
import 'package:safetysystem/core/widgets/emphasis_text.dart';
import 'package:safetysystem/core/widgets/icon_tile.dart';
import 'package:safetysystem/core/widgets/screen_body.dart';
import 'package:safetysystem/core/widgets/screen_heading.dart';
import 'package:safetysystem/features/account/presentation/account_controller.dart';
import 'package:safetysystem/features/account/presentation/account_request.dart';

/// SCR-03 Verify your email (FR-53, UC-01 E2). After opening the link, the
/// user taps "I've verified my email" to continue. The back arrow signs out,
/// back to SCR-01 Welcome, for example to use another email.
class VerifyEmailScreen extends ConsumerStatefulWidget {
  const VerifyEmailScreen({super.key});

  @override
  ConsumerState<VerifyEmailScreen> createState() => _VerifyEmailScreenState();
}

class _VerifyEmailScreenState extends ConsumerState<VerifyEmailScreen>
    with AccountRequest {
  bool _linkResent = false;

  Future<void> _resendLink() async {
    final resent = await send((account) => account.resendVerificationLink());
    if (resent && mounted) {
      setState(() => _linkResent = true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final email = ref.read(accountProvider.notifier).email;
    return Scaffold(
      appBar: AppHeader(
        title: l10n.verifyEmailTitle,
        onBack: () => send((account) => account.signOut()),
      ),
      body: ScreenBody(
        content: [
          const Align(
            alignment: AlignmentDirectional.centerStart,
            child: IconTile(
              icon: TablerIcons.mail_check,
              size: IconTileSize.hero,
            ),
          ),
          const SizedBox(height: AppSpacing.stack),
          ScreenHeading(l10n.verifyEmailHeading),
          const SizedBox(height: AppSpacing.stack),
          EmphasisText(
            text: l10n.verifyEmailSent(email),
            emphasis: email,
            style: AppTextStyles.intro,
            emphasisStyle: AppTextStyles.introEmphasis,
          ),
          const SizedBox(height: AppSpacing.md),
          NoteBanner(
            icon: TablerIcons.info_circle,
            message: _linkResent
                ? l10n.verifyEmailResent
                : l10n.verifyEmailNote,
            announce: _linkResent,
          ),
          ...failureMessage(),
        ],
        actions: [
          AppButton(
            label: l10n.emailVerified,
            onPressed: sending
                ? null
                : () => send((account) => account.confirmEmailVerified()),
          ),
          const SizedBox(height: AppSpacing.stack),
          AppButton(
            kind: AppButtonKind.outline,
            label: l10n.resendLink,
            onPressed: sending ? null : _resendLink,
          ),
        ],
      ),
    );
  }
}
