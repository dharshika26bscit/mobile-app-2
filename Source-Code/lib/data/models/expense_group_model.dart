import '../../domain/entities/expense_group.dart';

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
  });

  factory ExpenseGroupModel.fromEntity(ExpenseGroup entity) {
    return ExpenseGroupModel(
      id: entity.id,
      name: entity.name,
      description: entity.description,
      members: entity.members,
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

    return ExpenseGroupModel(
      id: json['id']?.toString() ?? '',
      name: json['name']?.toString() ?? '',
      description: json['description']?.toString() ?? '',
      members: members,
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

    return ExpenseGroup(
      id: id,
      name: name,
      description: description,
      members: List.unmodifiable(members),
      category: parsedCategory,
      createdAt: parsedDate,
      balance: balance,
      lastActivityLabel: lastActivityLabel,
    );
  }
}
