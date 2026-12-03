/// Low-level exceptions thrown by data sources / the [ApiClient].
///
/// These never reach the UI directly — repositories catch them and convert
/// them into [Failure]s.
library;

/// Base class for all app data-layer exceptions.
sealed class AppException implements Exception {
  const AppException(this.message, {this.statusCode});

  final String message;
  final int? statusCode;

  @override
  String toString() => '$runtimeType($statusCode): $message';
}

/// The device has no connectivity or the request timed out.
class NetworkException extends AppException {
  const NetworkException([super.message = 'Sem conexão com a internet.']);
}

/// The server answered with a non-2xx status code (>=400).
class ServerException extends AppException {
  const ServerException(super.message, {super.statusCode});
}

/// Authentication failed / token invalid (401) and refresh was not possible.
class UnauthorizedException extends AppException {
  const UnauthorizedException([super.message = 'Sessão expirada.'])
      : super(statusCode: 401);
}

/// Response body could not be parsed as expected.
class ParsingException extends AppException {
  const ParsingException([super.message = 'Resposta inválida do servidor.']);
}

/// Client-side validation failure (e.g. spend greater than balance).
class ValidationException extends AppException {
  const ValidationException(super.message);
}
