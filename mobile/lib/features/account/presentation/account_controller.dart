import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:safetysystem/features/account/account_providers.dart';
import 'package:safetysystem/features/account/domain/account.dart';
import 'package:safetysystem/features/account/domain/account_service.dart';
import 'package:safetysystem/features/account/domain/account_stage.dart';

/// The user's [AccountStage]. The router shows only that stage's screens, so
/// every step that changes the stage moves the user on. A step that does not
/// succeed throws an `AccountFailure` for its screen to show.
class AccountController extends Notifier<AccountStage> {
  StreamSubscription<void>? _signedOut;

  @override
  AccountStage build() {
    ref.onDispose(() => _signedOut?.cancel());
    return AccountStage.signedOut;
  }

  AccountService get _service => ref.read(accountServiceProvider);

  /// The signed-in account's email.
  String get email => _service.email;

  /// At start-up: the stage from the sign-in kept on the phone, without the
  /// network (FR-53). From then on, Firebase signing the user out, for example
  /// after the account was deleted, returns them to the start.
  Future<void> restore() async {
    _signedOut ??= _service.signedOut.listen(
      (_) => state = AccountStage.signedOut,
    );
    state = await _service.currentStage();
  }

  Future<void> createAccount({
    required String email,
    required String password,
  }) async =>
      state = await _service.createAccount(email: email, password: password);

  Future<void> signIn({
    required String email,
    required String password,
  }) async => state = await _service.signIn(email: email, password: password);

  Future<void> confirmEmailVerified() async =>
      state = await _service.confirmEmailVerified();

  Future<void> resendVerificationLink() => _service.resendVerificationLink();

  Future<void> sendPasswordReset(String email) =>
      _service.sendPasswordReset(email);

  Future<void> saveProfile(ProfileDetails details) async =>
      state = await _service.saveProfile(details);

  Future<void> signOut() async => state = await _service.signOut();
}

final accountProvider = NotifierProvider<AccountController, AccountStage>(
  AccountController.new,
);
