import '../entities/payment_record.dart';

/// Contract for loading and persisting member payment tracking records.
abstract interface class PaymentRepository {
  List<PaymentRecord> loadPayments();

  Future<void> savePayments(List<PaymentRecord> records);
}
