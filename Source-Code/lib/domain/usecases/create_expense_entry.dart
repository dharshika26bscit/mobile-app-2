import 'dart:math';

import '../../core/errors/failures.dart';
import '../entities/expense_entry.dart';
import '../entities/expense_split.dart';

/// Validates expense form inputs and constructs a unique [ExpenseEntry].
class CreateExpenseEntry {
  const CreateExpenseEntry();

  static const String _alphabet = 'ABCDEFGHJKLMNPQRSTUVWXYZ23456789';
  static final Random _random = Random();

  static String generateId({Set<String> existingIds = const {}}) {
    for (var attempt = 0; attempt < 40; attempt++) {
      final buffer = StringBuffer('EXP-');
      for (var i = 0; i < 6; i++) {
        buffer.write(_alphabet[_random.nextInt(_alphabet.length)]);
      }
      final candidate = buffer.toString();
      if (!existingIds.contains(candidate)) return candidate;
    }
    final fallback = DateTime.now()
        .microsecondsSinceEpoch
        .toRadixString(36)
        .toUpperCase();
    return 'EXP-${fallback.substring(fallback.length > 6 ? fallback.length - 6 : 0)}';
  }

  ExpenseEntry call({
    required String title,
    required double amount,
    required ExpenseCategory category,
    required DateTime date,
    required String description,
    required String payerName,
    required PaymentMode paymentMode,
    required Iterable<ExpenseEntry> existingExpenses,
    String? groupId,
    String? groupName,
    SplitMethod splitMethod = SplitMethod.equal,
    List<MemberSplitShare> shares = const [],
  }) {
    final trimmedTitle = title.trim();
    if (trimmedTitle.length < 2) {
      throw const ValidationFailure(
        'Expense title must be at least 2 characters.',
      );
    }
    if (amount.isNaN || amount.isInfinite || amount <= 0) {
      throw const ValidationFailure('Enter an amount greater than 0.');
    }
    final trimmedPayer = payerName.trim();
    if (trimmedPayer.length < 2) {
      throw const ValidationFailure('Enter the name of the payer.');
    }

    final existingIds = existingExpenses.map((e) => e.id).toSet();
    final resolvedGroup =
        (groupName != null && groupName.trim().isNotEmpty)
            ? groupName.trim()
            : 'General';

    return ExpenseEntry(
      id: generateId(existingIds: existingIds),
      title: trimmedTitle,
      amount: amount,
      category: category,
      date: date,
      description: description.trim(),
      payerName: trimmedPayer,
      paymentMode: paymentMode,
      groupId: groupId,
      groupName: resolvedGroup,
      createdAt: DateTime.now(),
      splitMethod: splitMethod,
      shares: List.unmodifiable(shares),
    );
  }
}
