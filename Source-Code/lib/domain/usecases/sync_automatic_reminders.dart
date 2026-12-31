import '../entities/expense_request.dart';
import '../entities/payment_record.dart';
import '../entities/payment_reminder.dart';

/// Automatically derives reminders from pending expense requests and unpaid
/// balances while preserving existing completion state and reminder dates.
class SyncAutomaticReminders {
  const SyncAutomaticReminders();

  List<PaymentReminder> call({
    required List<PaymentReminder> existing,
    required List<ExpenseRequest> requests,
    required List<PaymentRecord> payments,
    DateTime? now,
  }) {
    final reference = now ?? DateTime.now();
    final today = DateTime(reference.year, reference.month, reference.day);

    final bySourceKey = <String, PaymentReminder>{
      for (final r in existing) '${r.sourceType.name}:${r.sourceId}': r,
    };

    final synced = <PaymentReminder>[];
    final seenKeys = <String>{};

    // 1. Pending expense requests.
    for (final request in requests) {
      if (request.status != ExpenseRequestStatus.pending) continue;
      final key = '${ReminderSourceType.pendingRequest.name}:${request.id}';
      seenKeys.add(key);

      final prior = bySourceKey[key];
      final dueDay = DateTime(
        request.dueDate.year,
        request.dueDate.month,
        request.dueDate.day,
      );
      final autoDate = dueDay.isBefore(today)
          ? dueDay
          : dueDay.subtract(const Duration(days: 1)).isBefore(today)
              ? today
              : dueDay.subtract(const Duration(days: 1));

      if (prior != null) {
        synced.add(
          prior.copyWith(
            title: 'Pending request: ${request.recipientName}',
            message: request.reason,
            groupName: request.groupName,
            recipientName: request.recipientName,
            amount: request.amount,
          ),
        );
      } else {
        synced.add(
          PaymentReminder(
            id: 'REM-REQ-${request.id}',
            sourceId: request.id,
            sourceType: ReminderSourceType.pendingRequest,
            title: 'Pending request: ${request.recipientName}',
            message: request.reason,
            groupName: request.groupName,
            recipientName: request.recipientName,
            amount: request.amount,
            reminderDate: autoDate,
          ),
        );
      }
    }

    // 2. Unpaid member balances.
    for (final payment in payments) {
      if (payment.isPaid || payment.remainingBalance <= 0) continue;
      final key = '${ReminderSourceType.unpaidBalance.name}:${payment.id}';
      seenKeys.add(key);

      final prior = bySourceKey[key];
      final defaultDate = today.add(const Duration(days: 1));

      if (prior != null) {
        synced.add(
          prior.copyWith(
            title: 'Unpaid balance: ${payment.memberName}',
            message: payment.note.isNotEmpty
                ? payment.note
                : 'Awaiting settlement for ${payment.groupName}.',
            groupName: payment.groupName,
            recipientName: payment.memberName,
            amount: payment.remainingBalance,
          ),
        );
      } else {
        synced.add(
          PaymentReminder(
            id: 'REM-PAY-${payment.id}',
            sourceId: payment.id,
            sourceType: ReminderSourceType.unpaidBalance,
            title: 'Unpaid balance: ${payment.memberName}',
            message: payment.note.isNotEmpty
                ? payment.note
                : 'Awaiting settlement for ${payment.groupName}.',
            groupName: payment.groupName,
            recipientName: payment.memberName,
            amount: payment.remainingBalance,
            reminderDate: defaultDate,
          ),
        );
      }
    }

    // 3. Preserve completed reminders from resolved sources for history.
    for (final entry in bySourceKey.entries) {
      if (!seenKeys.contains(entry.key) && entry.value.isCompleted) {
        synced.add(entry.value);
      }
    }

    synced.sort((a, b) {
      if (a.isCompleted != b.isCompleted) {
        return a.isCompleted ? 1 : -1;
      }
      return a.reminderDate.compareTo(b.reminderDate);
    });
    return synced;
  }
}
