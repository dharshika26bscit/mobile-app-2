import '../../domain/entities/expense_group.dart';
import '../../domain/entities/group_member.dart';
import 'group_member_model.dart';

/// JSON-serializable data model mapping between storage and [ExpenseGroup].
class ExpenseGroupModel {
  const ExpenseGroupModel({
    required this.id,
    required this.name,
    required this.description,
    required this.members,
    required this.category,
    required this.createdAtIso,
    required this.balance,
    required this.lastActivityLabel,
    this.memberProfiles = const [],
  });

  factory ExpenseGroupModel.fromEntity(ExpenseGroup entity) {
    return ExpenseGroupModel(
      id: entity.id,
      name: entity.name,
      description: entity.description,
      members: entity.members,
      memberProfiles: entity.memberProfiles
          .map(GroupMemberModel.fromEntity)
          .toList(),
      category: entity.category.name,
      createdAtIso: entity.createdAt.toIso8601String(),
      balance: entity.balance,
      lastActivityLabel: entity.lastActivityLabel,
    );
  }

  factory ExpenseGroupModel.fromJson(Map<String, dynamic> json) {
    final rawMembers = json['members'];
    final members = rawMembers is List
        ? rawMembers.map((e) => e.toString()).toList()
        : <String>[];

    final rawProfiles = json['memberProfiles'];
    final profiles = rawProfiles is List
        ? rawProfiles
            .whereType<Map<String, dynamic>>()
            .map(GroupMemberModel.fromJson)
            .toList()
        : <GroupMemberModel>[];

    return ExpenseGroupModel(
      id: json['id']?.toString() ?? '',
      name: json['name']?.toString() ?? '',
      description: json['description']?.toString() ?? '',
      members: members,
      memberProfiles: profiles,
      category: json['category']?.toString() ?? ExpenseGroupCategory.other.name,
      createdAtIso:
          json['createdAt']?.toString() ?? DateTime.now().toIso8601String(),
      balance: (json['balance'] as num?)?.toDouble() ?? 0.0,
      lastActivityLabel: json['lastActivityLabel']?.toString() ?? 'Just now',
    );
  }

  final String id;
  final String name;
  final String description;
  final List<String> members;
  final List<GroupMemberModel> memberProfiles;
  final String category;
  final String createdAtIso;
  final double balance;
  final String lastActivityLabel;

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'members': members,
      'memberProfiles': memberProfiles.map((m) => m.toJson()).toList(),
      'category': category,
      'createdAt': createdAtIso,
      'balance': balance,
      'lastActivityLabel': lastActivityLabel,
    };
  }

  ExpenseGroup toEntity() {
    final parsedCategory = ExpenseGroupCategory.values.firstWhere(
      (value) => value.name == category,
      orElse: () => ExpenseGroupCategory.other,
    );
    final parsedDate = DateTime.tryParse(createdAtIso) ?? DateTime.now();

    final resolvedProfiles = memberProfiles.isNotEmpty
        ? memberProfiles.map((m) => m.toEntity()).toList()
        : GroupMember.fromNames(members, joinedAt: parsedDate);

    return ExpenseGroup(
      id: id,
      name: name,
      description: description,
      members: resolvedProfiles.map((m) => m.name).toList(),
      memberProfiles: resolvedProfiles,
      category: parsedCategory,
      createdAt: parsedDate,
      balance: balance,
      lastActivityLabel: lastActivityLabel,
    );
  }
}
