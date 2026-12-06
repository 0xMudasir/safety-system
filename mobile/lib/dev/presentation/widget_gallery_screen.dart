import 'dart:async';

import 'package:flutter_tabler_icons/flutter_tabler_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:safetysystem/core/theme/app_colors.dart';
import 'package:safetysystem/core/theme/app_dimensions.dart';
import 'package:safetysystem/core/theme/app_text_styles.dart';
import 'package:safetysystem/core/widgets/app_button.dart';
import 'package:safetysystem/core/widgets/app_card.dart';
import 'package:safetysystem/core/widgets/app_dialog.dart';
import 'package:safetysystem/core/widgets/app_header.dart';
import 'package:safetysystem/core/widgets/app_navigation_bar.dart';
import 'package:safetysystem/core/widgets/app_radio.dart';
import 'package:safetysystem/core/widgets/app_switch.dart';
import 'package:safetysystem/core/widgets/app_text_field.dart';
import 'package:safetysystem/core/widgets/banners.dart';
import 'package:safetysystem/core/widgets/emphasis_text.dart';
import 'package:safetysystem/core/widgets/icon_tile.dart';
import 'package:safetysystem/core/widgets/initials_avatar.dart';
import 'package:safetysystem/core/widgets/inline_error.dart';
import 'package:safetysystem/core/widgets/prompt_link.dart';
import 'package:safetysystem/core/widgets/screen_heading.dart';
import 'package:safetysystem/core/widgets/status_chip.dart';
import 'package:safetysystem/core/widgets/status_mark.dart';
import 'package:safetysystem/dev/gallery_samples.dart';

/// Every design token and shared widget on one screen, to compare with the
/// team's Figma file (F2, DECISIONS D-027). Debug builds only:
/// `flutter run --dart-define-from-file=env/dev.json --route /dev/widgets`.
class WidgetGalleryScreen extends StatefulWidget {
  const WidgetGalleryScreen({super.key});

  @override
  State<WidgetGalleryScreen> createState() => _WidgetGalleryScreenState();
}

class _WidgetGalleryScreenState extends State<WidgetGalleryScreen> {
  AppTab _tab = AppTab.home;
  bool _powerButtonSos = true;
  int _language = 0;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: const AppHeader(title: GallerySamples.title),
    bottomNavigationBar: AppNavigationBar(
      selected: _tab,
      onSelected: (tab) => setState(() => _tab = tab),
    ),
    body: SingleChildScrollView(
      padding: const EdgeInsets.all(AppSpacing.screen),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const _Section(label: GallerySamples.colours, child: _Colours()),
          const _Section(
            label: GallerySamples.textStyles,
            child: _TextStyles(),
          ),
          _Section(
            label: GallerySamples.buttons,
            child: _Buttons(onShowDialog: _showDialog),
          ),
          const _Section(
            label: GallerySamples.textFields,
            child: _TextFields(),
          ),
          const _Section(
            label: GallerySamples.statusChips,
            child: _StatusChips(),
          ),
          const _Section(
            label: GallerySamples.header,
            child: AppHeader(title: GallerySamples.headerTitle, onBack: _none),
          ),
          _Section(label: GallerySamples.lists, child: _lists()),
          const _Section(
            label: GallerySamples.avatarsAndTiles,
            child: _AvatarsAndTiles(),
          ),
          const _Section(label: GallerySamples.banners, child: _Banners()),
          const _Section(
            label: GallerySamples.accountParts,
            child: _AccountParts(),
          ),
          _Section(
            label: GallerySamples.dialog,
            child: AppButton(
              kind: AppButtonKind.outline,
              label: GallerySamples.showDialog,
              onPressed: _showDialog,
            ),
          ),
        ],
      ),
    ),
  );

  Widget _lists() => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      AppListCard(
        rows: [
          const AppListRow(
            leading: IconTile(icon: TablerIcons.shield),
            title: GallerySamples.safetySettings,
            subtitle: GallerySamples.safetySettingsDetail,
            trailing: RowChevron(),
            onTap: _none,
          ),
          const AppListRow(
            leading: IconTile(icon: TablerIcons.clock),
            title: GallerySamples.responseTime,
            subtitle: GallerySamples.responseTimeDetail,
            trailing: Text(
              GallerySamples.responseTimeValue,
              style: AppTextStyles.rowValue,
            ),
          ),
          const AppListRow(
            leading: InitialsAvatar(name: GallerySamples.contactName),
            title: GallerySamples.contactName,
            subtitle: GallerySamples.contactDetail,
            trailing: StatusChip(
              icon: TablerIcons.check,
              label: GallerySamples.active,
              tone: StatusTone.positive,
            ),
          ),
          AppListRow(
            leading: const IconTile(icon: TablerIcons.power),
            title: GallerySamples.powerButtonSos,
            subtitle: GallerySamples.powerButtonSosDetail,
            trailing: AppSwitch(
              value: _powerButtonSos,
              onChanged: _setPowerButtonSos,
            ),
            onTap: () => _setPowerButtonSos(!_powerButtonSos),
          ),
        ],
      ),
      const SizedBox(height: AppSpacing.md),
      AppListCard(
        rows: [
          for (final (index, language) in GallerySamples.languages.indexed)
            AppListRow(
              title: language.name,
              subtitle: language.detail,
              trailing: AppRadio(selected: index == _language),
              onTap: () => setState(() => _language = index),
            ),
        ],
      ),
    ],
  );

  void _setPowerButtonSos(bool on) => setState(() => _powerButtonSos = on);

  void _showDialog() => unawaited(
    showAppDialog<void>(
      context: context,
      builder: (context) => AppDialog(
        icon: TablerIcons.shield_check,
        iconColor: AppColors.safe,
        title: GallerySamples.dialogTitle,
        message: GallerySamples.dialogMessage,
        actions: [
          AppButton(
            kind: AppButtonKind.outline,
            label: GallerySamples.cancel,
            onPressed: () => Navigator.pop(context),
          ),
          AppButton(
            kind: AppButtonKind.safe,
            label: GallerySamples.yesImSafe,
            onPressed: () => Navigator.pop(context),
          ),
        ],
      ),
    ),
  );

  /// The gallery's buttons and rows do nothing when tapped.
  static void _none() {}
}

class _Section extends StatelessWidget {
  const _Section({required this.label, required this.child});

  final String label;
  final Widget child;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: AppSpacing.xxl),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(label, style: AppTextStyles.sectionLabel),
        const SizedBox(height: AppSpacing.sm),
        child,
      ],
    ),
  );
}

class _Colours extends StatelessWidget {
  const _Colours();

  @override
  Widget build(BuildContext context) => Wrap(
    spacing: AppSpacing.md,
    runSpacing: AppSpacing.md,
    children: [
      for (final swatch in GallerySamples.colourSwatches)
        SizedBox(
          width: AppSizes.dialogIconTile,
          child: Column(
            children: [
              Container(
                height: AppSizes.iconTile,
                decoration: BoxDecoration(
                  color: swatch.color,
                  border: Border.all(color: AppColors.border),
                  borderRadius: const BorderRadius.all(
                    Radius.circular(AppRadii.iconTile),
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.xxs),
              Text(
                swatch.name,
                style: AppTextStyles.rowSubtitle,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
    ],
  );
}

class _TextStyles extends StatelessWidget {
  const _TextStyles();

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      for (final sample in GallerySamples.textStyleSamples)
        ColoredBox(
          // Styles drawn in white are shown on black, as they are used.
          color: sample.style.color == AppColors.onInk
              ? AppColors.ink
              : AppColors.background,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: AppSpacing.xxs),
            child: Text(sample.name, style: sample.style),
          ),
        ),
    ],
  );
}

class _Buttons extends StatelessWidget {
  const _Buttons({required this.onShowDialog});

  final VoidCallback onShowDialog;

  static const _gap = SizedBox(height: AppSpacing.md);

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      const AppButton(
        label: GallerySamples.signIn,
        onPressed: _WidgetGalleryScreenState._none,
      ),
      _gap,
      const AppButton(
        kind: AppButtonKind.outline,
        label: GallerySamples.resendLink,
        onPressed: _WidgetGalleryScreenState._none,
      ),
      _gap,
      const AppButton(
        kind: AppButtonKind.emergency,
        icon: TablerIcons.microphone,
        label: GallerySamples.holdToTalk,
        onPressed: _WidgetGalleryScreenState._none,
      ),
      _gap,
      AppButton(
        kind: AppButtonKind.safe,
        icon: TablerIcons.circle_check,
        label: GallerySamples.imSafe,
        onPressed: onShowDialog,
      ),
      _gap,
      const AppButton(label: GallerySamples.continueLabel, onPressed: null),
      _gap,
      Row(
        children: [
          const Expanded(
            child: AppButton(
              kind: AppButtonKind.outline,
              icon: TablerIcons.pencil,
              label: GallerySamples.addDetails,
              onPressed: _WidgetGalleryScreenState._none,
            ),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: AppButton(
              kind: AppButtonKind.safe,
              icon: TablerIcons.circle_check,
              label: GallerySamples.imSafe,
              onPressed: onShowDialog,
            ),
          ),
        ],
      ),
      _gap,
      const Row(
        children: [
          AppButton(
            size: AppButtonSize.small,
            label: GallerySamples.turnOff,
            onPressed: _WidgetGalleryScreenState._none,
          ),
          SizedBox(width: AppSpacing.md),
          AppButton(
            size: AppButtonSize.small,
            kind: AppButtonKind.outline,
            label: GallerySamples.stopSharing,
            onPressed: _WidgetGalleryScreenState._none,
          ),
        ],
      ),
      _gap,
      const Align(
        alignment: AlignmentDirectional.centerEnd,
        child: TextButton(
          onPressed: _WidgetGalleryScreenState._none,
          child: Text(GallerySamples.forgotPassword),
        ),
      ),
    ],
  );
}

class _TextFields extends StatefulWidget {
  const _TextFields();

  @override
  State<_TextFields> createState() => _TextFieldsState();
}

class _TextFieldsState extends State<_TextFields> {
  final _email = TextEditingController(text: GallerySamples.emailValue);
  final _password = TextEditingController(text: GallerySamples.passwordValue);
  final _phone = TextEditingController(text: GallerySamples.phoneValue);
  final _badEmail = TextEditingController(text: GallerySamples.badEmailValue);

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    _phone.dispose();
    _badEmail.dispose();
    super.dispose();
  }

  static const _gap = SizedBox(height: AppSpacing.md);

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      AppTextField(
        controller: _email,
        label: GallerySamples.email,
        icon: TablerIcons.mail,
        keyboardType: TextInputType.emailAddress,
      ),
      _gap,
      AppTextField(
        controller: _password,
        label: GallerySamples.password,
        icon: TablerIcons.lock,
        isPassword: true,
      ),
      _gap,
      AppTextField(
        controller: _phone,
        label: GallerySamples.phoneNumber,
        icon: TablerIcons.phone,
        keyboardType: TextInputType.phone,
        helperText: GallerySamples.phoneHelp,
      ),
      _gap,
      AppTextField(
        controller: _badEmail,
        label: GallerySamples.email,
        icon: TablerIcons.mail,
        keyboardType: TextInputType.emailAddress,
        errorText: GallerySamples.emailError,
      ),
    ],
  );
}

class _StatusChips extends StatelessWidget {
  const _StatusChips();

  @override
  Widget build(BuildContext context) => const Wrap(
    spacing: AppSpacing.sm,
    runSpacing: AppSpacing.sm,
    children: [
      StatusChip(
        icon: TablerIcons.check,
        label: GallerySamples.active,
        tone: StatusTone.positive,
      ),
      StatusChip(
        icon: TablerIcons.wifi,
        label: GallerySamples.online,
        tone: StatusTone.positive,
      ),
      StatusChip(
        icon: TablerIcons.check,
        label: GallerySamples.delivered,
        tone: StatusTone.positive,
      ),
      StatusChip(
        icon: TablerIcons.circle_check,
        label: GallerySamples.connected,
        tone: StatusTone.positive,
      ),
      StatusChip(icon: TablerIcons.clock, label: GallerySamples.pending),
      StatusChip(icon: TablerIcons.check, label: GallerySamples.sent),
      StatusChip(
        icon: TablerIcons.cloud_upload,
        label: GallerySamples.notSynced,
      ),
    ],
  );
}

class _AvatarsAndTiles extends StatelessWidget {
  const _AvatarsAndTiles();

  @override
  Widget build(BuildContext context) => const Wrap(
    spacing: AppSpacing.md,
    runSpacing: AppSpacing.md,
    crossAxisAlignment: WrapCrossAlignment.center,
    children: [
      InitialsAvatar(name: GallerySamples.contactName, size: AvatarSize.small),
      InitialsAvatar(name: GallerySamples.otherContactName),
      InitialsAvatar(name: GallerySamples.userName, size: AvatarSize.large),
      InitialsAvatar(name: GallerySamples.userName, size: AvatarSize.profile),
      InitialsAvatar(name: GallerySamples.noName, size: AvatarSize.profile),
      IconTile(icon: TablerIcons.map_pin, size: IconTileSize.compact),
      IconTile(icon: TablerIcons.shield),
      IconTile(
        icon: TablerIcons.shield_check,
        size: IconTileSize.large,
        color: AppColors.safe,
      ),
      IconTile(icon: TablerIcons.mail_check, size: IconTileSize.hero),
      StatusMark(done: true, label: GallerySamples.done),
      StatusMark(done: false, label: GallerySamples.off),
    ],
  );
}

class _Banners extends StatelessWidget {
  const _Banners();

  @override
  Widget build(BuildContext context) => const Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      NoteBanner(icon: TablerIcons.alert_circle, message: GallerySamples.note),
      SizedBox(height: AppSpacing.md),
      OfflineBanner(message: GallerySamples.offline),
    ],
  );
}

class _AccountParts extends StatelessWidget {
  const _AccountParts();

  @override
  Widget build(BuildContext context) => const Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      ScreenHeading(GallerySamples.heading),
      SizedBox(height: AppSpacing.stack),
      EmphasisText(
        text: GallerySamples.verificationSent,
        emphasis: GallerySamples.emailValue,
        style: AppTextStyles.intro,
        emphasisStyle: AppTextStyles.introEmphasis,
      ),
      SizedBox(height: AppSpacing.stack),
      InlineError(message: GallerySamples.signInFailed),
      SizedBox(height: AppSpacing.stack),
      PromptLink(
        prompt: GallerySamples.newHere,
        link: GallerySamples.createAccount,
        onPressed: _WidgetGalleryScreenState._none,
      ),
    ],
  );
}
