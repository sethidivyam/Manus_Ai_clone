sealed class AppException implements Exception {
  const AppException(this.message, [this.code]);
  final String message;
  final int? code;

  @override
  String toString() => message;
}

final class NetworkException extends AppException {
  const NetworkException(super.message, [super.code]);
}

final class ApiException extends AppException {
  const ApiException(super.message, [super.code]);
}

final class StorageException extends AppException {
  const StorageException(super.message, [super.code]);
}

final class StreamCancelledException extends AppException {
  const StreamCancelledException() : super('Stream was cancelled');
}

final class InvalidApiKeyException extends AppException {
  const InvalidApiKeyException() : super('Invalid or missing API key', 401);
}

final class RateLimitException extends AppException {
  const RateLimitException() : super('Rate limit exceeded. Try again later.', 429);
}

final class UnknownException extends AppException {
  const UnknownException([super.message = 'An unexpected error occurred']);
}
