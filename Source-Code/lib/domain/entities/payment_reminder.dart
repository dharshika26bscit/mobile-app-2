/// Origin of an automatically generated Splitra reminder.
enum ReminderSourceType { pendingRequest, unpaidBalance }

/// Core domain entity representing a scheduled reminder for a pending
/// expense request or an unpaid member balance.
class PaymentReminder {
  const PaymentReminder({
    required this.id,
    required this.sourceId,
    required this.sourceType,
    required this.title,
    required this.message,
    required this.groupName,
    required this.recipientName,
    required this.amount,
    required this.reminderDate,
    this.isCompleted = false,
    this.completedAt,
  });

  final String id;
  final String sourceId;
  final ReminderSourceType sourceType;
  final String title;
  final String message;
  final String groupName;
  final String recipientName;
  final double amount;
  final DateTime reminderDate;
  final bool isCompleted;
  final DateTime? completedAt;

  bool isOverdueRelativeTo(DateTime now) {
    if (isCompleted) return false;
    final today = DateTime(now.year, now.month, now.day);
    final remDay = DateTime(
      reminderDate.year,
      reminderDate.month,
      reminderDate.day,
    );
    return remDay.isBefore(today);
  }

  bool isDueTodayRelativeTo(DateTime now) {
    if (isCompleted) return false;
    final today = DateTime(now.year, now.month, now.day);
    final remDay = DateTime(
      reminderDate.year,
      reminderDate.month,
      reminderDate.day,
    );
    return remDay == today;
  }

  PaymentReminder copyWith({
    String? id,
    String? sourceId,
    ReminderSourceType? sourceType,
    String? title,
    String? message,
    String? groupName,
    String? recipientName,
    double? amount,
    DateTime? reminderDate,
    bool? isCompleted,
    DateTime? completedAt,
    bool clearCompletedAt = false,
  }) {
    return PaymentReminder(
      id: id ?? this.id,
      sourceId: sourceId ?? this.sourceId,
      sourceType: sourceType ?? this.sourceType,
      title: title ?? this.title,
      message: message ?? this.message,
      groupName: groupName ?? this.groupName,
      recipientName: recipientName ?? this.recipientName,
      amount: amount ?? this.amount,
      reminderDate: reminderDate ?? this.reminderDate,
      isCompleted: isCompleted ?? this.isCompleted,
      completedAt:
          clearCompletedAt ? null : (completedAt ?? this.completedAt),
    );
  }
}
