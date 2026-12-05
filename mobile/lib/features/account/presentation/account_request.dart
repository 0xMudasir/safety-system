import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:safetysystem/core/l10n/l10n.dart';
import 'package:safetysystem/core/theme/app_dimensions.dart';
import 'package:safetysystem/core/widgets/inline_error.dart';
import 'package:safetysystem/features/account/domain/account_failure.dart';
import 'package:safetysystem/features/account/presentation/account_controller.dart';
import 'package:safetysystem/features/account/presentation/account_messages.dart';

/// An account screen's request to Firebase or the backend: one at a time, its
/// button greyed out while it runs, and the failure shown under the form.
mixin AccountRequest<T extends ConsumerStatefulWidget> on ConsumerState<T> {
  bool _sending = false;
  AccountFailure? _failure;

  /// Whether a request is running; the screen's buttons do nothing meanwhile.
  bool get sending => _sending;

  /// Runs [request]; returns whether it succeeded. A request that succeeds
  /// often moves the user to another screen.
  Future<bool> send(
    Future<void> Function(AccountController account) request,
  ) async {
    if (_sending) {
      return false;
    }
    setState(() {
      _sending = true;
      _failure = null;
    });
    try {
      await request(ref.read(accountProvider.notifier));
      return true;
    } on AccountFailure catch (failure) {
      if (mounted) {
        setState(() => _failure = failure);
      }
      return false;
    } finally {
      if (mounted) {
        setState(() => _sending = false);
      }
    }
  }

  /// Hides the last request's failure, for example when the form is sent
  /// again with a field to correct: the message no longer applies.
  void clearFailure() => setState(() => _failure = null);

  /// Why the last request failed, under the form; empty when it didn't.
  List<Widget> failureMessage() {
    final failure = _failure;
    if (failure == null) {
      return const [];
    }
    return [
      const SizedBox(height: AppSpacing.stack),
      InlineError(message: accountFailureMessage(context.l10n, failure)),
    ];
  }
}
