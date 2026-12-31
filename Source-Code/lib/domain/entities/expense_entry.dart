import 'expense_split.dart';

/// Categories available when recording a shared expense in Splitra.
enum ExpenseCategory {
  food,
  travel,
  home,
  utilities,
  shopping,
  entertainment,
  settlement,
  other,
}

/// Payment method used by the payer to settle the bill.
enum PaymentMode { upi, cash, card, bankTransfer }

/// Core domain entity representing a saved expense entry in Splitra.
class ExpenseEntry {
  const ExpenseEntry({
    required this.id,
    required this.title,
    required this.amount,
    required this.category,
    required this.date,
    required this.payerName,
    required this.paymentMode,
    required this.createdAt,
    this.description = '',
    this.groupId,
    this.groupName = 'Personal / General',
    this.splitMethod = SplitMethod.equal,
    this.shares = const [],
  });

  final String id;
  final String title;
  final double amount;
  final ExpenseCategory category;
  final DateTime date;
  final String description;
  final String payerName;
  final PaymentMode paymentMode;
  final String? groupId;
  final String groupName;
  final DateTime createdAt;
  final SplitMethod splitMethod;
  final List<MemberSplitShare> shares;

  bool get isSettlement => category == ExpenseCategory.settlement;

  bool get isPaidByYou {
    final normalized = payerName.trim().toLowerCase();
    return normalized == 'you' || normalized.startsWith('you ');
  }

  /// True when dated within the last 7 days relative to [now].
  bool isRecentRelativeTo(DateTime now) {
    final difference = now.difference(date).inDays;
    return difference <= 7;
  }

  ExpenseEntry copyWith({
    String? id,
    String? title,
    double? amount,
    ExpenseCategory? category,
    DateTime? date,
    String? description,
    String? payerName,
    PaymentMode? paymentMode,
    String? groupId,
    String? groupName,
    DateTime? createdAt,
    SplitMethod? splitMethod,
    List<MemberSplitShare>? shares,
  }) {
    return ExpenseEntry(
      id: id ?? this.id,
      title: title ?? this.title,
      amount: amount ?? this.amount,
      category: category ?? this.category,
      date: date ?? this.date,
      description: description ?? this.description,
      payerName: payerName ?? this.payerName,
      paymentMode: paymentMode ?? this.paymentMode,
      groupId: groupId ?? this.groupId,
      groupName: groupName ?? this.groupName,
      createdAt: createdAt ?? this.createdAt,
      splitMethod: splitMethod ?? this.splitMethod,
      shares: shares ?? this.shares,
    );
  }
}
