import 'package:firebase_auth/firebase_auth.dart';

import '../../domain/entities/auth_user.dart';
import '../../domain/repositories/auth_repository.dart';

/// [AuthRepository] backed by Firebase Authentication when configured.
class FirebaseAuthRepository implements AuthRepository {
  FirebaseAuthRepository({FirebaseAuth? auth})
      : _auth = auth ?? FirebaseAuth.instance;

  final FirebaseAuth _auth;

  @override
  bool get isCloudEnabled => true;

  @override
  AuthUser? get currentUser {
    final user = _auth.currentUser;
    if (user == null) return null;
    final email = user.email ?? '';
    return AuthUser(
      uid: user.uid,
      name: _resolveDisplayName(user.displayName, email),
      email: email,
      isCloudBacked: true,
    );
  }

  @override
  Future<AuthUser> signIn({
    required String email,
    required String password,
  }) async {
    try {
      final credential = await _auth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      final user = credential.user;
      if (user == null) {
        throw const AuthException('Unable to sign in. Please try again.');
      }
      return AuthUser(
        uid: user.uid,
        name: _resolveDisplayName(user.displayName, user.email ?? email),
        email: user.email ?? email.trim(),
        isCloudBacked: true,
      );
    } on FirebaseAuthException catch (e) {
      throw AuthException(_mapErrorMessage(e), code: e.code);
    }
  }

  @override
  Future<AuthUser> register({
    required String name,
    required String email,
    required String password,
  }) async {
    try {
      final credential = await _auth.createUserWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      final user = credential.user;
      if (user == null) {
        throw const AuthException('Account creation failed. Please try again.');
      }
      final trimmedName = name.trim();
      if (trimmedName.isNotEmpty) {
        await user.updateDisplayName(trimmedName);
      }
      return AuthUser(
        uid: user.uid,
        name: _resolveDisplayName(trimmedName, user.email ?? email),
        email: user.email ?? email.trim(),
        isCloudBacked: true,
      );
    } on FirebaseAuthException catch (e) {
      throw AuthException(_mapErrorMessage(e), code: e.code);
    }
  }

  @override
  Future<void> sendPasswordReset(String email) async {
    try {
      await _auth.sendPasswordResetEmail(email: email.trim());
    } on FirebaseAuthException catch (e) {
      throw AuthException(_mapErrorMessage(e), code: e.code);
    }
  }

  @override
  Future<void> changePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    final user = _auth.currentUser;
    if (user == null || user.email == null) {
      throw const AuthException('Please sign in again to change password.');
    }
    try {
      final credential = EmailAuthProvider.credential(
        email: user.email!,
        password: currentPassword,
      );
      await user.reauthenticateWithCredential(credential);
      await user.updatePassword(newPassword);
    } on FirebaseAuthException catch (e) {
      throw AuthException(_mapErrorMessage(e), code: e.code);
    }
  }

  @override
  Future<void> signOut() => _auth.signOut();

  static String _resolveDisplayName(String? displayName, String email) {
    final trimmed = displayName?.trim() ?? '';
    if (trimmed.isNotEmpty) return trimmed;
    final prefix = email.split('@').first;
    if (prefix.isEmpty) return 'Splitra User';
    return '${prefix[0].toUpperCase()}${prefix.substring(1)}';
  }

  static String _mapErrorMessage(FirebaseAuthException error) {
    return switch (error.code) {
      'invalid-email' => 'The email address format is invalid.',
      'user-disabled' => 'This account has been disabled.',
      'user-not-found' ||
      'wrong-password' ||
      'invalid-credential' =>
        'Incorrect email or password.',
      'email-already-in-use' => 'An account already exists for this email.',
      'weak-password' => 'Choose a stronger password (at least 8 characters).',
      'too-many-requests' => 'Too many attempts. Please wait and try again.',
      'network-request-failed' => 'Network error. Check your connection.',
      _ => error.message ?? 'Authentication failed. Please try again.',
    };
  }
}

/// Offline fallback [AuthRepository] used when Firebase credentials are not yet
/// configured in `lib/firebase_options.dart`.
class LocalAuthFallbackRepository implements AuthRepository {
  LocalAuthFallbackRepository();

  AuthUser? _currentUser;

  @override
  bool get isCloudEnabled => false;

  @override
  AuthUser? get currentUser => _currentUser;

  @override
  Future<AuthUser> signIn({
    required String email,
    required String password,
  }) async {
    final trimmed = email.trim();
    final rawName = trimmed.split('@').first;
    final displayName = rawName.isEmpty
        ? 'Splitra'
        : '${rawName[0].toUpperCase()}${rawName.substring(1)}';
    _currentUser = AuthUser(
      uid: 'local-${trimmed.hashCode.abs()}',
      name: displayName,
      email: trimmed,
      isCloudBacked: false,
    );
    return _currentUser!;
  }

  @override
  Future<AuthUser> register({
    required String name,
    required String email,
    required String password,
  }) async {
    final trimmedEmail = email.trim();
    _currentUser = AuthUser(
      uid: 'local-${trimmedEmail.hashCode.abs()}',
      name: name.trim(),
      email: trimmedEmail,
      isCloudBacked: false,
    );
    return _currentUser!;
  }

  @override
  Future<void> sendPasswordReset(String email) async {}

  @override
  Future<void> changePassword({
    required String currentPassword,
    required String newPassword,
  }) async {}

  @override
  Future<void> signOut() async {
    _currentUser = null;
  }
}
