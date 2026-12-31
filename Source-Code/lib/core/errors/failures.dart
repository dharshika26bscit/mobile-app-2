import '../../domain/entities/auth_user.dart';

/// Base failure type used across domain and data layers.
sealed class Failure {
  const Failure(this.message);

  final String message;

  @override
  String toString() => message;
}

class StorageFailure extends Failure {
  const StorageFailure(super.message);
}

class ValidationFailure extends Failure {
  const ValidationFailure(super.message);
}

class AuthenticationFailure extends Failure {
  const AuthenticationFailure(super.message);
}

class AuthorizationFailure extends Failure {
  const AuthorizationFailure(super.message);
}

class NetworkFailure extends Failure {
  const NetworkFailure(super.message);
}

class UnexpectedFailure extends Failure {
  const UnexpectedFailure(super.message);
}

/// Converts raw exceptions into safe, user-facing messages without leaking
/// internal stack traces or sensitive backend details.
abstract final class ErrorMapper {
  static String toUserMessage(Object error) {
    if (error is Failure) return error.message;
    if (error is AuthException) return error.message;

    final raw = error.toString().toLowerCase();
    if (raw.contains('permission-denied') ||
        raw.contains('unauthorized') ||
        raw.contains('forbidden')) {
      return 'You do not have permission to access this resource.';
    }
    if (raw.contains('network') ||
        raw.contains('socket') ||
        raw.contains('offline') ||
        raw.contains('unavailable')) {
      return 'Network unavailable. Please check your connection and try again.';
    }
    if (raw.contains('timeout') || raw.contains('deadline-exceeded')) {
      return 'The request timed out. Please try again.';
    }
    return 'Something went wrong. Please try again safely.';
  }
}
