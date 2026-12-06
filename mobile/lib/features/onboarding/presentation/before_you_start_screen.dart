import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:safetysystem/core/l10n/l10n.dart';
import 'package:safetysystem/core/platform/phone_access.dart';
import 'package:safetysystem/core/sync/queued_operation_store.dart';
import 'package:safetysystem/core/theme/app_dimensions.dart';
import 'package:safetysystem/core/theme/app_text_styles.dart';
import 'package:safetysystem/core/widgets/app_button.dart';
import 'package:safetysystem/core/widgets/app_header.dart';
import 'package:safetysystem/core/widgets/inline_error.dart';
import 'package:safetysystem/core/widgets/screen_body.dart';
import 'package:safetysystem/core/widgets/status_mark.dart';
import 'package:safetysystem/features/onboarding/domain/access_check.dart';
import 'package:safetysystem/features/onboarding/presentation/access_controller.dart';
import 'package:safetysystem/features/onboarding/presentation/access_row.dart';
import 'package:safetysystem/features/onboarding/presentation/access_texts.dart';

/// SCR-07 Before you start: the mandatory onboarding after the first sign-in
/// on a phone (FR-50, BR-16, UC-01 5a). Each item says why the app needs it;
/// Continue is enabled only when all are done. A refused item says what stops
/// working and how to go on (FR-55, USE-6).
class BeforeYouStartScreen extends ConsumerStatefulWidget {
  const BeforeYouStartScreen({super.key});

  @override
  ConsumerState<BeforeYouStartScreen> createState() =>
      _BeforeYouStartScreenState();
}

class _BeforeYouStartScreenState extends ConsumerState<BeforeYouStartScreen> {
  RequiredAccess? _refused;
  bool _storageFull = false;

  /// One request to the phone at a time.
  bool _asking = false;

  AccessController get _access => ref.read(accessProvider.notifier);

  Future<void> _allow(RequiredAccess access) => _ask(() async {
    final done = await _access.allow(access);
    if (mounted) {
      setState(() => _refused = done ? null : access);
    }
  });

  Future<void> _confirm() => _ask(() async {
    try {
      await _access.confirm();
    } on QueueSaveFailure {
      if (mounted) {
        setState(() => _storageFull = true);
      }
    }
  });

  Future<void> _ask(Future<void> Function() request) async {
    setState(() {
      _asking = true;
      _storageFull = false;
    });
    try {
      await request();
    } finally {
      if (mounted) {
        setState(() => _asking = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final check = ref.watch(accessProvider);
    if (check == null) {
      return const SizedBox.shrink();
    }
    final l10n = context.l10n;
    return Scaffold(
      appBar: AppHeader(title: l10n.beforeYouStartTitle),
      body: ScreenBody(
        contentTopPadding: AppSpacing.lg,
        content: [
          Text(l10n.beforeYouStartIntro, style: AppTextStyles.intro),
          const SizedBox(height: AppSpacing.md),
          for (final (index, access) in check.items.indexed) ...[
            if (index > 0) const SizedBox(height: AppSpacing.sm),
            _row(check, access),
            if (access == _refused && check.missing.contains(access)) ...[
              const SizedBox(height: AppSpacing.sm),
              InlineError(message: access.refusal(l10n)),
            ],
          ],
          if (_storageFull) ...[
            const SizedBox(height: AppSpacing.md),
            InlineError(message: l10n.errorStorageFull),
          ],
        ],
        actions: [
          Text(
            l10n.onboardingProgress(check.doneCount, check.items.length),
            style: AppTextStyles.progress,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: AppSpacing.md),
          AppButton(
            label: l10n.continueLabel,
            onPressed: check.allDone && !_asking ? _confirm : null,
          ),
        ],
      ),
    );
  }

  Widget _row(AccessCheck check, RequiredAccess access) {
    final l10n = context.l10n;
    return AccessRow(
      icon: access.icon,
      title: access.title(l10n),
      purpose: access.purpose(l10n),
      trailing: check.statuses[access] == AccessStatus.granted
          ? StatusMark(done: true, label: l10n.accessDone)
          : AppButton(
              size: AppButtonSize.small,
              label: access.actionLabel(l10n),
              onPressed: _asking ? null : () => _allow(access),
            ),
    );
  }
}
