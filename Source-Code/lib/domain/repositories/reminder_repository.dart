import '../entities/payment_reminder.dart';

/// Contract for loading and persisting Splitra automatic reminders.
abstract interface class ReminderRepository {
  List<PaymentReminder> loadReminders();

  Future<void> saveReminders(List<PaymentReminder> reminders);
}
