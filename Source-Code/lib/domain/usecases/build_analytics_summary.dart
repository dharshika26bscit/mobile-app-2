import '../entities/expense_entry.dart';
import '../entities/expense_group.dart';
import '../entities/payment_record.dart';

/// Monthly total bucket used by the bar chart.
class MonthlyExpensePoint {
  const MonthlyExpensePoint({
    required this.monthLabel,
    required this.amount,
    required this.year,
    required this.month,
  });

  final String monthLabel;
  final double amount;
  final int year;
  final int month;
}

/// Aggregated spending share for one expense category.
class CategorySpendingSlice {
  const CategorySpendingSlice({
    required this.category,
    required this.amount,
    required this.percentage,
  });

  final ExpenseCategory category;
  final double amount;
  final double percentage;
}

/// Aggregated contribution total for one group.
class GroupContributionItem {
  const GroupContributionItem({
    required this.groupName,
    required this.amount,
    required this.percentage,
  });

  final String groupName;
  final double amount;
  final double percentage;
}

/// Overall aggregated analytics report powering Splitra's charts.
class AnalyticsReport {
  const AnalyticsReport({
    required this.totalExpenses,
    required this.averageExpense,
    required this.expenseCount,
    required this.topCategory,
    required this.monthlyPoints,
    required this.categorySlices,
    required this.groupContributions,
    required this.totalPaymentDue,
    required this.totalPaymentCollected,
    required this.remainingPaymentBalance,
    required this.paidCount,
    required this.unpaidCount,
  });

  final double totalExpenses;
  final double averageExpense;
  final int expenseCount;
  final ExpenseCategory? topCategory;
  final List<MonthlyExpensePoint> monthlyPoints;
  final List<CategorySpendingSlice> categorySlices;
  final List<GroupContributionItem> groupContributions;
  final double totalPaymentDue;
  final double totalPaymentCollected;
  final double remainingPaymentBalance;
  final int paidCount;
  final int unpaidCount;

  double get paymentCompletionFraction => totalPaymentDue <= 0
      ? 0.0
      : (totalPaymentCollected / totalPaymentDue).clamp(0.0, 1.0);
}

/// Computes monthly trends, category shares, group contributions, and payment
/// collection progress from Splitra's live expenses, groups, and payments.
class BuildAnalyticsSummary {
  const BuildAnalyticsSummary();

  static const List<String> _monthNames = [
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

  AnalyticsReport call({
    required List<ExpenseEntry> expenses,
    required List<PaymentRecord> payments,
    List<ExpenseGroup> groups = const [],
    DateTime? referenceDate,
    int monthsCount = 6,
  }) {
    final now = referenceDate ?? DateTime.now();

    // 1. Build trailing N month buckets.
    final buckets = <(int, int)>[];
    for (var offset = monthsCount - 1; offset >= 0; offset--) {
      final dt = DateTime(now.year, now.month - offset, 1);
      buckets.add((dt.year, dt.month));
    }

    final monthlyTotals = <(int, int), double>{
      for (final key in buckets) key: 0.0,
    };
    final categoryTotals = <ExpenseCategory, double>{};
    final groupTotals = <String, double>{
      for (final group in groups) group.name: 0.0,
    };

    var totalExpenses = 0.0;
    for (final expense in expenses) {
      totalExpenses += expense.amount;
      final key = (expense.date.year, expense.date.month);
      if (monthlyTotals.containsKey(key)) {
        monthlyTotals[key] = (monthlyTotals[key] ?? 0.0) + expense.amount;
      }
      categoryTotals[expense.category] =
          (categoryTotals[expense.category] ?? 0.0) + expense.amount;
      groupTotals[expense.groupName] =
          (groupTotals[expense.groupName] ?? 0.0) + expense.amount;
    }

    final monthlyPoints = buckets
        .map(
          (key) => MonthlyExpensePoint(
            year: key.$1,
            month: key.$2,
            monthLabel: _monthNames[key.$2 - 1],
            amount: monthlyTotals[key] ?? 0.0,
          ),
        )
        .toList();

    // 2. Category slices sorted descending.
    final sortedCategories = categoryTotals.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    final categorySlices = sortedCategories
        .map(
          (entry) => CategorySpendingSlice(
            category: entry.key,
            amount: entry.value,
            percentage:
                totalExpenses > 0 ? (entry.value / totalExpenses) * 100.0 : 0.0,
          ),
        )
        .toList();

    // 3. Group contributions (include payment contributions when group has no expenses).
    for (final payment in payments) {
      if (!groupTotals.containsKey(payment.groupName)) {
        groupTotals[payment.groupName] = 0.0;
      }
      if (payment.isPaid) {
        groupTotals[payment.groupName] =
            (groupTotals[payment.groupName] ?? 0.0) + payment.amountDue;
      } else {
        groupTotals[payment.groupName] =
            (groupTotals[payment.groupName] ?? 0.0) +
                payment.amountPaid.clamp(0.0, payment.amountDue);
      }
    }

    final nonZeroGroups = groupTotals.entries
        .where((entry) => entry.value > 0)
        .toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    final totalGroupVolume = nonZeroGroups.fold<double>(
      0.0,
      (sum, entry) => sum + entry.value,
    );
    final groupContributions = nonZeroGroups
        .map(
          (entry) => GroupContributionItem(
            groupName: entry.key,
            amount: entry.value,
            percentage: totalGroupVolume > 0
                ? (entry.value / totalGroupVolume) * 100.0
                : 0.0,
          ),
        )
        .toList();

    // 4. Payment progress.
    var totalDue = 0.0;
    var totalCollected = 0.0;
    var remaining = 0.0;
    var paidCount = 0;
    var unpaidCount = 0;

    for (final payment in payments) {
      totalDue += payment.amountDue;
      if (payment.isPaid) {
        totalCollected += payment.amountDue;
        paidCount++;
      } else {
        totalCollected += payment.amountPaid.clamp(0.0, payment.amountDue);
        remaining += payment.remainingBalance;
        unpaidCount++;
      }
    }

    return AnalyticsReport(
      totalExpenses: totalExpenses,
      averageExpense: expenses.isEmpty ? 0.0 : totalExpenses / expenses.length,
      expenseCount: expenses.length,
      topCategory:
          categorySlices.isNotEmpty ? categorySlices.first.category : null,
      monthlyPoints: List.unmodifiable(monthlyPoints),
      categorySlices: List.unmodifiable(categorySlices),
      groupContributions: List.unmodifiable(groupContributions),
      totalPaymentDue: totalDue,
      totalPaymentCollected: totalCollected,
      remainingPaymentBalance: remaining,
      paidCount: paidCount,
      unpaidCount: unpaidCount,
    );
  }
}
