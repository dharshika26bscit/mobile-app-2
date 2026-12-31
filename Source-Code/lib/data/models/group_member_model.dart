import '../../domain/entities/group_member.dart';

/// JSON-serializable model for [GroupMember] persistence.
class GroupMemberModel {
  const GroupMemberModel({
    required this.id,
    required this.name,
    required this.role,
    required this.status,
    required this.inviteMethod,
    required this.joinedAtIso,
    this.email,
    this.inviteLink,
  });

  factory GroupMemberModel.fromEntity(GroupMember entity) {
    return GroupMemberModel(
      id: entity.id,
      name: entity.name,
      email: entity.email,
      role: entity.role.name,
      status: entity.status.name,
      inviteMethod: entity.inviteMethod.name,
      inviteLink: entity.inviteLink,
      joinedAtIso: entity.joinedAt.toIso8601String(),
    );
  }

  factory GroupMemberModel.fromJson(Map<String, dynamic> json) {
    return GroupMemberModel(
      id: json['id']?.toString() ?? '',
      name: json['name']?.toString() ?? '',
      email: json['email']?.toString(),
      role: json['role']?.toString() ?? MemberRole.member.name,
      status: json['status']?.toString() ?? ParticipationStatus.active.name,
      inviteMethod:
          json['inviteMethod']?.toString() ?? MemberInviteMethod.manual.name,
      inviteLink: json['inviteLink']?.toString(),
      joinedAtIso:
          json['joinedAt']?.toString() ?? DateTime.now().toIso8601String(),
    );
  }

  final String id;
  final String name;
  final String? email;
  final String role;
  final String status;
  final String inviteMethod;
  final String? inviteLink;
  final String joinedAtIso;

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      if (email != null) 'email': email,
      'role': role,
      'status': status,
      'inviteMethod': inviteMethod,
      if (inviteLink != null) 'inviteLink': inviteLink,
      'joinedAt': joinedAtIso,
    };
  }

  GroupMember toEntity() {
    return GroupMember(
      id: id,
      name: name,
      email: email,
      role: MemberRole.values.firstWhere(
        (v) => v.name == role,
        orElse: () => MemberRole.member,
      ),
      status: ParticipationStatus.values.firstWhere(
        (v) => v.name == status,
        orElse: () => ParticipationStatus.active,
      ),
      inviteMethod: MemberInviteMethod.values.firstWhere(
        (v) => v.name == inviteMethod,
        orElse: () => MemberInviteMethod.manual,
      ),
      inviteLink: inviteLink,
      joinedAt: DateTime.tryParse(joinedAtIso) ?? DateTime.now(),
    );
  }
}
