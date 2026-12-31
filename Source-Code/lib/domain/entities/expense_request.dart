/// Lifecycle status for a shared expense payment request.
enum ExpenseRequestStatus { pending, accepted, paid, declined }

/// Core domain entity representing a shared expense request sent to a member.
class ExpenseRequest {
  const ExpenseRequest({
    required this.id,
    required this.groupName,
    required this.senderName,
    required this.recipientName,
    required this.amount,
    required this.reason,
    required this.dueDate,
    required this.status,
    required this.createdAt,
    this.groupId,
  });

  final String id;
  final String? groupId;
  final String groupName;
  final String senderName;
  final String recipientName;
  final double amount;
  final String reason;
  final DateTime dueDate;
  final ExpenseRequestStatus status;
  final DateTime createdAt;

  /// True if the request is still open and past its due date.
  bool isOverdueRelativeTo(DateTime now) {
    if (status == ExpenseRequestStatus.paid ||
        status == ExpenseRequestStatus.declined) {
      return false;
    }
    final today = DateTime(now.year, now.month, now.day);
    final dueDay = DateTime(dueDate.year, dueDate.month, dueDate.day);
    return dueDay.isBefore(today);
  }

  /// True if the request is open and due today or within 2 days.
  bool isDueSoonRelativeTo(DateTime now) {
    if (status == ExpenseRequestStatus.paid ||
        status == ExpenseRequestStatus.declined) {
      return false;
    }
    final today = DateTime(now.year, now.month, now.day);
    final dueDay = DateTime(dueDate.year, dueDate.month, dueDate.day);
    final diff = dueDay.difference(today).inDays;
    return diff >= 0 && diff <= 2;
  }

  ExpenseRequest copyWith({
    String? id,
    String? groupId,
    String? groupName,
    String? senderName,
    String? recipientName,
    double? amount,
    String? reason,
    DateTime? dueDate,
    ExpenseRequestStatus? status,
    DateTime? createdAt,
  }) {
    return ExpenseRequest(
      id: id ?? this.id,
      groupId: groupId ?? this.groupId,
      groupName: groupName ?? this.groupName,
      senderName: senderName ?? this.senderName,
      recipientName: recipientName ?? this.recipientName,
      amount: amount ?? this.amount,
      reason: reason ?? this.reason,
      dueDate: dueDate ?? this.dueDate,
      status: status ?? this.status,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
