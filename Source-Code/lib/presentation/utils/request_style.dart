import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_colors.dart';
import '../../domain/entities/expense_request.dart';
import 'expense_style.dart';

/// Maps request lifecycle statuses and due dates to consistent UI styling.
/// Uses clear Pending, Approved, Paid, and Rejected status labels.
abstract final class RequestStyle {
  static String statusLabel(ExpenseRequestStatus status) => switch (status) {
        ExpenseRequestStatus.pending => 'Pending',
        ExpenseRequestStatus.accepted => 'Approved',
        ExpenseRequestStatus.paid => 'Paid',
        ExpenseRequestStatus.declined => 'Rejected',
      };

  static IconData statusIcon(ExpenseRequestStatus status) => switch (status) {
        ExpenseRequestStatus.pending => Icons.hourglass_top_rounded,
        ExpenseRequestStatus.accepted => Icons.verified_rounded,
        ExpenseRequestStatus.paid => Icons.check_circle_rounded,
        ExpenseRequestStatus.declined => Icons.cancel_rounded,
      };

  static Color statusColor(
    ExpenseRequestStatus status,
    Brightness brightness,
  ) =>
      switch (status) {
        ExpenseRequestStatus.pending => AppColors.accent,
        ExpenseRequestStatus.accepted => AppColors.positiveFor(brightness),
        ExpenseRequestStatus.paid => AppColors.settled,
        ExpenseRequestStatus.declined => AppColors.negativeFor(brightness),
      };

  static String dueLabel(ExpenseRequest request, {DateTime? now}) {
    final reference = now ?? DateTime.now();
    final today = DateTime(reference.year, reference.month, reference.day);
    final dueDay = DateTime(
      request.dueDate.year,
      request.dueDate.month,
      request.dueDate.day,
    );
    final diff = dueDay.difference(today).inDays;

    if (request.isOverdueRelativeTo(reference)) {
      final daysLate = diff.abs();
      return daysLate == 1 ? 'Overdue by 1d' : 'Overdue by ${daysLate}d';
    }
    if (request.status == ExpenseRequestStatus.paid ||
        request.status == ExpenseRequestStatus.declined) {
      return 'Due ${ExpenseStyle.formatDate(request.dueDate)}';
    }
    if (diff == 0) return 'Due today';
    if (diff == 1) return 'Due tomorrow';
    return 'Due ${ExpenseStyle.formatDate(request.dueDate)}';
  }
}
