/// Errors the domain and presentation layers know about.
/// They carry no user-facing text: the UI maps each type to a localized message.
sealed class Failure {
  const Failure([this.detail]);

  /// Technical detail for logs, never shown to the user.
  final String? detail;
}

/// No connection, timeout or DNS error.
final class NetworkFailure extends Failure {
  const NetworkFailure([super.detail]);
}

/// 401: wrong credentials or expired token.
final class UnauthorizedFailure extends Failure {
  const UnauthorizedFailure([super.detail]);
}

/// 403: the user is not linked to this patient.
final class ForbiddenFailure extends Failure {
  const ForbiddenFailure([super.detail]);
}

/// 400 or 422: the server rejected the input.
final class ValidationFailure extends Failure {
  const ValidationFailure([super.detail]);
}

/// 409: for example an email that is already registered.
final class ConflictFailure extends Failure {
  const ConflictFailure([super.detail]);
}

/// 5xx or an unreadable response.
final class ServerFailure extends Failure {
  const ServerFailure([super.detail]);
}
