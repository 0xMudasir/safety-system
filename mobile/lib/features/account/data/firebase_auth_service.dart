import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/services.dart';
import 'package:safetysystem/core/logging/app_logger.dart';
import 'package:safetysystem/features/account/domain/account_failure.dart';
import 'package:safetysystem/features/account/domain/auth_service.dart';

/// [AuthService] over Firebase Authentication (DEP-1, SRS 5.2).
final class FirebaseAuthService implements AuthService {
  /// Uses [auth], or the app's Firebase Authentication once it is first needed,
  /// so nothing touches Firebase before `bootstrap.dart` has started it.
  FirebaseAuthService({required this._logger, FirebaseAuth? auth})
    : _givenAuth = auth;

  final AppLogger _logger;
  final FirebaseAuth? _givenAuth;

  FirebaseAuth get _auth => _givenAuth ?? FirebaseAuth.instance;

  @override
  AuthUser? get currentUser {
    final user = _auth.currentUser;
    return user == null ? null : _authUserOf(user);
  }

  @override
  Stream<void> get signedOut =>
      _auth.authStateChanges().where((user) => user == null);

  @override
  Future<String?> idToken() async => _auth.currentUser?.getIdToken();

  @override
  Future<AuthUser> createAccount({
    required String email,
    required String password,
  }) => _attempt(() async {
    final credential = await _auth.createUserWithEmailAndPassword(
      email: email,
      password: password,
    );
    final user = _signedInUserOf(credential);
    await user.sendEmailVerification();
    return _authUserOf(user);
  });

  @override
  Future<AuthUser> signIn({required String email, required String password}) =>
      _attempt(() async {
        final credential = await _auth.signInWithEmailAndPassword(
          email: email,
          password: password,
        );
        return _authUserOf(_signedInUserOf(credential));
      });

  @override
  Future<void> sendVerificationLink() =>
      _attempt(() => _requireUser().sendEmailVerification());

  @override
  Future<AuthUser> reloadUser() => _attempt(() async {
    await _requireUser().reload();
    final user = _requireUser();
    if (user.emailVerified) {
      // The old token still says "not verified", and the backend refuses it.
      await user.getIdToken(true);
    }
    return _authUserOf(user);
  });

  @override
  Future<void> sendPasswordReset(String email) => _attempt(() async {
    try {
      await _auth.sendPasswordResetEmail(email: email);
    } on FirebaseAuthException catch (exception) {
      // Never tell anyone whether an account uses this address.
      if (exception.code != _FirebaseCode.userNotFound) {
        rethrow;
      }
    }
  });

  @override
  Future<void> signOut() => _attempt(_auth.signOut);

  /// Runs [request], turning what Firebase throws into an [AccountFailure].
  Future<T> _attempt<T>(Future<T> Function() request) async {
    try {
      return await request();
    } on FirebaseAuthException catch (exception, stackTrace) {
      final failure = accountFailureOf(exception.code);
      if (failure == AccountFailure.unexpected) {
        _logger.error(
          'Firebase Authentication failed: ${exception.code}',
          exception,
          stackTrace,
        );
      }
      Error.throwWithStackTrace(failure, stackTrace);
    } on PlatformException catch (exception, stackTrace) {
      _logger.error(
        'Firebase Authentication failed: ${exception.code}',
        exception,
        stackTrace,
      );
      Error.throwWithStackTrace(AccountFailure.unexpected, stackTrace);
    }
  }

  User _requireUser() {
    final user = _auth.currentUser;
    if (user == null) {
      throw StateError('No one is signed in to Firebase Authentication.');
    }
    return user;
  }

  static User _signedInUserOf(UserCredential credential) {
    final user = credential.user;
    if (user == null) {
      throw StateError('Firebase Authentication returned no user.');
    }
    return user;
  }

  static AuthUser _authUserOf(User user) => AuthUser(
    id: user.uid,
    email: user.email ?? '',
    emailVerified: user.emailVerified,
  );
}

/// The [AccountFailure] for a Firebase Authentication error code. Every code
/// that means "this email and password don't match an account" gives the same
/// failure, so the message never reveals which one was wrong (FR-53, E1).
AccountFailure accountFailureOf(String firebaseCode) => switch (firebaseCode) {
  _FirebaseCode.invalidCredential ||
  _FirebaseCode.invalidLoginCredentials ||
  _FirebaseCode.wrongPassword ||
  _FirebaseCode.userNotFound => AccountFailure.wrongCredentials,
  _FirebaseCode.emailAlreadyInUse => AccountFailure.emailInUse,
  _FirebaseCode.invalidEmail => AccountFailure.invalidEmail,
  _FirebaseCode.weakPassword => AccountFailure.weakPassword,
  _FirebaseCode.networkRequestFailed => AccountFailure.noConnection,
  _FirebaseCode.tooManyRequests => AccountFailure.tooManyAttempts,
  _FirebaseCode.userDisabled => AccountFailure.accountSuspended,
  _ => AccountFailure.unexpected,
};

/// Firebase Authentication's error codes.
abstract final class _FirebaseCode {
  static const invalidCredential = 'invalid-credential';
  static const invalidLoginCredentials = 'INVALID_LOGIN_CREDENTIALS';
  static const wrongPassword = 'wrong-password';
  static const userNotFound = 'user-not-found';
  static const emailAlreadyInUse = 'email-already-in-use';
  static const invalidEmail = 'invalid-email';
  static const weakPassword = 'weak-password';
  static const networkRequestFailed = 'network-request-failed';
  static const tooManyRequests = 'too-many-requests';
  static const userDisabled = 'user-disabled';
}
