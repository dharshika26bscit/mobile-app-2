import 'dart:convert';

import '../../core/constants/app_constants.dart';
import '../../domain/entities/expense_entry.dart';
import '../../domain/repositories/expense_repository.dart';
import '../datasources/local_storage_service.dart';
import '../models/expense_entry_model.dart';

/// Offline-first [ExpenseRepository] backed by [LocalStorageService].
class LocalExpenseRepository implements ExpenseRepository {
  LocalExpenseRepository(this._storage);

  final LocalStorageService? _storage;

  /// Initial showcase expenses matching Splitra's seeded groups.
  static List<ExpenseEntry> seedExpenses() {
    final now = DateTime.now();
    return [
      ExpenseEntry(
        id: 'EXP-GOA101',
        title: 'Beachfront Villa Stay',
        amount: 1450.00,
        category: ExpenseCategory.travel,
        date: now,
        description: 'Advance booking for 2 nights near Baga beach.',
        payerName: 'You',
        paymentMode: PaymentMode.card,
        groupId: 'GRP-GOA201',
        groupName: 'Goa Weekend',
        createdAt: now,
      ),
      ExpenseEntry(
        id: 'EXP-FLT102',
        title: 'Wi-Fi & Electricity',
        amount: 640.00,
        category: ExpenseCategory.utilities,
        date: now.subtract(const Duration(days: 1)),
        description: 'Monthly fiber broadband and EB bill.',
        payerName: 'Ananya',
        paymentMode: PaymentMode.upi,
        groupId: 'GRP-FLT302',
        groupName: 'Flat 3B Expenses',
        createdAt: now.subtract(const Duration(days: 1)),
      ),
      ExpenseEntry(
        id: 'EXP-DIN103',
        title: 'Settled with Rohan',
        amount: 520.00,
        category: ExpenseCategory.settlement,
        date: now.subtract(const Duration(days: 2)),
        description: 'UPI settlement for Friday dinner split.',
        payerName: 'Rohan',
        paymentMode: PaymentMode.upi,
        groupId: 'GRP-DIN403',
        groupName: 'Friday Dinners',
        createdAt: now.subtract(const Duration(days: 2)),
      ),
      ExpenseEntry(
        id: 'EXP-DIN104',
        title: 'Wood-fired Pizza Night',
        amount: 1030.00,
        category: ExpenseCategory.food,
        date: now.subtract(const Duration(days: 9)),
        description: 'Shared dinner with starters and mocktails.',
        payerName: 'You',
        paymentMode: PaymentMode.card,
        groupId: 'GRP-DIN403',
        groupName: 'Friday Dinners',
        createdAt: now.subtract(const Duration(days: 9)),
      ),
      ExpenseEntry(
        id: 'EXP-COF105',
        title: 'Artisan Coffee Beans',
        amount: 480.00,
        category: ExpenseCategory.settlement,
        date: now.subtract(const Duration(days: 12)),
        description: 'Monthly pantry bean refill settled evenly.',
        payerName: 'Meera',
        paymentMode: PaymentMode.cash,
        groupId: 'GRP-COF504',
        groupName: 'Office Coffee Club',
        createdAt: now.subtract(const Duration(days: 12)),
      ),
    ];
  }

  @override
  List<ExpenseEntry> loadExpenses() {
    final raw = _storage?.readString(AppConstants.expensesStorageKey);
    if (raw == null || raw.trim().isEmpty) {
      return seedExpenses();
    }

    try {
      final decoded = jsonDecode(raw);
      if (decoded is! List) return seedExpenses();
      return decoded
          .whereType<Map<String, dynamic>>()
          .map((item) => ExpenseEntryModel.fromJson(item).toEntity())
          .toList();
    } on FormatException {
      return seedExpenses();
    }
  }

  @override
  Future<void> saveExpenses(List<ExpenseEntry> expenses) async {
    final storage = _storage;
    if (storage == null) return;
    final payload = expenses
        .map((entry) => ExpenseEntryModel.fromEntity(entry).toJson())
        .toList();
    await storage.writeString(
      AppConstants.expensesStorageKey,
      jsonEncode(payload),
    );
  }
}
