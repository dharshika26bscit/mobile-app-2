import 'package:flutter_test/flutter_test.dart';
import 'package:splitra/core/errors/failures.dart';
import 'package:splitra/core/utils/validators.dart';
import 'package:splitra/domain/entities/auth_user.dart';
import 'package:splitra/domain/entities/expense_entry.dart';
import 'package:splitra/domain/entities/expense_group.dart';
import 'package:splitra/domain/entities/expense_request.dart';
import 'package:splitra/domain/entities/group_member.dart';
import 'package:splitra/domain/entities/payment_record.dart';
import 'package:splitra/domain/usecases/access_control_service.dart';

void main() {
  group('Validators security hardening', () {
    test('sanitizes control characters and enforces max length', () {
      expect(
        Validators.sanitizeText('  Goa\x00\x07 Trip  ', maxLength: 20),
        'Goa Trip',
      );
      expect(
        Validators.sanitizeText('abcdefghij', maxLength: 5),
        'abcde',
      );
    });

    test('validates amounts, group names, titles, and safe URLs', () {
      expect(Validators.validateAmount('1250.50'), isNull);
      expect(Validators.validateAmount('0'), isNotNull);
      expect(Validators.validateAmount('-50'), isNotNull);
      expect(Validators.validateAmount('999999999'), isNotNull);
      expect(Validators.validateAmount('abc'), isNotNull);

      expect(Validators.validateGroupName('Goa Trip'), isNull);
      expect(Validators.validateGroupName('A'), isNotNull);
      expect(Validators.validateGroupName('x' * 65), isNotNull);

      expect(Validators.validateTitle('Dinner bill'), isNull);
      expect(Validators.validateTitle(''), isNotNull);

      expect(Validators.validateSafeUrl(''), isNull);
      expect(Validators.validateSafeUrl('https://splitra.app/a.png'), isNull);
      expect(Validators.validateSafeUrl('javascript:alert(1)'), isNotNull);
      expect(Validators.validateSafeUrl('data:text/html,hi'), isNotNull);
    });
  });

  group('ErrorMapper', () {
    test('maps internal errors to safe user-facing messages', () {
      expect(
        ErrorMapper.toUserMessage(
          const AuthorizationFailure('Access denied.'),
        ),
        'Access denied.',
      );
      expect(
        ErrorMapper.toUserMessage(const AuthException('Wrong password.')),
        'Wrong password.',
      );
      expect(
        ErrorMapper.toUserMessage(Exception('cloud_firestore/permission-denied')),
        'You do not have permission to access this resource.',
      );
      expect(
        ErrorMapper.toUserMessage(Exception('SocketException: offline')),
        'Network unavailable. Please check your connection and try again.',
      );
      expect(
        ErrorMapper.toUserMessage(Exception('internal stack trace dump')),
        'Something went wrong. Please try again safely.',
      );
    });
  });

  group('AccessControlService', () {
    const acl = AccessControlService();
    final now = DateTime(2026, 12, 31);

    final ownGroup = ExpenseGroup(
      id: 'GRP-OWN',
      name: 'Goa Trip',
      description: 'Friends trip',
      members: const ['Dharshika R', 'Rohan'],
      memberProfiles: [
        GroupMember(
          id: 'm1',
          name: 'Dharshika R',
          email: 'dharshika@splitra.app',
          role: MemberRole.admin,
          status: ParticipationStatus.active,
          inviteMethod: MemberInviteMethod.manual,
          joinedAt: now,
        ),
        GroupMember(
          id: 'm2',
          name: 'Rohan',
          role: MemberRole.member,
          status: ParticipationStatus.active,
          inviteMethod: MemberInviteMethod.manual,
          joinedAt: now,
        ),
      ],
      category: ExpenseGroupCategory.trips,
      createdAt: now,
      balance: 0,
      lastActivityLabel: 'Today',
    );

    final privateGroup = ExpenseGroup(
      id: 'GRP-OTHER',
      name: 'Secret Team',
      description: 'Unauthorized group',
      members: const ['Alex', 'Sam'],
      memberProfiles: [
        GroupMember(
          id: 'm3',
          name: 'Alex',
          role: MemberRole.admin,
          status: ParticipationStatus.active,
          inviteMethod: MemberInviteMethod.manual,
          joinedAt: now,
        ),
      ],
      category: ExpenseGroupCategory.other,
      createdAt: now,
      balance: 0,
      lastActivityLabel: 'Today',
    );

    test('filters out unauthorized groups and enforces role permissions', () {
      final authorized = acl.filterAuthorizedGroups(
        [ownGroup, privateGroup],
        userName: 'Dharshika R',
        userEmail: 'dharshika@splitra.app',
      );
      expect(authorized.map((g) => g.id).toList(), ['GRP-OWN']);

      expect(
        acl.canManageGroupMembers(ownGroup, userName: 'Dharshika R'),
        isTrue,
      );
      expect(acl.canDeleteGroup(ownGroup, userName: 'Dharshika R'), isTrue);
      expect(acl.canManageGroupMembers(ownGroup, userName: 'Rohan'), isFalse);
      expect(acl.canDeleteGroup(ownGroup, userName: 'Rohan'), isFalse);
      expect(acl.isMemberOfGroup(privateGroup, userName: 'Dharshika R'), isFalse);

      expect(
        () => acl.requirePermission(allowed: false, message: 'Blocked'),
        throwsA(isA<AuthorizationFailure>()),
      );
    });

    test('restricts viewing and deleting expenses, requests, and payments', () {
      final authorized = [ownGroup];

      final allowedExpense = ExpenseEntry(
        id: 'EXP-1',
        title: 'Hotel',
        amount: 2000,
        category: ExpenseCategory.travel,
        date: now,
        description: '',
        payerName: 'Rohan',
        paymentMode: PaymentMode.upi,
        groupId: 'GRP-OWN',
        groupName: 'Goa Trip',
        createdAt: now,
      );
      final deniedExpense = ExpenseEntry(
        id: 'EXP-2',
        title: 'Private Flight',
        amount: 9000,
        category: ExpenseCategory.travel,
        date: now,
        description: '',
        payerName: 'Alex',
        paymentMode: PaymentMode.card,
        groupId: 'GRP-OTHER',
        groupName: 'Secret Team',
        createdAt: now,
      );

      expect(
        acl.canViewExpense(
          allowedExpense,
          authorizedGroups: authorized,
          userName: 'Dharshika R',
        ),
        isTrue,
      );
      expect(
        acl.canViewExpense(
          deniedExpense,
          authorizedGroups: authorized,
          userName: 'Dharshika R',
        ),
        isFalse,
      );
      // Group admin can delete group expense even if paid by another member.
      expect(
        acl.canDeleteExpense(
          allowedExpense,
          authorizedGroups: authorized,
          userName: 'Dharshika R',
        ),
        isTrue,
      );
      // Non-member cannot delete unauthorized expense.
      expect(
        acl.canDeleteExpense(
          deniedExpense,
          authorizedGroups: authorized,
          userName: 'Dharshika R',
        ),
        isFalse,
      );

      final deniedRequest = ExpenseRequest(
        id: 'REQ-9',
        groupId: 'GRP-OTHER',
        groupName: 'Secret Team',
        senderName: 'Alex',
        recipientName: 'Sam',
        amount: 500,
        reason: 'Lunch',
        dueDate: now,
        status: ExpenseRequestStatus.pending,
        createdAt: now,
      );
      expect(
        acl.canRespondToRequest(deniedRequest, userName: 'Dharshika R'),
        isFalse,
      );

      const deniedPayment = PaymentRecord(
        id: 'PAY-9',
        groupId: 'GRP-OTHER',
        groupName: 'Secret Team',
        memberName: 'Alex',
        amountDue: 1000,
        amountPaid: 0,
        status: PaymentStatus.unpaid,
      );
      expect(
        acl.canViewPayment(
          deniedPayment,
          authorizedGroups: authorized,
          userName: 'Dharshika R',
        ),
        isFalse,
      );
    });
  });
}
