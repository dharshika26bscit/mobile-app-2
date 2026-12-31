import '../../core/errors/failures.dart';
import '../entities/expense_entry.dart';
import '../entities/expense_group.dart';
import '../entities/expense_request.dart';
import '../entities/group_member.dart';
import '../entities/payment_record.dart';

/// Enforces least-privilege authorization so users can only view or mutate
/// groups, expenses, requests, and payment records they are permitted to access.
class AccessControlService {
  const AccessControlService();

  bool _matchesUser(String candidate, String? userName, String? userEmail) {
    final normalized = candidate.trim().toLowerCase();
    if (normalized.isEmpty) return false;
    if (normalized == 'you') return true;
    if (userName != null &&
        userName.trim().isNotEmpty &&
        normalized == userName.trim().toLowerCase()) {
      return true;
    }
    if (userEmail != null &&
        userEmail.trim().isNotEmpty &&
        normalized == userEmail.trim().toLowerCase()) {
      return true;
    }
    return false;
  }

  /// Finds the signed-in user's [GroupMember] profile inside [group], if any.
  GroupMember? memberProfileFor(
    ExpenseGroup group, {
    String? userName,
    String? userEmail,
  }) {
    for (final profile in group.memberProfiles) {
      if (_matchesUser(profile.name, userName, userEmail) ||
          (profile.email != null &&
              _matchesUser(profile.email!, userName, userEmail))) {
        return profile;
      }
    }
    return null;
  }

  /// Whether the user belongs to [group] with active or pending membership.
  bool isMemberOfGroup(
    ExpenseGroup group, {
    String? userName,
    String? userEmail,
  }) {
    final profile = memberProfileFor(
      group,
      userName: userName,
      userEmail: userEmail,
    );
    if (profile != null) {
      return profile.status != ParticipationStatus.declined;
    }
    return group.members.any(
      (name) => _matchesUser(name, userName, userEmail),
    );
  }

  /// Whether the user can add/remove members or change roles in [group].
  bool canManageGroupMembers(
    ExpenseGroup group, {
    String? userName,
    String? userEmail,
  }) {
    final profile = memberProfileFor(
      group,
      userName: userName,
      userEmail: userEmail,
    );
    if (profile == null) return false;
    if (profile.status == ParticipationStatus.declined) return false;
    return profile.role == MemberRole.admin ||
        profile.role == MemberRole.coAdmin;
  }

  /// Whether the user is allowed to delete [group] (Admins only).
  bool canDeleteGroup(
    ExpenseGroup group, {
    String? userName,
    String? userEmail,
  }) {
    final profile = memberProfileFor(
      group,
      userName: userName,
      userEmail: userEmail,
    );
    return profile != null &&
        profile.status == ParticipationStatus.active &&
        profile.role == MemberRole.admin;
  }

  /// Returns only groups the user is authorized to view.
  List<ExpenseGroup> filterAuthorizedGroups(
    List<ExpenseGroup> groups, {
    String? userName,
    String? userEmail,
  }) {
    return groups
        .where(
          (group) => isMemberOfGroup(
            group,
            userName: userName,
            userEmail: userEmail,
          ),
        )
        .toList();
  }

  /// Whether the user can view [expense].
  bool canViewExpense(
    ExpenseEntry expense, {
    required List<ExpenseGroup> authorizedGroups,
    String? userName,
    String? userEmail,
  }) {
    if (_matchesUser(expense.payerName, userName, userEmail)) return true;
    if (expense.shares.any(
      (share) => _matchesUser(share.memberName, userName, userEmail),
    )) {
      return true;
    }
    return authorizedGroups.any(
      (group) =>
          (expense.groupId != null && group.id == expense.groupId) ||
          group.name.toLowerCase() == expense.groupName.toLowerCase(),
    );
  }

  /// Whether the user can delete [expense] (payer or group admin).
  bool canDeleteExpense(
    ExpenseEntry expense, {
    required List<ExpenseGroup> authorizedGroups,
    String? userName,
    String? userEmail,
  }) {
    if (_matchesUser(expense.payerName, userName, userEmail)) return true;
    for (final group in authorizedGroups) {
      final matchesGroup =
          (expense.groupId != null && group.id == expense.groupId) ||
              group.name.toLowerCase() == expense.groupName.toLowerCase();
      if (matchesGroup &&
          canDeleteGroup(group, userName: userName, userEmail: userEmail)) {
        return true;
      }
    }
    return false;
  }

  /// Whether the user can approve or reject [request].
  bool canRespondToRequest(
    ExpenseRequest request, {
    String? userName,
    String? userEmail,
  }) {
    return _matchesUser(request.recipientName, userName, userEmail) ||
        _matchesUser(request.senderName, userName, userEmail);
  }

  /// Whether the user can view [record].
  bool canViewPayment(
    PaymentRecord record, {
    required List<ExpenseGroup> authorizedGroups,
    String? userName,
    String? userEmail,
  }) {
    if (_matchesUser(record.memberName, userName, userEmail)) return true;
    return authorizedGroups.any(
      (group) =>
          group.id == record.groupId ||
          group.name.toLowerCase() == record.groupName.toLowerCase(),
    );
  }

  /// Throws [AuthorizationFailure] when [allowed] is `false`.
  void requirePermission({
    required bool allowed,
    String message = 'You are not authorized to perform this action.',
  }) {
    if (!allowed) {
      throw AuthorizationFailure(message);
    }
  }
}
