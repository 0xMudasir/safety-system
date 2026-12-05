import 'package:safetysystem/core/constants.dart';
import 'package:safetysystem/core/l10n/generated/app_localizations.dart';
import 'package:safetysystem/features/account/domain/account_failure.dart';
import 'package:safetysystem/features/account/domain/account_fields.dart';

/// The fields of the account screens, each with its own messages.
enum AccountField { email, password, name, phoneNumber }

/// The message for [failure], which says what to do next (SRS 4.6).
String accountFailureMessage(AppLocalizations l10n, AccountFailure failure) =>
    switch (failure) {
      AccountFailure.wrongCredentials => l10n.errorWrongCredentials,
      AccountFailure.emailInUse => l10n.errorEmailInUse,
      AccountFailure.invalidEmail => l10n.errorEmailInvalid,
      AccountFailure.weakPassword => l10n.errorWeakPassword,
      AccountFailure.emailNotVerified => l10n.errorEmailNotVerified,
      AccountFailure.noConnection => l10n.errorNoConnection,
      AccountFailure.tooManyAttempts => l10n.errorTooManyAttempts,
      AccountFailure.accountSuspended => l10n.errorAccountSuspended,
      AccountFailure.unexpected => l10n.errorUnexpected,
    };

/// The message under [field] for [problem], or null when there is none.
String? fieldMessage(
  AppLocalizations l10n,
  AccountField field,
  FieldProblem? problem,
) => switch ((field, problem)) {
  (_, null) => null,
  (AccountField.email, FieldProblem.missing) => l10n.errorEmailMissing,
  (AccountField.password, FieldProblem.missing) => l10n.errorPasswordMissing,
  (AccountField.name, FieldProblem.missing) => l10n.errorNameMissing,
  (AccountField.phoneNumber, FieldProblem.missing) =>
    l10n.errorPhoneNumberMissing,
  (_, FieldProblem.invalidEmail) => l10n.errorEmailInvalid,
  (_, FieldProblem.passwordTooShort) => l10n.errorPasswordTooShort(
    AppConstants.minimumPasswordLength,
  ),
  (_, FieldProblem.nameTooLong) => l10n.errorNameTooLong(
    AppConstants.maximumNameLength,
  ),
  (_, FieldProblem.invalidPhoneNumber) => l10n.errorPhoneNumberInvalid,
};
