/// Authenticated user summary shared between Firebase Auth and local mode.
class AuthUser {
  const AuthUser({
    required this.uid,
    required this.name,
    required this.email,
    this.isCloudBacked = false,
  });

  final String uid;
  final String name;
  final String email;
  final bool isCloudBacked;
}

/// Error raised by authentication operations with user-friendly messages.
class AuthException implements Exception {
  const AuthException(this.message, {this.code});

  final String message;
  final String? code;

  @override
  String toString() => message;
}
