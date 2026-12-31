import '../../domain/entities/payment_reminder.dart';

/// JSON-serializable model mapping between storage and [PaymentReminder].
class PaymentReminderModel {
  const PaymentReminderModel({
    required this.id,
    required this.sourceId,
    required this.sourceType,
    required this.title,
    required this.message,
    required this.groupName,
    required this.recipientName,
    required this.amount,
    required this.reminderDateIso,
    this.isCompleted = false,
    this.completedAtIso,
  });

  factory PaymentReminderModel.fromEntity(PaymentReminder entity) {
    return PaymentReminderModel(
      id: entity.id,
      sourceId: entity.sourceId,
      sourceType: entity.sourceType.name,
      title: entity.title,
      message: entity.message,
      groupName: entity.groupName,
      recipientName: entity.recipientName,
      amount: entity.amount,
      reminderDateIso: entity.reminderDate.toIso8601String(),
      isCompleted: entity.isCompleted,
      completedAtIso: entity.completedAt?.toIso8601String(),
    );
  }

  factory PaymentReminderModel.fromJson(Map<String, dynamic> json) {
    return PaymentReminderModel(
      id: json['id']?.toString() ?? '',
      sourceId: json['sourceId']?.toString() ?? '',
      sourceType: json['sourceType']?.toString() ??
          ReminderSourceType.unpaidBalance.name,
      title: json['title']?.toString() ?? '',
      message: json['message']?.toString() ?? '',
      groupName: json['groupName']?.toString() ?? 'General',
      recipientName: json['recipientName']?.toString() ?? '',
      amount: (json['amount'] as num?)?.toDouble() ?? 0.0,
      reminderDateIso: json['reminderDate']?.toString() ??
          DateTime.now().toIso8601String(),
      isCompleted: json['isCompleted'] == true,
      completedAtIso: json['completedAt']?.toString(),
    );
  }

  final String id;
  final String sourceId;
  final String sourceType;
  final String title;
  final String message;
  final String groupName;
  final String recipientName;
  final double amount;
  final String reminderDateIso;
  final bool isCompleted;
  final String? completedAtIso;

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'sourceId': sourceId,
      'sourceType': sourceType,
      'title': title,
      'message': message,
      'groupName': groupName,
      'recipientName': recipientName,
      'amount': amount,
      'reminderDate': reminderDateIso,
      'isCompleted': isCompleted,
      if (completedAtIso != null) 'completedAt': completedAtIso,
    };
  }

  PaymentReminder toEntity() {
    final parsedType = ReminderSourceType.values.firstWhere(
      (t) => t.name == sourceType,
      orElse: () => ReminderSourceType.unpaidBalance,
    );
    return PaymentReminder(
      id: id,
      sourceId: sourceId,
      sourceType: parsedType,
      title: title,
      message: message,
      groupName: groupName,
      recipientName: recipientName,
      amount: amount,
      reminderDate: DateTime.tryParse(reminderDateIso) ?? DateTime.now(),
      isCompleted: isCompleted,
      completedAt:
          completedAtIso != null ? DateTime.tryParse(completedAtIso!) : null,
    );
  }
}
