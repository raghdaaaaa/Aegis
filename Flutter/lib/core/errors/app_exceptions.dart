class AppException implements Exception {
  const AppException(this.message, {this.statusCode});

  final String message;
  final int? statusCode;

  @override
  String toString() => message;
}

class NetworkException extends AppException {
  const NetworkException(super.message);
}

class RequestTimeoutException extends NetworkException {
  const RequestTimeoutException()
      : super('The Aegis API request timed out. Please try again.');
}

class AuthenticationRequiredException extends AppException {
  const AuthenticationRequiredException()
      : super('Your session could not be verified. Sign in again.');
}

class ApiException extends AppException {
  const ApiException(super.message, {super.statusCode});
}

class UnauthorizedException extends ApiException {
  const UnauthorizedException()
      : super(
          'Your session has expired. Sign in again.',
          statusCode: 401,
        );
}

class ForbiddenException extends ApiException {
  const ForbiddenException()
      : super(
          'You do not have access to this resource.',
          statusCode: 403,
        );
}

class ServerException extends ApiException {
  const ServerException(super.message, {super.statusCode});
}

class ResponseFormatException extends AppException {
  const ResponseFormatException(super.message, {super.statusCode});
}

String userMessageFor(Object error) {
  if (error is UnauthorizedException) {
    return error.message;
  }
  if (error is AuthenticationRequiredException) {
    return error.message;
  }
  if (error is ForbiddenException) {
    return error.message;
  }
  if (error is RequestTimeoutException) {
    return 'The request timed out. Please try again.';
  }
  if (error is ServerException) {
    return 'The Aegis service is unavailable right now. Please try again.';
  }
  if (error is NetworkException) {
    return 'Check your internet connection and try again.';
  }
  if (error is ResponseFormatException) {
    return 'The Aegis service returned an unexpected response.';
  }
  if (error is ApiException) {
    return 'The request could not be completed. Please try again.';
  }
  return 'Something went wrong. Please try again.';
}
