import 'dart:convert';

import '../../core/constants/app_constants.dart';
import '../../domain/entities/payment_record.dart';
import '../../domain/repositories/payment_repository.dart';
import '../datasources/local_storage_service.dart';
import '../models/payment_record_model.dart';

/// Offline-first [PaymentRepository] backed by [LocalStorageService].
class LocalPaymentRepository implements PaymentRepository {
  LocalPaymentRepository(this._storage);

  final LocalStorageService? _storage;

  /// Seeded member payment records reflecting Splitra's showcase groups.
  static List<PaymentRecord> seedPayments() {
    final now = DateTime.now();
    return [
      PaymentRecord(
        id: 'PAY-GOA01',
        groupId: 'GRP-GOA201',
        groupName: 'Goa Weekend',
        memberName: 'You',
        amountDue: 1450.00,
        amountPaid: 1450.00,
        status: PaymentStatus.paid,
        paidAt: now.subtract(const Duration(days: 1)),
        paymentMethod: 'Card',
        note: 'Villa advance paid',
      ),
      PaymentRecord(
        id: 'PAY-GOA02',
        groupId: 'GRP-GOA201',
        groupName: 'Goa Weekend',
        memberName: 'Ananya',
        amountDue: 720.00,
        amountPaid: 0.00,
        status: PaymentStatus.unpaid,
        note: 'Pending villa booking share',
      ),
      PaymentRecord(
        id: 'PAY-GOA03',
        groupId: 'GRP-GOA201',
        groupName: 'Goa Weekend',
        memberName: 'Rohan',
        amountDue: 720.00,
        amountPaid: 720.00,
        status: PaymentStatus.paid,
        paidAt: now.subtract(const Duration(hours: 10)),
        paymentMethod: 'UPI',
        note: 'Transferred via GPay',
      ),
      PaymentRecord(
        id: 'PAY-FLT01',
        groupId: 'GRP-FLT302',
        groupName: 'Flat 3B Expenses',
        memberName: 'Vikram',
        amountDue: 480.00,
        amountPaid: 200.00,
        status: PaymentStatus.unpaid,
        note: 'Partial payment received',
      ),
      PaymentRecord(
        id: 'PAY-DIN01',
        groupId: 'GRP-DIN403',
        groupName: 'Friday Dinners',
        memberName: 'Diya',
        amountDue: 520.00,
        amountPaid: 520.00,
        status: PaymentStatus.paid,
        paidAt: now.subtract(const Duration(days: 2)),
        paymentMethod: 'UPI',
        note: 'Dinner split settled',
      ),
      PaymentRecord(
        id: 'PAY-DIN02',
        groupId: 'GRP-DIN403',
        groupName: 'Friday Dinners',
        memberName: 'Arjun',
        amountDue: 510.00,
        amountPaid: 0.00,
        status: PaymentStatus.unpaid,
        note: 'Awaiting settlement',
      ),
    ];
  }

  @override
  List<PaymentRecord> loadPayments() {
    final raw = _storage?.readString(AppConstants.paymentsStorageKey);
    if (raw == null || raw.trim().isEmpty) {
      return seedPayments();
    }

    try {
      final decoded = jsonDecode(raw);
      if (decoded is! List) return seedPayments();
      return decoded
          .whereType<Map<String, dynamic>>()
          .map((item) => PaymentRecordModel.fromJson(item).toEntity())
          .toList();
    } on FormatException {
      return seedPayments();
    }
  }

  @override
  Future<void> savePayments(List<PaymentRecord> records) async {
    final storage = _storage;
    if (storage == null) return;
    final payload = records
        .map((record) => PaymentRecordModel.fromEntity(record).toJson())
        .toList();
    await storage.writeString(
      AppConstants.paymentsStorageKey,
      jsonEncode(payload),
    );
  }
}
