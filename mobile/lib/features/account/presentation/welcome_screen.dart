import 'package:flutter/services.dart';
import 'package:flutter_tabler_icons/flutter_tabler_icons.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:safetysystem/core/l10n/l10n.dart';
import 'package:safetysystem/core/routing/app_route.dart';
import 'package:safetysystem/core/theme/app_colors.dart';
import 'package:safetysystem/core/theme/app_dimensions.dart';
import 'package:safetysystem/core/theme/app_text_styles.dart';
import 'package:safetysystem/core/widgets/app_button.dart';

/// SCR-01 Welcome: the first screen a signed-out user sees, with the system's
/// name, Create account and Sign in (FR-53, UC-01).
class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Scaffold(
      body: AnnotatedRegion<SystemUiOverlayStyle>(
        value: SystemUiOverlayStyle.light,
        child: CustomScrollView(
          slivers: [
            const SliverToBoxAdapter(child: _Brand()),
            SliverFillRemaining(
              hasScrollBody: false,
              child: SafeArea(
                top: false,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.xxl,
                    AppSpacing.section,
                    AppSpacing.xxl,
                    AppSpacing.section,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        l10n.welcomeIntro,
                        style: AppTextStyles.brandIntro,
                        textAlign: TextAlign.center,
                      ),
                      const Spacer(),
                      const SizedBox(height: AppSpacing.section),
                      AppButton(
                        label: l10n.createAccount,
                        onPressed: () => context.push(AppRoute.signUp.path),
                      ),
                      const SizedBox(height: AppSpacing.stack),
                      AppButton(
                        kind: AppButtonKind.outline,
                        label: l10n.signIn,
                        onPressed: () => context.go(AppRoute.signIn.path),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// The black top: the logo and the system's name.
class _Brand extends StatelessWidget {
  const _Brand();

  @override
  Widget build(BuildContext context) => ColoredBox(
    color: AppColors.ink,
    child: SafeArea(
      bottom: false,
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.xxl,
          vertical: AppSpacing.brand,
        ),
        child: Column(
          children: [
            const ExcludeSemantics(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: AppColors.background,
                  borderRadius: BorderRadius.all(
                    Radius.circular(AppRadii.brandLogo),
                  ),
                ),
                child: SizedBox.square(
                  dimension: AppSizes.brandLogo,
                  child: Icon(
                    TablerIcons.shield_check,
                    size: AppSizes.brandLogoIcon,
                    color: AppColors.ink,
                  ),
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.xl),
            Semantics(
              header: true,
              child: Text(
                context.l10n.systemName,
                style: AppTextStyles.brandTitle,
                textAlign: TextAlign.center,
              ),
            ),
          ],
        ),
      ),
    ),
  );
}
