import '../entities/expense_entry.dart';
import '../entities/expense_group.dart';
import '../entities/expense_request.dart';
import '../entities/payment_record.dart';
import '../entities/sync_event.dart';

/// Real-time synchronization contract keeping group members up to date whenever
/// expenses, groups, requests, or payments change.
abstract class RealtimeSyncRepository {
  SyncStatus get currentStatus;

  DateTime? get lastSyncedAt;

  List<SyncEvent> get recentEvents;

  Stream<SyncStatus> get statusStream;

  Stream<SyncEvent> get eventStream;

  Stream<List<ExpenseGroup>> watchGroups(String uid);

  Stream<List<ExpenseEntry>> watchExpenses(String uid);

  Stream<List<ExpenseRequest>> watchRequests(String uid);

  Stream<List<PaymentRecord>> watchPayments(String uid);

  Future<void> publishEvent(
    SyncEvent event, {
    String? ownerUid,
    List<String>? memberUids,
  });

  Future<void> dispose();
}
