import '../../domain/entities/expense_request.dart';

/// JSON-serializable model mapping between storage and [ExpenseRequest].
class ExpenseRequestModel {
  const ExpenseRequestModel({
    required this.id,
    required this.groupName,
    required this.senderName,
    required this.recipientName,
    required this.amount,
    required this.reason,
    required this.dueDateIso,
    required this.status,
    required this.createdAtIso,
    this.groupId,
  });

  factory ExpenseRequestModel.fromEntity(ExpenseRequest entity) {
    return ExpenseRequestModel(
      id: entity.id,
      groupId: entity.groupId,
      groupName: entity.groupName,
      senderName: entity.senderName,
      recipientName: entity.recipientName,
      amount: entity.amount,
      reason: entity.reason,
      dueDateIso: entity.dueDate.toIso8601String(),
      status: entity.status.name,
      createdAtIso: entity.createdAt.toIso8601String(),
    );
  }

  factory ExpenseRequestModel.fromJson(Map<String, dynamic> json) {
    return ExpenseRequestModel(
      id: json['id']?.toString() ?? '',
      groupId: json['groupId']?.toString(),
      groupName: json['groupName']?.toString() ?? 'General',
      senderName: json['senderName']?.toString() ?? 'You',
      recipientName: json['recipientName']?.toString() ?? '',
      amount: (json['amount'] as num?)?.toDouble() ?? 0.0,
      reason: json['reason']?.toString() ?? '',
      dueDateIso:
          json['dueDate']?.toString() ?? DateTime.now().toIso8601String(),
      status: json['status']?.toString() ?? ExpenseRequestStatus.pending.name,
      createdAtIso:
          json['createdAt']?.toString() ?? DateTime.now().toIso8601String(),
    );
  }

  final String id;
  final String? groupId;
  final String groupName;
  final String senderName;
  final String recipientName;
  final double amount;
  final String reason;
  final String dueDateIso;
  final String status;
  final String createdAtIso;

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      if (groupId != null) 'groupId': groupId,
      'groupName': groupName,
      'senderName': senderName,
      'recipientName': recipientName,
      'amount': amount,
      'reason': reason,
      'dueDate': dueDateIso,
      'status': status,
      'createdAt': createdAtIso,
    };
  }

  ExpenseRequest toEntity() {
    final parsedStatus = ExpenseRequestStatus.values.firstWhere(
      (s) => s.name == status,
      orElse: () => ExpenseRequestStatus.pending,
    );
    final parsedDueDate = DateTime.tryParse(dueDateIso) ?? DateTime.now();
    final parsedCreatedAt = DateTime.tryParse(createdAtIso) ?? parsedDueDate;

    return ExpenseRequest(
      id: id,
      groupId: groupId,
      groupName: groupName,
      senderName: senderName,
      recipientName: recipientName,
      amount: amount,
      reason: reason,
      dueDate: parsedDueDate,
      status: parsedStatus,
      createdAt: parsedCreatedAt,
    );
  }
}
