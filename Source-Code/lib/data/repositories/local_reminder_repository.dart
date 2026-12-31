import 'dart:convert';

import '../../core/constants/app_constants.dart';
import '../../domain/entities/payment_reminder.dart';
import '../../domain/repositories/reminder_repository.dart';
import '../datasources/local_storage_service.dart';
import '../models/payment_reminder_model.dart';

/// Offline-first [ReminderRepository] backed by [LocalStorageService].
class LocalReminderRepository implements ReminderRepository {
  LocalReminderRepository(this._storage);

  final LocalStorageService? _storage;

  @override
  List<PaymentReminder> loadReminders() {
    final raw = _storage?.readString(AppConstants.remindersStorageKey);
    if (raw == null || raw.trim().isEmpty) {
      return const [];
    }

    try {
      final decoded = jsonDecode(raw);
      if (decoded is! List) return const [];
      return decoded
          .whereType<Map<String, dynamic>>()
          .map((item) => PaymentReminderModel.fromJson(item).toEntity())
          .toList();
    } on FormatException {
      return const [];
    }
  }

  @override
  Future<void> saveReminders(List<PaymentReminder> reminders) async {
    final storage = _storage;
    if (storage == null) return;
    final payload = reminders
        .map((r) => PaymentReminderModel.fromEntity(r).toJson())
        .toList();
    await storage.writeString(
      AppConstants.remindersStorageKey,
      jsonEncode(payload),
    );
  }
}
