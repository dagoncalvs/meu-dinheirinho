import 'exceptions.dart';

/// UI-facing error type returned inside `Either<Failure, T>` from repositories.
///
/// Each failure carries a user-friendly [message] already in pt-BR so the
/// presentation layer can show it verbatim.
sealed class Failure {
  const Failure(this.message);

  final String message;

  @override
  String toString() => '$runtimeType: $message';
}

/// No connectivity / timeout.
class NetworkFailure extends Failure {
  const NetworkFailure([super.message = 'Sem conexão. Verifique sua internet.']);
}

/// Server returned an error (4xx/5xx that isn't auth).
class ServerFailure extends Failure {
  const ServerFailure([super.message = 'Algo deu errado. Tente novamente.']);
}

/// Session expired / unauthorized — the app should route back to login.
class AuthFailure extends Failure {
  const AuthFailure([super.message = 'Sua sessão expirou. Entre novamente.']);
}

/// Client-side validation error (shown inline near the offending field).
class ValidationFailure extends Failure {
  const ValidationFailure(super.message);
}

/// Unexpected / unclassified error.
class UnexpectedFailure extends Failure {
  const UnexpectedFailure([super.message = 'Erro inesperado.']);
}

/// Maps a caught [AppException] to the matching [Failure].
Failure mapExceptionToFailure(Object error) {
  return switch (error) {
    NetworkException() => NetworkFailure(error.message),
    UnauthorizedException() => AuthFailure(error.message),
    ValidationException() => ValidationFailure(error.message),
    ServerException() => ServerFailure(error.message),
    ParsingException() => ServerFailure(error.message),
    _ => const UnexpectedFailure(),
  };
}
