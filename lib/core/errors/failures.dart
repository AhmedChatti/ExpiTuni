/// Base failure type for domain-layer error propagation.
sealed class Failure {
  const Failure(this.message);

  final String message;
}

/// Server or Firebase backend failure.
final class ServerFailure extends Failure {
  const ServerFailure([super.message = 'Server error occurred']);
}

/// Local cache or storage failure.
final class CacheFailure extends Failure {
  const CacheFailure([super.message = 'Cache error occurred']);
}

/// Authentication-related failure.
final class AuthFailure extends Failure {
  const AuthFailure([super.message = 'Authentication failed']);
}

/// Network connectivity failure.
final class NetworkFailure extends Failure {
  const NetworkFailure([super.message = 'No internet connection']);
}

/// Permission denied (Firestore rules, location, etc.).
final class PermissionFailure extends Failure {
  const PermissionFailure([super.message = 'Permission denied']);
}

/// Resource not found.
final class NotFoundFailure extends Failure {
  const NotFoundFailure([super.message = 'Resource not found']);
}

/// Validation failure for user input.
final class ValidationFailure extends Failure {
  const ValidationFailure([super.message = 'Invalid input']);
}

/// Maps Firebase and generic exceptions to [Failure] types.
Failure mapExceptionToFailure(Object error) {
  final message = error.toString();
  if (message.contains('network') || message.contains('SocketException')) {
    return NetworkFailure(message);
  }
  if (message.contains('permission') || message.contains('PERMISSION_DENIED')) {
    return PermissionFailure(message);
  }
  if (message.contains('not-found') || message.contains('NOT_FOUND')) {
    return NotFoundFailure(message);
  }
  if (message.contains('auth') || message.contains('AUTH')) {
    return AuthFailure(message);
  }
  return ServerFailure(message);
}
