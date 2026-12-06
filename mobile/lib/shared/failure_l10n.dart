import '../core/error/failure.dart';
import '../l10n/app_localizations.dart';

/// Turns a [Failure] into text for the user.
extension FailureL10n on Failure {
  String message(AppLocalizations l10n) => switch (this) {
        NetworkFailure() => l10n.errorNetwork,
        UnauthorizedFailure() => l10n.errorWrongCredentials,
        ForbiddenFailure() => l10n.errorForbidden,
        ValidationFailure() => l10n.errorValidation,
        ConflictFailure() => l10n.errorEmailTaken,
        ServerFailure() => l10n.errorServer,
      };
}
