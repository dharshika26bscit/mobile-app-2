/// Curated gradient avatar styles available without external image dependencies.
enum AvatarStyle {
  initials('initials', 'Classic'),
  aurora('aurora', 'Aurora'),
  ocean('ocean', 'Ocean'),
  sunset('sunset', 'Sunset'),
  forest('forest', 'Forest'),
  berry('berry', 'Berry');

  const AvatarStyle(this.id, this.label);

  final String id;
  final String label;

  static AvatarStyle fromId(String? id) {
    return AvatarStyle.values.firstWhere(
      (style) => style.id == id,
      orElse: () => AvatarStyle.aurora,
    );
  }
}

/// Editable user profile entity persisted locally for the active Splitra user.
class UserProfile {
  const UserProfile({
    required this.name,
    required this.email,
    this.phoneNumber = '',
    this.avatarStyle = AvatarStyle.aurora,
    this.photoUrl,
  });

  final String name;
  final String email;
  final String phoneNumber;
  final AvatarStyle avatarStyle;
  final String? photoUrl;

  /// Up to two uppercase initials derived from [name], or `'S'` if blank.
  String get initials {
    final parts = name
        .trim()
        .split(RegExp(r'\s+'))
        .where((part) => part.isNotEmpty)
        .toList();
    if (parts.isEmpty) return 'S';
    if (parts.length == 1) {
      return parts.first.substring(0, 1).toUpperCase();
    }
    return (parts.first[0] + parts.last[0]).toUpperCase();
  }

  /// Whether a valid HTTP(S) photo URL is configured.
  bool get hasPhotoUrl {
    final trimmed = photoUrl?.trim() ?? '';
    return trimmed.startsWith('https://') || trimmed.startsWith('http://');
  }

  UserProfile copyWith({
    String? name,
    String? email,
    String? phoneNumber,
    AvatarStyle? avatarStyle,
    String? photoUrl,
    bool clearPhotoUrl = false,
  }) {
    return UserProfile(
      name: name ?? this.name,
      email: email ?? this.email,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      avatarStyle: avatarStyle ?? this.avatarStyle,
      photoUrl: clearPhotoUrl ? null : (photoUrl ?? this.photoUrl),
    );
  }
}
