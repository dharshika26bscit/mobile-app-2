import 'expense_entry.dart';
import 'payment_record.dart';

/// Origin type of an entry inside the unified Transaction History ledger.
enum TransactionKind { expense, payment }

/// Unified lifecycle status displayed on every transaction history row.
enum TransactionStatus { settled, paid, pending }

/// Unified read model merging [ExpenseEntry] and [PaymentRecord] items.
class TransactionItem {
  const TransactionItem({
    required this.id,
    required this.kind,
    required this.title,
    required this.subtitle,
    required this.groupName,
    required this.categoryLabel,
    required this.amount,
    required this.date,
    required this.status,
    required this.isCredit,
    this.expense,
    this.payment,
  });

  final String id;
  final TransactionKind kind;
  final String title;
  final String subtitle;
  final String groupName;
  final String categoryLabel;
  final double amount;
  final DateTime date;
  final TransactionStatus status;
  final bool isCredit;
  final ExpenseEntry? expense;
  final PaymentRecord? payment;

  bool isRecentRelativeTo(DateTime now) {
    final today = DateTime(now.year, now.month, now.day);
    final itemDay = DateTime(date.year, date.month, date.day);
    return today.difference(itemDay).inDays <= 7;
  }
}
