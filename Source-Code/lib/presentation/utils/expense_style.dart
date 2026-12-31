import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_colors.dart';
import '../../domain/entities/expense_entry.dart';
import '../../domain/entities/expense_split.dart';

/// Maps domain expense categories and payment modes to icons, colors, and labels.
abstract final class ExpenseStyle {
  static String categoryLabel(ExpenseCategory category) => switch (category) {
        ExpenseCategory.food => 'Food',
        ExpenseCategory.travel => 'Travel',
        ExpenseCategory.home => 'Home',
        ExpenseCategory.utilities => 'Utilities',
        ExpenseCategory.shopping => 'Shopping',
        ExpenseCategory.entertainment => 'Fun',
        ExpenseCategory.settlement => 'Settlement',
        ExpenseCategory.other => 'Other',
      };

  static IconData categoryIcon(ExpenseCategory category) => switch (category) {
        ExpenseCategory.food => Icons.restaurant_rounded,
        ExpenseCategory.travel => Icons.flight_takeoff_rounded,
        ExpenseCategory.home => Icons.home_work_rounded,
        ExpenseCategory.utilities => Icons.bolt_rounded,
        ExpenseCategory.shopping => Icons.shopping_bag_rounded,
        ExpenseCategory.entertainment => Icons.movie_rounded,
        ExpenseCategory.settlement => Icons.check_circle_rounded,
        ExpenseCategory.other => Icons.receipt_long_rounded,
      };

  static Color categoryColor(ExpenseCategory category) => switch (category) {
        ExpenseCategory.food => AppColors.food,
        ExpenseCategory.travel => AppColors.travel,
        ExpenseCategory.home => AppColors.home,
        ExpenseCategory.utilities => AppColors.utilities,
        ExpenseCategory.shopping => const Color(0xFFDB2777),
        ExpenseCategory.entertainment => const Color(0xFF9333EA),
        ExpenseCategory.settlement => AppColors.settled,
        ExpenseCategory.other => AppColors.primarySeed,
      };

  static String paymentModeLabel(PaymentMode mode) => switch (mode) {
        PaymentMode.upi => 'UPI',
        PaymentMode.cash => 'Cash',
        PaymentMode.card => 'Card',
        PaymentMode.bankTransfer => 'Bank transfer',
      };

  static IconData paymentModeIcon(PaymentMode mode) => switch (mode) {
        PaymentMode.upi => Icons.qr_code_2_rounded,
        PaymentMode.cash => Icons.payments_outlined,
        PaymentMode.card => Icons.credit_card_rounded,
        PaymentMode.bankTransfer => Icons.account_balance_rounded,
      };

  static String splitMethodLabel(SplitMethod method) => switch (method) {
        SplitMethod.equal => 'Equal split',
        SplitMethod.custom => 'Custom amounts',
        SplitMethod.percentage => 'Percentage split',
      };

  static IconData splitMethodIcon(SplitMethod method) => switch (method) {
        SplitMethod.equal => Icons.balance_rounded,
        SplitMethod.custom => Icons.pin_rounded,
        SplitMethod.percentage => Icons.percent_rounded,
      };

  /// Formats a DateTime cleanly for lists and details (e.g., `Today`, `31 Dec 2026`).
  static String formatDate(DateTime date, {bool relative = false}) {
    final now = DateTime.now();
    if (relative) {
      final today = DateTime(now.year, now.month, now.day);
      final target = DateTime(date.year, date.month, date.day);
      final diff = today.difference(target).inDays;
      if (diff == 0) return 'Today';
      if (diff == 1) return 'Yesterday';
      if (diff > 1 && diff < 7) return '$diff days ago';
    }
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    return '${date.day} ${months[date.month - 1]} ${date.year}';
  }
}
