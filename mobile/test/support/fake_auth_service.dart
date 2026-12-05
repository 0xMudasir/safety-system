import 'dart:async';

import 'package:safetysystem/features/account/domain/account_failure.dart';
import 'package:safetysystem/features/account/domain/auth_service.dart';

/// Stands in for Firebase Authentication: accounts by email, with the sign-in
/// kept in memory. Tests can verify an email as if the link was opened, and
/// make the next request fail.
final class FakeAuthService implements AuthService {
  final _accounts = <String, _Account>{};
  final _signedOut = StreamController<void>.broadcast();
  AuthUser? _user;

  /// How many verification links were sent.
  int verificationLinksSent = 0;

  /// The addresses a password reset was asked for.
  final passwordResets = <String>[];

  /// The next request throws this, then requests work again.
  AccountFailure? failNextRequest;

  /// Adds an account, as if it had signed up before.
  AuthUser addAccount({
    required String email,
    required String password,
    bool verified = true,
  }) {
    final account = _Account(
      id: 'uid-${_accounts.length + 1}',
      password: password,
      verified: verified,
    );
    _accounts[email] = account;
    return AuthUser(id: account.id, email: email, emailVerified: verified);
  }

  /// The user opens the verification link sent to [email].
  void openVerificationLink(String email) => _accounts[email]!.verified = true;

  /// Signs [email] in, as Firebase does with the sign-in it kept on the phone.
  void restoreSignIn(String email) => _user = _userOf(email);

  /// Firebase signs the user out by itself, for example after the account was
  /// deleted.
  void signOutRemotely() {
    _user = null;
    _signedOut.add(null);
  }

  @override
  AuthUser? get currentUser => _user;

  @override
  Stream<void> get signedOut => _signedOut.stream;

  @override
  Future<String?> idToken() async {
    final user = _user;
    return user == null ? null : 'token-of-${user.id}';
  }

  @override
  Future<AuthUser> createAccount({
    required String email,
    required String password,
  }) async {
    _failIfAsked();
    if (_accounts.containsKey(email)) {
      throw AccountFailure.emailInUse;
    }
    addAccount(email: email, password: password, verified: false);
    verificationLinksSent++;
    return _user = _userOf(email);
  }

  @override
  Future<AuthUser> signIn({
    required String email,
    required String password,
  }) async {
    _failIfAsked();
    if (_accounts[email]?.password != password) {
      throw AccountFailure.wrongCredentials;
    }
    return _user = _userOf(email);
  }

  @override
  Future<void> sendVerificationLink() async {
    _failIfAsked();
    verificationLinksSent++;
  }

  @override
  Future<AuthUser> reloadUser() async {
    _failIfAsked();
    return _user = _userOf(_user!.email);
  }

  @override
  Future<void> sendPasswordReset(String email) async {
    _failIfAsked();
    passwordResets.add(email);
  }

  @override
  Future<void> signOut() async {
    _failIfAsked();
    _user = null;
    _signedOut.add(null);
  }

  AuthUser _userOf(String email) {
    final account = _accounts[email]!;
    return AuthUser(
      id: account.id,
      email: email,
      emailVerified: account.verified,
    );
  }

  void _failIfAsked() {
    final failure = failNextRequest;
    if (failure != null) {
      failNextRequest = null;
      throw failure;
    }
  }
}

final class _Account {
  _Account({required this.id, required this.password, required this.verified});

  final String id;
  final String password;
  bool verified;
}
