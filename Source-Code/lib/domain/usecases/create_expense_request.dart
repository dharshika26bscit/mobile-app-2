import 'dart:math';

import '../../core/errors/failures.dart';
import '../entities/expense_request.dart';

/// Validates inputs and generates one or more [ExpenseRequest] entries
/// with collision-free `REQ-XXXXXX` identifiers.
class CreateExpenseRequest {
  const CreateExpenseRequest();

  static const String _alphabet = 'ABCDEFGHJKLMNPQRSTUVWXYZ23456789';
  static final Random _random = Random();

  static String generateId({Set<String> existingIds = const {}}) {
    for (var attempt = 0; attempt < 40; attempt++) {
      final buffer = StringBuffer('REQ-');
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
    return 'REQ-${fallback.substring(fallback.length > 6 ? fallback.length - 6 : 0)}';
  }

  /// Creates requests for every selected recipient. When [splitEqually] is
  /// true, [amount] is divided across [recipients] with exact paise rounding.
  List<ExpenseRequest> call({
    required List<String> recipients,
    required double amount,
    required String reason,
    required DateTime dueDate,
    required String senderName,
    required Iterable<ExpenseRequest> existingRequests,
    String? groupId,
    String? groupName,
    bool splitEqually = false,
  }) {
    final seen = <String>{};
    final cleanedRecipients = <String>[];
    for (final raw in recipients) {
      final name = raw.trim();
      if (name.isEmpty) continue;
      if (seen.add(name.toLowerCase())) {
        cleanedRecipients.add(name);
      }
    }

    if (cleanedRecipients.isEmpty) {
      throw const ValidationFailure('Select at least one group member.');
    }
    if (amount.isNaN || amount.isInfinite || amount <= 0) {
      throw const ValidationFailure('Enter an amount greater than 0.');
    }
    final trimmedReason = reason.trim();
    if (trimmedReason.length < 2) {
      throw const ValidationFailure(
        'Enter a brief reason for this request.',
      );
    }

    final resolvedSender =
        senderName.trim().isNotEmpty ? senderName.trim() : 'You';
    final resolvedGroup =
        (groupName != null && groupName.trim().isNotEmpty)
            ? groupName.trim()
            : 'General';

    final existingIds = existingRequests.map((r) => r.id).toSet();
    final created = <ExpenseRequest>[];
    final now = DateTime.now();

    final count = cleanedRecipients.length;
    final totalPaise = (amount * 100).round();
    final basePaise = totalPaise ~/ count;
    final remainder = totalPaise % count;

    for (var i = 0; i < count; i++) {
      final id = generateId(existingIds: existingIds);
      existingIds.add(id);
      final perPersonAmount = splitEqually
          ? (basePaise + (i < remainder ? 1 : 0)) / 100.0
          : totalPaise / 100.0;

      created.add(
        ExpenseRequest(
          id: id,
          groupId: groupId,
          groupName: resolvedGroup,
          senderName: resolvedSender,
          recipientName: cleanedRecipients[i],
          amount: perPersonAmount,
          reason: trimmedReason,
          dueDate: dueDate,
          status: ExpenseRequestStatus.pending,
          createdAt: now,
        ),
      );
    }

    return created;
  }
}
