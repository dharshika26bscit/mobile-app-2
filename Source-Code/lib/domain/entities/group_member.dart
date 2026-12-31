/// Role assigned to a member inside a Splitra expense group.
enum MemberRole { admin, coAdmin, member }

/// Current participation state for a member in an expense group.
enum ParticipationStatus { active, pending, declined }

/// Method used to add or invite a member to an expense group.
enum MemberInviteMethod { manual, email, inviteLink }

/// Domain entity describing a group member's profile, role, and status.
class GroupMember {
  const GroupMember({
    required this.id,
    required this.name,
    required this.role,
    required this.status,
    required this.inviteMethod,
    required this.joinedAt,
    this.email,
    this.inviteLink,
  });

  final String id;
  final String name;
  final String? email;
  final MemberRole role;
  final ParticipationStatus status;
  final MemberInviteMethod inviteMethod;
  final String? inviteLink;
  final DateTime joinedAt;

  /// One- or two-letter uppercase initials for the member's profile avatar.
  String get initials {
    final parts = name
        .trim()
        .split(RegExp(r'\s+'))
        .where((part) => part.isNotEmpty)
        .toList();
    if (parts.isEmpty) return '?';
    if (parts.length == 1) return parts.first[0].toUpperCase();
    return '${parts.first[0]}${parts[1][0]}'.toUpperCase();
  }

  /// Generates a deterministic-safe list of default member profiles from names.
  static List<GroupMember> fromNames(
    List<String> names, {
    DateTime? joinedAt,
  }) {
    final timestamp = joinedAt ?? DateTime.now();
    final profiles = <GroupMember>[];
    for (var i = 0; i < names.length; i++) {
      final cleaned = names[i].trim();
      if (cleaned.isEmpty) continue;
      final isCreator = i == 0;
      profiles.add(
        GroupMember(
          id: 'MEM-${i + 1}',
          name: cleaned,
          role: isCreator ? MemberRole.admin : MemberRole.member,
          status: ParticipationStatus.active,
          inviteMethod: MemberInviteMethod.manual,
          joinedAt: timestamp,
        ),
      );
    }
    return profiles;
  }

  GroupMember copyWith({
    String? id,
    String? name,
    String? email,
    MemberRole? role,
    ParticipationStatus? status,
    MemberInviteMethod? inviteMethod,
    String? inviteLink,
    DateTime? joinedAt,
  }) {
    return GroupMember(
      id: id ?? this.id,
      name: name ?? this.name,
      email: email ?? this.email,
      role: role ?? this.role,
      status: status ?? this.status,
      inviteMethod: inviteMethod ?? this.inviteMethod,
      inviteLink: inviteLink ?? this.inviteLink,
      joinedAt: joinedAt ?? this.joinedAt,
    );
  }
}
