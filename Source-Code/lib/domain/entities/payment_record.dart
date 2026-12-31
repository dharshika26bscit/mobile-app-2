/// Settlement state for a group member's tracked contribution.
enum PaymentStatus { unpaid, paid }

/// Core domain entity tracking what a member owes, has paid, and still owes.
class PaymentRecord {
  const PaymentRecord({
    required this.id,
    required this.groupId,
    required this.groupName,
    required this.memberName,
    required this.amountDue,
    required this.amountPaid,
    required this.status,
    this.paidAt,
    this.paymentMethod,
    this.note = '',
  });

  final String id;
  final String groupId;
  final String groupName;
  final String memberName;
  final double amountDue;
  final double amountPaid;
  final PaymentStatus status;
  final DateTime? paidAt;
  final String? paymentMethod;
  final String note;

  bool get isPaid => status == PaymentStatus.paid;

  double get remainingBalance {
    if (isPaid) return 0.0;
    final diff = amountDue - amountPaid;
    return diff > 0 ? diff : 0.0;
  }

  double get progressFraction {
    if (amountDue <= 0) return isPaid ? 1.0 : 0.0;
    if (isPaid) return 1.0;
    return (amountPaid / amountDue).clamp(0.0, 1.0);
  }

  PaymentRecord copyWith({
    String? id,
    String? groupId,
    String? groupName,
    String? memberName,
    double? amountDue,
    double? amountPaid,
    PaymentStatus? status,
    DateTime? paidAt,
    String? paymentMethod,
    String? note,
    bool clearPaidAt = false,
  }) {
    return PaymentRecord(
      id: id ?? this.id,
      groupId: groupId ?? this.groupId,
      groupName: groupName ?? this.groupName,
      memberName: memberName ?? this.memberName,
      amountDue: amountDue ?? this.amountDue,
      amountPaid: amountPaid ?? this.amountPaid,
      status: status ?? this.status,
      paidAt: clearPaidAt ? null : (paidAt ?? this.paidAt),
      paymentMethod: clearPaidAt ? null : (paymentMethod ?? this.paymentMethod),
      note: note ?? this.note,
    );
  }
}
