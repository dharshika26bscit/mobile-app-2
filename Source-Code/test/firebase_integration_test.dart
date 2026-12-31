import 'package:flutter_test/flutter_test.dart';
import 'package:splitra/core/config/firebase_bootstrap.dart';
import 'package:splitra/data/repositories/firebase_auth_repository.dart';
import 'package:splitra/data/repositories/firestore_collections.dart';
import 'package:splitra/data/repositories/firestore_sync_service.dart';
import 'package:splitra/domain/entities/expense_entry.dart';
import 'package:splitra/domain/entities/expense_group.dart';
import 'package:splitra/domain/entities/expense_request.dart';
import 'package:splitra/domain/entities/payment_record.dart';
import 'package:splitra/domain/entities/user_profile.dart';
import 'package:splitra/firebase_options.dart';

void main() {
  group('Firebase bootstrap & options', () {
    test('detects placeholder firebase_options and stays in local fallback mode',
        () async {
      expect(DefaultFirebaseOptions.isConfigured, isFalse);

      final status = await FirebaseBootstrap.initialize();
      expect(status.isConfigured, isFalse);
      expect(status.isInitialized, isFalse);
      expect(status.isReadyForCloud, isFalse);
      expect(status.shortLabel, 'Firebase ready · Local mode');
    });
  });

  group('LocalAuthFallbackRepository', () {
    test('handles register, sign in, and sign out cleanly', () async {
      final auth = LocalAuthFallbackRepository();
      expect(auth.isCloudEnabled, isFalse);
      expect(auth.currentUser, isNull);

      final registered = await auth.register(
        name: 'Dharshika R',
        email: 'dharshika@splitra.app',
        password: 'Password1',
      );
      expect(registered.name, 'Dharshika R');
      expect(registered.email, 'dharshika@splitra.app');
      expect(registered.isCloudBacked, isFalse);
      expect(auth.currentUser?.uid, registered.uid);

      await auth.signOut();
      expect(auth.currentUser, isNull);

      final signedIn = await auth.signIn(
        email: 'ananya@splitra.app',
        password: 'Password1',
      );
      expect(signedIn.name, 'Ananya');
      expect(signedIn.email, 'ananya@splitra.app');
    });
  });

  group('Firestore collections & security metadata payloads', () {
    test('defines all required collections', () {
      expect(FirestoreCollections.users, 'users');
      expect(FirestoreCollections.groups, 'groups');
      expect(FirestoreCollections.expenses, 'expenses');
      expect(FirestoreCollections.expenseRequests, 'expense_requests');
      expect(FirestoreCollections.payments, 'payments');
    });

    test('stamps ownerUid and memberUids required by firestore.rules', () {
      const uid = 'user-123';
      final now = DateTime(2026, 12, 31, 15, 20);

      final userPayload = FirestoreSyncService.buildUserPayload(
        uid: uid,
        profile: const UserProfile(
          name: 'Dharshika R',
          email: 'dharshika@splitra.app',
          phoneNumber: '+91 98765 43210',
        ),
      );
      expect(userPayload['uid'], uid);
      expect(userPayload['ownerUid'], uid);
      expect(userPayload['name'], 'Dharshika R');

      final groupPayload = FirestoreSyncService.buildGroupPayload(
        uid: uid,
        memberUids: const ['user-456'],
        group: ExpenseGroup(
          id: 'GRP-100001',
          name: 'Goa Trip',
          description: 'Beach trip',
          members: const ['Dharshika R', 'Rohan'],
          category: ExpenseGroupCategory.trips,
          createdAt: now,
          balance: 1200,
          lastActivityLabel: 'Today',
        ),
      );
      expect(groupPayload['ownerUid'], uid);
      expect(groupPayload['memberUids'], containsAll([uid, 'user-456']));

      final expensePayload = FirestoreSyncService.buildExpensePayload(
        uid: uid,
        entry: ExpenseEntry(
          id: 'EXP-100001',
          title: 'Hotel booking',
          amount: 4500,
          category: ExpenseCategory.travel,
          date: now,
          description: 'Two nights stay',
          payerName: 'Dharshika R',
          paymentMode: PaymentMode.upi,
          groupId: 'GRP-100001',
          groupName: 'Goa Trip',
          createdAt: now,
        ),
      );
      expect(expensePayload['ownerUid'], uid);
      expect(expensePayload['amount'], 4500);

      final requestPayload = FirestoreSyncService.buildRequestPayload(
        uid: uid,
        request: ExpenseRequest(
          id: 'REQ-100001',
          groupId: 'GRP-100001',
          groupName: 'Goa Trip',
          senderName: 'Dharshika R',
          recipientName: 'Rohan',
          amount: 1500,
          reason: 'Hotel share',
          dueDate: now.add(const Duration(days: 3)),
          status: ExpenseRequestStatus.pending,
          createdAt: now,
        ),
      );
      expect(requestPayload['ownerUid'], uid);
      expect(requestPayload['status'], 'pending');

      final paymentPayload = FirestoreSyncService.buildPaymentPayload(
        uid: uid,
        record: PaymentRecord(
          id: 'PAY-100001',
          groupId: 'GRP-100001',
          groupName: 'Goa Trip',
          memberName: 'Rohan',
          amountDue: 1500,
          amountPaid: 1500,
          status: PaymentStatus.paid,
          paidAt: now,
          paymentMethod: 'UPI',
        ),
      );
      expect(paymentPayload['ownerUid'], uid);
      expect(paymentPayload['status'], 'paid');
    });
  });
}
