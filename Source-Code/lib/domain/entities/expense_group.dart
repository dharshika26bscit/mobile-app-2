import 'group_member.dart';

/// Supported categories for organizing shared expense groups.
enum ExpenseGroupCategory { trips, home, food, other }

/// Core domain entity representing a shared expense group in Splitra.
class ExpenseGroup {
  ExpenseGroup({
    required this.id,
    required this.name,
    required this.description,
    required List<String> members,
    required this.category,
    required this.createdAt,
    List<GroupMember>? memberProfiles,
    this.balance = 0.0,
    this.lastActivityLabel = 'Just now',
  })  : memberProfiles = List.unmodifiable(
          memberProfiles ??
              GroupMember.fromNames(members, joinedAt: createdAt),
        ),
        members = List.unmodifiable(
          memberProfiles != null
              ? memberProfiles.map((m) => m.name).toList()
              : members,
        );

  final String id;
  final String name;
  final String description;
  final List<String> members;
  final List<GroupMember> memberProfiles;
  final ExpenseGroupCategory category;
  final DateTime createdAt;
  final double balance;
  final String lastActivityLabel;

  int get memberCount => memberProfiles.length;

  int get activeMemberCount => memberProfiles
      .where((m) => m.status == ParticipationStatus.active)
      .length;

  int get pendingMemberCount => memberProfiles
      .where((m) => m.status == ParticipationStatus.pending)
      .length;

  ExpenseGroup copyWith({
    String? id,
    String? name,
    String? description,
    List<String>? members,
    List<GroupMember>? memberProfiles,
    ExpenseGroupCategory? category,
    DateTime? createdAt,
    double? balance,
    String? lastActivityLabel,
  }) {
    final resolvedProfiles = memberProfiles ??
        (members != null
            ? GroupMember.fromNames(
                members,
                joinedAt: createdAt ?? this.createdAt,
              )
            : this.memberProfiles);

    return ExpenseGroup(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      members: resolvedProfiles.map((m) => m.name).toList(),
      memberProfiles: resolvedProfiles,
      category: category ?? this.category,
      createdAt: createdAt ?? this.createdAt,
      balance: balance ?? this.balance,
      lastActivityLabel: lastActivityLabel ?? this.lastActivityLabel,
    );
  }
}
