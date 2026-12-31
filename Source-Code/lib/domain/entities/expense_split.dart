/// Supported strategies for splitting an expense among group members.
enum SplitMethod { equal, custom, percentage }

/// Represents one member's calculated share of a shared expense.
class MemberSplitShare {
  const MemberSplitShare({
    required this.memberName,
    required this.amount,
    required this.percentage,
  });

  final String memberName;
  final double amount;
  final double percentage;
}
