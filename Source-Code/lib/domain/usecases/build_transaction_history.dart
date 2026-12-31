import '../entities/expense_entry.dart';
import '../entities/payment_record.dart';
import '../entities/transaction_item.dart';

/// Merges saved expenses and payment records into a searchable, filterable,
/// chronologically sorted transaction ledger.
class BuildTransactionHistory {
  const BuildTransactionHistory();

  static String _categoryLabel(ExpenseCategory category) => switch (category) {
        ExpenseCategory.food => 'Food',
        ExpenseCategory.travel => 'Travel',
        ExpenseCategory.home => 'Home',
        ExpenseCategory.utilities => 'Utilities',
        ExpenseCategory.shopping => 'Shopping',
        ExpenseCategory.entertainment => 'Fun',
        ExpenseCategory.settlement => 'Settlement',
        ExpenseCategory.other => 'Other',
      };

  static String _modeLabel(PaymentMode mode) => switch (mode) {
        PaymentMode.upi => 'UPI',
        PaymentMode.cash => 'Cash',
        PaymentMode.card => 'Card',
        PaymentMode.bankTransfer => 'Bank transfer',
      };

  /// Builds the unified transaction list sorted newest first.
  List<TransactionItem> build({
    required List<ExpenseEntry> expenses,
    required List<PaymentRecord> payments,
  }) {
    final items = <TransactionItem>[];

    for (final expense in expenses) {
      final payer =
          expense.isPaidByYou ? 'You paid' : '${expense.payerName} paid';
      items.add(
        TransactionItem(
          id: expense.id,
          kind: TransactionKind.expense,
          title: expense.title,
          subtitle: '$payer • ${_modeLabel(expense.paymentMode)}',
          groupName: expense.groupName,
          categoryLabel: _categoryLabel(expense.category),
          amount: expense.amount,
          date: expense.date,
          status: expense.isSettlement
              ? TransactionStatus.settled
              : TransactionStatus.paid,
          isCredit: expense.isPaidByYou || expense.isSettlement,
          expense: expense,
        ),
      );
    }

    for (final payment in payments) {
      final isPaid = payment.isPaid;
      final methodPart =
          payment.paymentMethod != null ? ' • ${payment.paymentMethod}' : '';
      items.add(
        TransactionItem(
          id: payment.id,
          kind: TransactionKind.payment,
          title: isPaid
              ? '${payment.memberName} payment'
              : '${payment.memberName} balance due',
          subtitle: isPaid
              ? 'Contribution received$methodPart'
              : 'Remaining ₹${payment.remainingBalance.toStringAsFixed(2)}',
          groupName: payment.groupName,
          categoryLabel: 'Payment',
          amount: isPaid ? payment.amountDue : payment.remainingBalance,
          date: payment.paidAt ?? DateTime.now(),
          status:
              isPaid ? TransactionStatus.paid : TransactionStatus.pending,
          isCredit: isPaid,
          payment: payment,
        ),
      );
    }

    items.sort((a, b) => b.date.compareTo(a.date));
    return items;
  }

  /// Filters [items] by free-text query, kind, status, and category label.
  List<TransactionItem> filter({
    required List<TransactionItem> items,
    String query = '',
    TransactionKind? kind,
    TransactionStatus? status,
    String? category,
  }) {
    final normalizedQuery = query.trim().toLowerCase();
    return items.where((item) {
      if (kind != null && item.kind != kind) return false;
      if (status != null && item.status != status) return false;
      if (category != null &&
          item.categoryLabel.toLowerCase() != category.toLowerCase()) {
        return false;
      }
      if (normalizedQuery.isEmpty) return true;
      return item.title.toLowerCase().contains(normalizedQuery) ||
          item.subtitle.toLowerCase().contains(normalizedQuery) ||
          item.groupName.toLowerCase().contains(normalizedQuery) ||
          item.categoryLabel.toLowerCase().contains(normalizedQuery) ||
          item.id.toLowerCase().contains(normalizedQuery);
    }).toList();
  }
}
