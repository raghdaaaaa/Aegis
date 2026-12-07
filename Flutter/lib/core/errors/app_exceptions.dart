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

class ApiException extends AppException {
  const ApiException(super.message, {super.statusCode});
}

class ResponseFormatException extends AppException {
  const ResponseFormatException(super.message, {super.statusCode});
}
