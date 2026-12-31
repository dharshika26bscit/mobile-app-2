import '../../core/constants/app_constants.dart';
import '../../domain/entities/user_profile.dart';
import '../../domain/repositories/profile_repository.dart';
import '../datasources/local_storage_service.dart';

/// Offline-first [ProfileRepository] backed by [LocalStorageService].
///
/// Passwords are stored locally as a lightweight salted digest solely for
/// demo-mode validation on this device.
class LocalProfileRepository implements ProfileRepository {
  LocalProfileRepository(this._storage);

  final LocalStorageService? _storage;

  static const UserProfile defaultProfile = UserProfile(
    name: 'Dharshika R',
    email: 'dharshika@splitra.app',
    phoneNumber: '+91 98765 43210',
    avatarStyle: AvatarStyle.aurora,
  );

  @override
  UserProfile loadProfile() {
    final storedName = _storage?.readString(AppConstants.userNameKey);
    final storedEmail = _storage?.readString(AppConstants.userEmailKey);
    final storedPhone = _storage?.readString(AppConstants.userPhoneKey);
    final storedAvatar = _storage?.readString(AppConstants.userAvatarKey);
    final storedPhotoUrl = _storage?.readString(AppConstants.userPhotoUrlKey);

    return UserProfile(
      name: (storedName != null && storedName.trim().isNotEmpty)
          ? storedName.trim()
          : defaultProfile.name,
      email: (storedEmail != null && storedEmail.trim().isNotEmpty)
          ? storedEmail.trim()
          : defaultProfile.email,
      phoneNumber: storedPhone?.trim() ?? defaultProfile.phoneNumber,
      avatarStyle: AvatarStyle.fromId(storedAvatar),
      photoUrl: (storedPhotoUrl != null && storedPhotoUrl.trim().isNotEmpty)
          ? storedPhotoUrl.trim()
          : null,
    );
  }

  @override
  Future<void> saveProfile(UserProfile profile) async {
    final storage = _storage;
    if (storage == null) return;
    await storage.writeString(AppConstants.userNameKey, profile.name.trim());
    await storage.writeString(AppConstants.userEmailKey, profile.email.trim());
    await storage.writeString(
      AppConstants.userPhoneKey,
      profile.phoneNumber.trim(),
    );
    await storage.writeString(
      AppConstants.userAvatarKey,
      profile.avatarStyle.id,
    );
    final trimmedUrl = profile.photoUrl?.trim() ?? '';
    if (trimmedUrl.isEmpty) {
      await storage.remove(AppConstants.userPhotoUrlKey);
    } else {
      await storage.writeString(AppConstants.userPhotoUrlKey, trimmedUrl);
    }
  }

  @override
  bool verifyPassword(String currentPassword) {
    final storedHash = _storage?.readString(AppConstants.userPasswordHashKey);
    if (storedHash == null || storedHash.isEmpty) {
      // Demo accounts without a previously saved password accept any non-empty
      // password that passes minimum login length.
      return currentPassword.length >= 6;
    }
    return storedHash == _hashPassword(currentPassword);
  }

  @override
  Future<void> updatePassword(String newPassword) async {
    final storage = _storage;
    if (storage == null) return;
    await storage.writeString(
      AppConstants.userPasswordHashKey,
      _hashPassword(newPassword),
    );
  }

  /// Deterministic FNV-1a 32-bit salted digest for local demo password checks.
  static String _hashPassword(String input) {
    const salt = 'splitra_local_v1::';
    final salted = '$salt$input';
    var hash = 0x811c9dc5;
    for (final unit in salted.codeUnits) {
      hash ^= unit;
      hash = (hash * 0x01000193) & 0xffffffff;
    }
    return hash.toRadixString(16).padLeft(8, '0');
  }
}
