import 'package:flutter_riverpod/misc.dart';
import 'package:safetysystem/features/account/domain/account_stage.dart';
import 'package:safetysystem/features/account/presentation/account_controller.dart';

/// Starts the app with the user at [stage], as if they had got there.
Override accountAt(AccountStage stage) =>
    accountProvider.overrideWith(() => _AccountAt(stage));

final class _AccountAt extends AccountController {
  _AccountAt(this._stage);

  final AccountStage _stage;

  @override
  AccountStage build() => _stage;
}
