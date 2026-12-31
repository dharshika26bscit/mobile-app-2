import '../entities/payment_record.dart';

/// Aggregated payment tracking totals for display in dashboards and headers.
class PaymentTrackingSummary {
  const PaymentTrackingSummary({
    required this.totalDue,
    required this.totalContributions,
    required this.remainingBalance,
    required this.paidMembers,
    required this.unpaidMembers,
  });

  final double totalDue;
  final double totalContributions;
  final double remainingBalance;
  final List<PaymentRecord> paidMembers;
  final List<PaymentRecord> unpaidMembers;

  int get paidCount => paidMembers.length;
  int get unpaidCount => unpaidMembers.length;
  int get totalCount => paidCount + unpaidCount;

  double get completionFraction =>
      totalDue <= 0 ? 0.0 : (totalContributions / totalDue).clamp(0.0, 1.0);
}

/// Computes who has paid, who has not paid, total contributions,
/// and remaining balances from a list of [PaymentRecord] items.
class BuildPaymentSummary {
  const BuildPaymentSummary();

  PaymentTrackingSummary call(List<PaymentRecord> records) {
    var totalDue = 0.0;
    var totalContributions = 0.0;
    var remainingBalance = 0.0;
    final paidMembers = <PaymentRecord>[];
    final unpaidMembers = <PaymentRecord>[];

    for (final record in records) {
      totalDue += record.amountDue;
      if (record.isPaid) {
        totalContributions += record.amountDue;
        paidMembers.add(record);
      } else {
        totalContributions += record.amountPaid.clamp(0.0, record.amountDue);
        remainingBalance += record.remainingBalance;
        unpaidMembers.add(record);
      }
    }

    return PaymentTrackingSummary(
      totalDue: totalDue,
      totalContributions: totalContributions,
      remainingBalance: remainingBalance,
      paidMembers: List.unmodifiable(paidMembers),
      unpaidMembers: List.unmodifiable(unpaidMembers),
    );
  }
}
