import '../entities/user_profile.dart';

/// Abstraction for persisting the signed-in user's profile and password hash.
abstract class ProfileRepository {
  UserProfile loadProfile();

  Future<void> saveProfile(UserProfile profile);

  bool verifyPassword(String currentPassword);

  Future<void> updatePassword(String newPassword);
}
