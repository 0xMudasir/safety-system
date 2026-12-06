import 'package:flutter/widgets.dart';
import 'package:safetysystem/core/theme/app_colors.dart';
import 'package:safetysystem/core/theme/app_text_styles.dart';

/// Sample content for the widget gallery, taken from the team's Figma file.
/// The gallery is a developer tool in debug builds only, so these are not app
/// texts and are not translated; each screen adds its own texts to the ARB
/// files (UI-6).
abstract final class GallerySamples {
  static const title = 'Widget gallery';

  static const colours = 'Colours';
  static const textStyles = 'Text styles';
  static const buttons = 'Buttons';
  static const textFields = 'Text fields';
  static const statusChips = 'Status chips';
  static const header = 'Header';
  static const lists = 'Cards, rows, switch and radio buttons';
  static const avatarsAndTiles = 'Avatars and icon tiles';
  static const banners = 'Banners';
  static const accountParts = 'Account screen parts';
  static const dialog = 'Dialog';

  static const signIn = 'Sign in';
  static const resendLink = 'Resend link';
  static const holdToTalk = 'Hold to talk';
  static const imSafe = "I'm safe";
  static const continueLabel = 'Continue';
  static const addDetails = 'Add details';
  static const turnOff = 'Turn off';
  static const stopSharing = 'Stop sharing';
  static const forgotPassword = 'Forgot password?';
  static const showDialog = 'Show the dialog';

  static const email = 'Email';
  static const emailValue = 'ayesha.khan@example.com';
  static const password = 'Password';
  static const passwordValue = 'safe-journey-26';
  static const phoneNumber = 'Phone number';
  static const phoneValue = '+92 300 1234567';
  static const phoneHelp =
      'Your phone number is used for SMS alerts and invites.';
  static const badEmailValue = 'ayesha.khan@';
  static const emailError = 'Enter an email address, such as name@example.com.';

  static const active = 'Active';
  static const online = 'Online';
  static const delivered = 'Delivered';
  static const connected = 'Connected';
  static const pending = 'Pending';
  static const sent = 'Sent';
  static const notSynced = 'Not synced';

  static const headerTitle = 'Safety settings';

  static const safetySettings = 'Safety settings';
  static const safetySettingsDetail = 'Safety check, journey, battery';
  static const responseTime = 'Response time';
  static const responseTimeDetail = 'Time to answer "Are you safe?"';
  static const responseTimeValue = '30 sec';
  static const contactName = 'Ali';
  static const contactDetail = 'Alerts on · Voice on';
  static const powerButtonSos = 'Power-button SOS';
  static const powerButtonSosDetail = 'Start SOS with the power button';
  static const languages = [
    (name: 'English', detail: null),
    (name: 'اردو', detail: 'Urdu'),
  ];

  static const userName = 'Ayesha Khan';
  static const otherContactName = 'Hina';

  /// A profile before the user has typed a name.
  static const noName = '';
  static const done = 'Done';
  static const off = 'Off';

  static const note =
      "If you forget the passphrase, the backup can't be restored. "
      'The app will learn your patterns again.';
  static const offline = "You're offline. Monitoring continues on your phone.";

  static const heading = 'Welcome back';
  static const verificationSent =
      'We sent a verification link to ayesha.khan@example.com. '
      'Open it to continue.';
  static const signInFailed =
      "We couldn't sign you in. Check your email and password.";
  static const newHere = 'New here?';
  static const createAccount = 'Create account';

  static const dialogTitle = 'End the emergency?';
  static const dialogMessage = "Your contacts will be told you're safe.";
  static const cancel = 'Cancel';
  static const yesImSafe = "Yes, I'm safe";

  static const colourSwatches = <({String name, Color color})>[
    (name: 'background', color: AppColors.background),
    (name: 'ink', color: AppColors.ink),
    (name: 'textSecondary', color: AppColors.textSecondary),
    (name: 'border', color: AppColors.border),
    (name: 'fieldBorder', color: AppColors.fieldBorder),
    (name: 'subtle', color: AppColors.subtle),
    (name: 'inactive', color: AppColors.inactive),
    (name: 'navigationIndicator', color: AppColors.navigationIndicator),
    (name: 'offlineStrip', color: AppColors.offlineStrip),
    (name: 'safe', color: AppColors.safe),
    (name: 'safeText', color: AppColors.safeText),
    (name: 'safeTint', color: AppColors.safeTint),
    (name: 'emergency', color: AppColors.emergency),
    (name: 'disabled', color: AppColors.disabled),
    (name: 'onDisabled', color: AppColors.onDisabled),
    (name: 'scrim', color: AppColors.scrim),
  ];

  static const textStyleSamples = <({String name, TextStyle style})>[
    (name: 'headerTitle', style: AppTextStyles.headerTitle),
    (name: 'heading', style: AppTextStyles.heading),
    (name: 'intro', style: AppTextStyles.intro),
    (name: 'rowTitle', style: AppTextStyles.rowTitle),
    (name: 'rowSubtitle', style: AppTextStyles.rowSubtitle),
    (name: 'rowValue', style: AppTextStyles.rowValue),
    (name: 'sectionLabel', style: AppTextStyles.sectionLabel),
    (name: 'fieldLabel', style: AppTextStyles.fieldLabel),
    (name: 'fieldText', style: AppTextStyles.fieldText),
    (name: 'fieldMessage', style: AppTextStyles.fieldMessage),
    (name: 'fieldError', style: AppTextStyles.fieldError),
    (name: 'button', style: AppTextStyles.button),
    (name: 'smallButton', style: AppTextStyles.smallButton),
    (name: 'link', style: AppTextStyles.link),
    (name: 'chip', style: AppTextStyles.chip),
    (name: 'note', style: AppTextStyles.note),
    (name: 'offlineStrip', style: AppTextStyles.offlineStrip),
    (name: 'navigationLabel', style: AppTextStyles.navigationLabel),
    (name: 'smallAvatar', style: AppTextStyles.smallAvatar),
    (name: 'mediumAvatar', style: AppTextStyles.mediumAvatar),
    (name: 'largeAvatar', style: AppTextStyles.largeAvatar),
  ];
}
