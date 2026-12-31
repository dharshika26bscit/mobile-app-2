import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';

import '../../domain/entities/expense_entry.dart';
import '../../domain/entities/expense_group.dart';
import '../../domain/entities/expense_request.dart';
import '../../domain/entities/payment_record.dart';
import '../../domain/entities/sync_event.dart';
import '../../domain/repositories/realtime_sync_repository.dart';
import '../models/expense_entry_model.dart';
import '../models/expense_group_model.dart';
import '../models/expense_request_model.dart';
import '../models/payment_record_model.dart';
import 'firestore_collections.dart';

/// Cloud Firestore real-time implementation using `.snapshots()` streams so
/// group members see creates, approvals, rejections, and updates immediately.
class FirestoreRealtimeSyncService implements RealtimeSyncRepository {
  FirestoreRealtimeSyncService({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _firestore;
  final StreamController<SyncStatus> _statusController =
      StreamController<SyncStatus>.broadcast();
  final StreamController<SyncEvent> _eventController =
      StreamController<SyncEvent>.broadcast();

  SyncStatus _currentStatus = SyncStatus.syncing;
  DateTime? _lastSyncedAt;
  final List<SyncEvent> _recentEvents = [];
  StreamSubscription<QuerySnapshot<Map<String, dynamic>>>? _eventsSub;

  @override
  SyncStatus get currentStatus => _currentStatus;

  @override
  DateTime? get lastSyncedAt => _lastSyncedAt;

  @override
  List<SyncEvent> get recentEvents => List.unmodifiable(_recentEvents);

  @override
  Stream<SyncStatus> get statusStream => _statusController.stream;

  @override
  Stream<SyncEvent> get eventStream => _eventController.stream;

  void startListeningForEvents(String uid) {
    _eventsSub?.cancel();
    _emitStatus(SyncStatus.syncing);
    _eventsSub = _firestore
        .collection(FirestoreCollections.syncEvents)
        .where(FirestoreCollections.memberUidsField, arrayContains: uid)
        .orderBy('timestamp', descending: true)
        .limit(25)
        .snapshots()
        .listen(
      (snapshot) {
        _lastSyncedAt = DateTime.now();
        _emitStatus(SyncStatus.live);
        for (final change in snapshot.docChanges) {
          if (change.type != DocumentChangeType.added) continue;
          final data = change.doc.data();
          if (data == null) continue;
          final event = SyncEvent.fromJson(
            data,
            isRemote: data[FirestoreCollections.ownerUidField] != uid,
          );
          _recordEvent(event);
        }
      },
      onError: (_) => _emitStatus(SyncStatus.error),
    );
  }

  @override
  Stream<List<ExpenseGroup>> watchGroups(String uid) {
    return _firestore
        .collection(FirestoreCollections.groups)
        .where(FirestoreCollections.memberUidsField, arrayContains: uid)
        .snapshots()
        .map((snapshot) {
      _lastSyncedAt = DateTime.now();
      _emitStatus(SyncStatus.live);
      return snapshot.docs
          .map((doc) => ExpenseGroupModel.fromJson(doc.data()).toEntity())
          .toList();
    });
  }

  @override
  Stream<List<ExpenseEntry>> watchExpenses(String uid) {
    return _firestore
        .collection(FirestoreCollections.expenses)
        .where(FirestoreCollections.ownerUidField, isEqualTo: uid)
        .snapshots()
        .map((snapshot) {
      _lastSyncedAt = DateTime.now();
      _emitStatus(SyncStatus.live);
      return snapshot.docs
          .map((doc) => ExpenseEntryModel.fromJson(doc.data()).toEntity())
          .toList();
    });
  }

  @override
  Stream<List<ExpenseRequest>> watchRequests(String uid) {
    return _firestore
        .collection(FirestoreCollections.expenseRequests)
        .where(FirestoreCollections.ownerUidField, isEqualTo: uid)
        .snapshots()
        .map((snapshot) {
      _lastSyncedAt = DateTime.now();
      _emitStatus(SyncStatus.live);
      return snapshot.docs
          .map((doc) => ExpenseRequestModel.fromJson(doc.data()).toEntity())
          .toList();
    });
  }

  @override
  Stream<List<PaymentRecord>> watchPayments(String uid) {
    return _firestore
        .collection(FirestoreCollections.payments)
        .where(FirestoreCollections.ownerUidField, isEqualTo: uid)
        .snapshots()
        .map((snapshot) {
      _lastSyncedAt = DateTime.now();
      _emitStatus(SyncStatus.live);
      return snapshot.docs
          .map((doc) => PaymentRecordModel.fromJson(doc.data()).toEntity())
          .toList();
    });
  }

  @override
  Future<void> publishEvent(
    SyncEvent event, {
    String? ownerUid,
    List<String>? memberUids,
  }) async {
    _recordEvent(event);
    _lastSyncedAt = DateTime.now();
    if (ownerUid == null || ownerUid.isEmpty) return;

    final payload = event.toJson()
      ..[FirestoreCollections.ownerUidField] = ownerUid
      ..[FirestoreCollections.memberUidsField] = {
        ownerUid,
        ...?memberUids,
      }.toList()
      ..[FirestoreCollections.updatedAtField] =
          DateTime.now().toIso8601String();

    await _firestore
        .collection(FirestoreCollections.syncEvents)
        .doc(event.id)
        .set(payload);
    _emitStatus(SyncStatus.live);
  }

  void _recordEvent(SyncEvent event) {
    if (_recentEvents.any((e) => e.id == event.id)) return;
    _recentEvents.insert(0, event);
    if (_recentEvents.length > 30) {
      _recentEvents.removeLast();
    }
    if (!_eventController.isClosed) {
      _eventController.add(event);
    }
  }

  void _emitStatus(SyncStatus status) {
    _currentStatus = status;
    if (!_statusController.isClosed) {
      _statusController.add(status);
    }
  }

  @override
  Future<void> dispose() async {
    await _eventsSub?.cancel();
    await _statusController.close();
    await _eventController.close();
  }
}

/// Reactive in-memory broadcast implementation providing real-time updates
/// across all screens when Firebase cloud credentials are not configured yet.
class LocalRealtimeSyncService implements RealtimeSyncRepository {
  final StreamController<SyncStatus> _statusController =
      StreamController<SyncStatus>.broadcast();
  final StreamController<SyncEvent> _eventController =
      StreamController<SyncEvent>.broadcast();
  final StreamController<List<ExpenseGroup>> _groupsController =
      StreamController<List<ExpenseGroup>>.broadcast();
  final StreamController<List<ExpenseEntry>> _expensesController =
      StreamController<List<ExpenseEntry>>.broadcast();
  final StreamController<List<ExpenseRequest>> _requestsController =
      StreamController<List<ExpenseRequest>>.broadcast();
  final StreamController<List<PaymentRecord>> _paymentsController =
      StreamController<List<PaymentRecord>>.broadcast();

  SyncStatus _currentStatus = SyncStatus.localLive;
  DateTime? _lastSyncedAt = DateTime.now();
  final List<SyncEvent> _recentEvents = [];

  @override
  SyncStatus get currentStatus => _currentStatus;

  @override
  DateTime? get lastSyncedAt => _lastSyncedAt;

  @override
  List<SyncEvent> get recentEvents => List.unmodifiable(_recentEvents);

  @override
  Stream<SyncStatus> get statusStream => _statusController.stream;

  @override
  Stream<SyncEvent> get eventStream => _eventController.stream;

  @override
  Stream<List<ExpenseGroup>> watchGroups(String uid) => _groupsController.stream;

  @override
  Stream<List<ExpenseEntry>> watchExpenses(String uid) =>
      _expensesController.stream;

  @override
  Stream<List<ExpenseRequest>> watchRequests(String uid) =>
      _requestsController.stream;

  @override
  Stream<List<PaymentRecord>> watchPayments(String uid) =>
      _paymentsController.stream;

  /// Pushes a live group update snapshot to all active listeners.
  void emitGroups(List<ExpenseGroup> groups) {
    _markSynced();
    if (!_groupsController.isClosed) _groupsController.add(groups);
  }

  /// Pushes a live expense update snapshot to all active listeners.
  void emitExpenses(List<ExpenseEntry> expenses) {
    _markSynced();
    if (!_expensesController.isClosed) _expensesController.add(expenses);
  }

  /// Pushes a live request update snapshot to all active listeners.
  void emitRequests(List<ExpenseRequest> requests) {
    _markSynced();
    if (!_requestsController.isClosed) _requestsController.add(requests);
  }

  /// Pushes a live payment update snapshot to all active listeners.
  void emitPayments(List<PaymentRecord> payments) {
    _markSynced();
    if (!_paymentsController.isClosed) _paymentsController.add(payments);
  }

  @override
  Future<void> publishEvent(
    SyncEvent event, {
    String? ownerUid,
    List<String>? memberUids,
  }) async {
    _markSynced();
    if (!_recentEvents.any((e) => e.id == event.id)) {
      _recentEvents.insert(0, event);
      if (_recentEvents.length > 30) _recentEvents.removeLast();
    }
    if (!_eventController.isClosed) {
      _eventController.add(event);
    }
  }

  void _markSynced() {
    _lastSyncedAt = DateTime.now();
    _currentStatus = SyncStatus.localLive;
    if (!_statusController.isClosed) {
      _statusController.add(_currentStatus);
    }
  }

  @override
  Future<void> dispose() async {
    await _statusController.close();
    await _eventController.close();
    await _groupsController.close();
    await _expensesController.close();
    await _requestsController.close();
    await _paymentsController.close();
  }
}
