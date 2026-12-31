/// Supported categories for organizing shared expense groups.
enum ExpenseGroupCategory { trips, home, food, other }

/// Core domain entity representing a shared expense group in Splitra.
class ExpenseGroup {
  const ExpenseGroup({
    required this.id,
    required this.name,
    required this.description,
    required this.members,
    required this.category,
    required this.createdAt,
    this.balance = 0.0,
    this.lastActivityLabel = 'Just now',
  });

  final String id;
  final String name;
  final String description;
  final List<String> members;
  final ExpenseGroupCategory category;
  final DateTime createdAt;
  final double balance;
  final String lastActivityLabel;

  int get memberCount => members.length;

  ExpenseGroup copyWith({
    String? id,
    String? name,
    String? description,
    List<String>? members,
    ExpenseGroupCategory? category,
    DateTime? createdAt,
    double? balance,
    String? lastActivityLabel,
  }) {
    return ExpenseGroup(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      members: members ?? this.members,
      category: category ?? this.category,
      createdAt: createdAt ?? this.createdAt,
      balance: balance ?? this.balance,
      lastActivityLabel: lastActivityLabel ?? this.lastActivityLabel,
    );
  }
}
