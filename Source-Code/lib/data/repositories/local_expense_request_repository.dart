import 'dart:convert';

import '../../core/constants/app_constants.dart';
import '../../domain/entities/expense_request.dart';
import '../../domain/repositories/expense_request_repository.dart';
import '../datasources/local_storage_service.dart';
import '../models/expense_request_model.dart';

/// Offline-first [ExpenseRequestRepository] backed by [LocalStorageService].
class LocalExpenseRequestRepository implements ExpenseRequestRepository {
  LocalExpenseRequestRepository(this._storage);

  final LocalStorageService? _storage;

  /// Seeded shared expense requests aligned with Splitra's showcase groups.
  static List<ExpenseRequest> seedRequests() {
    final now = DateTime.now();
    return [
      ExpenseRequest(
        id: 'REQ-GOA301',
        groupId: 'GRP-GOA201',
        groupName: 'Goa Weekend',
        senderName: 'You',
        recipientName: 'Ananya',
        amount: 720.00,
        reason: 'Beachfront villa booking deposit',
        dueDate: now.add(const Duration(days: 2)),
        status: ExpenseRequestStatus.pending,
        createdAt: now.subtract(const Duration(hours: 6)),
      ),
      ExpenseRequest(
        id: 'REQ-FLT302',
        groupId: 'GRP-FLT302',
        groupName: 'Flat 3B Expenses',
        senderName: 'You',
        recipientName: 'Vikram',
        amount: 480.00,
        reason: 'Monthly fiber Wi-Fi share',
        dueDate: now.subtract(const Duration(days: 1)),
        status: ExpenseRequestStatus.pending,
        createdAt: now.subtract(const Duration(days: 4)),
      ),
      ExpenseRequest(
        id: 'REQ-DIN303',
        groupId: 'GRP-DIN403',
        groupName: 'Friday Dinners',
        senderName: 'You',
        recipientName: 'Diya',
        amount: 440.00,
        reason: 'Wood-fired pizza night split',
        dueDate: now.add(const Duration(days: 4)),
        status: ExpenseRequestStatus.accepted,
        createdAt: now.subtract(const Duration(days: 2)),
      ),
      ExpenseRequest(
        id: 'REQ-COF304',
        groupId: 'GRP-COF504',
        groupName: 'Office Coffee Club',
        senderName: 'You',
        recipientName: 'Karthik',
        amount: 240.00,
        reason: 'Artisan coffee beans refill',
        dueDate: now.subtract(const Duration(days: 5)),
        status: ExpenseRequestStatus.paid,
        createdAt: now.subtract(const Duration(days: 8)),
      ),
    ];
  }

  @override
  List<ExpenseRequest> loadRequests() {
    final raw = _storage?.readString(AppConstants.requestsStorageKey);
    if (raw == null || raw.trim().isEmpty) {
      return seedRequests();
    }

    try {
      final decoded = jsonDecode(raw);
      if (decoded is! List) return seedRequests();
      return decoded
          .whereType<Map<String, dynamic>>()
          .map((item) => ExpenseRequestModel.fromJson(item).toEntity())
          .toList();
    } on FormatException {
      return seedRequests();
    }
  }

  @override
  Future<void> saveRequests(List<ExpenseRequest> requests) async {
    final storage = _storage;
    if (storage == null) return;
    final payload = requests
        .map((request) => ExpenseRequestModel.fromEntity(request).toJson())
        .toList();
    await storage.writeString(
      AppConstants.requestsStorageKey,
      jsonEncode(payload),
    );
  }
}
