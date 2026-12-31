import 'package:cloud_firestore/cloud_firestore.dart';

import '../../domain/entities/expense_entry.dart';
import '../../domain/entities/expense_group.dart';
import '../../domain/entities/expense_request.dart';
import '../../domain/entities/payment_record.dart';
import '../../domain/entities/user_profile.dart';
import '../models/expense_entry_model.dart';
import '../models/expense_group_model.dart';
import '../models/expense_request_model.dart';
import '../models/payment_record_model.dart';
import 'firestore_collections.dart';

/// Cloud Firestore sync service storing users, groups, expenses, requests, and
/// payment records securely scoped to the authenticated user UID.
class FirestoreSyncService {
  FirestoreSyncService({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _firestore;

  // --- Users ---
  static Map<String, dynamic> buildUserPayload({
    required String uid,
    required UserProfile profile,
  }) {
    return {
      'uid': uid,
      'name': profile.name.trim(),
      'email': profile.email.trim(),
      'phoneNumber': profile.phoneNumber.trim(),
      'avatarStyle': profile.avatarStyle.id,
      if (profile.hasPhotoUrl) 'photoUrl': profile.photoUrl!.trim(),
      FirestoreCollections.ownerUidField: uid,
      FirestoreCollections.updatedAtField: DateTime.now().toIso8601String(),
    };
  }

  Future<void> saveUserProfile({
    required String uid,
    required UserProfile profile,
  }) {
    return _firestore
        .collection(FirestoreCollections.users)
        .doc(uid)
        .set(
          buildUserPayload(uid: uid, profile: profile),
          SetOptions(merge: true),
        );
  }

  Future<UserProfile?> fetchUserProfile(String uid) async {
    final doc = await _firestore
        .collection(FirestoreCollections.users)
        .doc(uid)
        .get();
    final data = doc.data();
    if (data == null) return null;
    return UserProfile(
      name: data['name']?.toString() ?? '',
      email: data['email']?.toString() ?? '',
      phoneNumber: data['phoneNumber']?.toString() ?? '',
      avatarStyle: AvatarStyle.fromId(data['avatarStyle']?.toString()),
      photoUrl: data['photoUrl']?.toString(),
    );
  }

  // --- Groups ---
  static Map<String, dynamic> buildGroupPayload({
    required String uid,
    required ExpenseGroup group,
    List<String>? memberUids,
  }) {
    final json = ExpenseGroupModel.fromEntity(group).toJson();
    json[FirestoreCollections.ownerUidField] = uid;
    json[FirestoreCollections.memberUidsField] = {
      uid,
      ...?memberUids,
    }.toList();
    json[FirestoreCollections.updatedAtField] =
        DateTime.now().toIso8601String();
    return json;
  }

  Future<void> saveGroup({
    required String uid,
    required ExpenseGroup group,
    List<String>? memberUids,
  }) {
    return _firestore
        .collection(FirestoreCollections.groups)
        .doc(group.id)
        .set(
          buildGroupPayload(uid: uid, group: group, memberUids: memberUids),
          SetOptions(merge: true),
        );
  }

  Future<List<ExpenseGroup>> fetchGroups(String uid) async {
    final snapshot = await _firestore
        .collection(FirestoreCollections.groups)
        .where(FirestoreCollections.memberUidsField, arrayContains: uid)
        .get();
    return snapshot.docs
        .map((doc) => ExpenseGroupModel.fromJson(doc.data()).toEntity())
        .toList();
  }

  // --- Expenses ---
  static Map<String, dynamic> buildExpensePayload({
    required String uid,
    required ExpenseEntry entry,
  }) {
    final json = ExpenseEntryModel.fromEntity(entry).toJson();
    json[FirestoreCollections.ownerUidField] = uid;
    json[FirestoreCollections.updatedAtField] =
        DateTime.now().toIso8601String();
    return json;
  }

  Future<void> saveExpense({
    required String uid,
    required ExpenseEntry entry,
  }) {
    return _firestore
        .collection(FirestoreCollections.expenses)
        .doc(entry.id)
        .set(
          buildExpensePayload(uid: uid, entry: entry),
          SetOptions(merge: true),
        );
  }

  Future<void> deleteExpense(String expenseId) {
    return _firestore
        .collection(FirestoreCollections.expenses)
        .doc(expenseId)
        .delete();
  }

  Future<List<ExpenseEntry>> fetchExpenses(String uid) async {
    final snapshot = await _firestore
        .collection(FirestoreCollections.expenses)
        .where(FirestoreCollections.ownerUidField, isEqualTo: uid)
        .get();
    return snapshot.docs
        .map((doc) => ExpenseEntryModel.fromJson(doc.data()).toEntity())
        .toList();
  }

  // --- Expense Requests ---
  static Map<String, dynamic> buildRequestPayload({
    required String uid,
    required ExpenseRequest request,
  }) {
    final json = ExpenseRequestModel.fromEntity(request).toJson();
    json[FirestoreCollections.ownerUidField] = uid;
    json[FirestoreCollections.updatedAtField] =
        DateTime.now().toIso8601String();
    return json;
  }

  Future<void> saveRequest({
    required String uid,
    required ExpenseRequest request,
  }) {
    return _firestore
        .collection(FirestoreCollections.expenseRequests)
        .doc(request.id)
        .set(
          buildRequestPayload(uid: uid, request: request),
          SetOptions(merge: true),
        );
  }

  Future<void> deleteRequest(String requestId) {
    return _firestore
        .collection(FirestoreCollections.expenseRequests)
        .doc(requestId)
        .delete();
  }

  Future<List<ExpenseRequest>> fetchRequests(String uid) async {
    final snapshot = await _firestore
        .collection(FirestoreCollections.expenseRequests)
        .where(FirestoreCollections.ownerUidField, isEqualTo: uid)
        .get();
    return snapshot.docs
        .map((doc) => ExpenseRequestModel.fromJson(doc.data()).toEntity())
        .toList();
  }

  // --- Payment Records ---
  static Map<String, dynamic> buildPaymentPayload({
    required String uid,
    required PaymentRecord record,
  }) {
    final json = PaymentRecordModel.fromEntity(record).toJson();
    json[FirestoreCollections.ownerUidField] = uid;
    json[FirestoreCollections.updatedAtField] =
        DateTime.now().toIso8601String();
    return json;
  }

  Future<void> savePayment({
    required String uid,
    required PaymentRecord record,
  }) {
    return _firestore
        .collection(FirestoreCollections.payments)
        .doc(record.id)
        .set(
          buildPaymentPayload(uid: uid, record: record),
          SetOptions(merge: true),
        );
  }

  Future<List<PaymentRecord>> fetchPayments(String uid) async {
    final snapshot = await _firestore
        .collection(FirestoreCollections.payments)
        .where(FirestoreCollections.ownerUidField, isEqualTo: uid)
        .get();
    return snapshot.docs
        .map((doc) => PaymentRecordModel.fromJson(doc.data()).toEntity())
        .toList();
  }
}
