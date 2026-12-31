import '../../domain/entities/expense_entry.dart';

/// JSON-serializable model mapping between local storage and [ExpenseEntry].
class ExpenseEntryModel {
  const ExpenseEntryModel({
    required this.id,
    required this.title,
    required this.amount,
    required this.category,
    required this.dateIso,
    required this.description,
    required this.payerName,
    required this.paymentMode,
    required this.groupName,
    required this.createdAtIso,
    this.groupId,
  });

  factory ExpenseEntryModel.fromEntity(ExpenseEntry entity) {
    return ExpenseEntryModel(
      id: entity.id,
      title: entity.title,
      amount: entity.amount,
      category: entity.category.name,
      dateIso: entity.date.toIso8601String(),
      description: entity.description,
      payerName: entity.payerName,
      paymentMode: entity.paymentMode.name,
      groupId: entity.groupId,
      groupName: entity.groupName,
      createdAtIso: entity.createdAt.toIso8601String(),
    );
  }

  factory ExpenseEntryModel.fromJson(Map<String, dynamic> json) {
    return ExpenseEntryModel(
      id: json['id']?.toString() ?? '',
      title: json['title']?.toString() ?? '',
      amount: (json['amount'] as num?)?.toDouble() ?? 0.0,
      category: json['category']?.toString() ?? ExpenseCategory.other.name,
      dateIso: json['date']?.toString() ?? DateTime.now().toIso8601String(),
      description: json['description']?.toString() ?? '',
      payerName: json['payerName']?.toString() ?? 'You',
      paymentMode: json['paymentMode']?.toString() ?? PaymentMode.upi.name,
      groupId: json['groupId']?.toString(),
      groupName: json['groupName']?.toString() ?? 'General',
      createdAtIso:
          json['createdAt']?.toString() ?? DateTime.now().toIso8601String(),
    );
  }

  final String id;
  final String title;
  final double amount;
  final String category;
  final String dateIso;
  final String description;
  final String payerName;
  final String paymentMode;
  final String? groupId;
  final String groupName;
  final String createdAtIso;

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'amount': amount,
      'category': category,
      'date': dateIso,
      'description': description,
      'payerName': payerName,
      'paymentMode': paymentMode,
      if (groupId != null) 'groupId': groupId,
      'groupName': groupName,
      'createdAt': createdAtIso,
    };
  }

  ExpenseEntry toEntity() {
    final parsedCategory = ExpenseCategory.values.firstWhere(
      (c) => c.name == category,
      orElse: () => ExpenseCategory.other,
    );
    final parsedMode = PaymentMode.values.firstWhere(
      (m) => m.name == paymentMode,
      orElse: () => PaymentMode.upi,
    );
    final parsedDate = DateTime.tryParse(dateIso) ?? DateTime.now();
    final parsedCreatedAt = DateTime.tryParse(createdAtIso) ?? parsedDate;

    return ExpenseEntry(
      id: id,
      title: title,
      amount: amount,
      category: parsedCategory,
      date: parsedDate,
      description: description,
      payerName: payerName,
      paymentMode: parsedMode,
      groupId: groupId,
      groupName: groupName,
      createdAt: parsedCreatedAt,
    );
  }
}
