import 'package:material_ui/material_ui.dart';

import '../../../core/constants/app_spacing.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/currency_formatter.dart';
import '../../../core/utils/responsive.dart';
import '../../../domain/entities/expense_entry.dart';
import '../../../domain/entities/expense_group.dart';
import '../../../domain/entities/payment_record.dart';
import '../../../domain/usecases/build_analytics_summary.dart';
import '../../utils/expense_style.dart';
import '../../widgets/analytics_charts.dart';
import '../../widgets/summary_stat_card.dart';

/// Responsive Analytics dashboard displaying monthly expenses, category-wise
/// spending, group contributions, and payment progress charts.
class AnalyticsScreen extends StatelessWidget {
  const AnalyticsScreen({
    super.key,
    required this.expenses,
    required this.payments,
    this.groups = const [],
  });

  final List<ExpenseEntry> expenses;
  final List<PaymentRecord> payments;
  final List<ExpenseGroup> groups;

  static Future<void> open(
    BuildContext context, {
    required List<ExpenseEntry> expenses,
    required List<PaymentRecord> payments,
    List<ExpenseGroup> groups = const [],
  }) {
    return Navigator.of(context).push<void>(
      MaterialPageRoute(
        builder: (_) => AnalyticsScreen(
          expenses: expenses,
          payments: payments,
          groups: groups,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final paddingH = Responsive.horizontalPadding(context);
    final report = const BuildAnalyticsSummary()(
      expenses: expenses,
      payments: payments,
      groups: groups,
    );
    final topCategoryLabel = report.topCategory != null
        ? ExpenseStyle.categoryLabel(report.topCategory!)
        : 'None';

    return Scaffold(
      appBar: AppBar(
        title: const Text(AppStrings.analyticsTitle),
      ),
      body: ResponsiveContainer(
        maxWidth: 880,
        child: ListView(
          padding: EdgeInsets.fromLTRB(
            paddingH,
            AppSpacing.sm,
            paddingH,
            AppSpacing.xxxl,
          ),
          children: [
            Row(
              children: [
                Expanded(
                  child: SummaryStatCard(
                    label: 'Total spending',
                    value: CurrencyFormatter.format(
                      report.totalExpenses,
                      decimals: 0,
                    ),
                    subtitle: '${report.expenseCount} expenses',
                    icon: Icons.account_balance_wallet_rounded,
                    accentColor: AppColors.primarySeed,
                  ),
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: SummaryStatCard(
                    label: 'Top category',
                    value: topCategoryLabel,
                    subtitle:
                        'Avg ${CurrencyFormatter.format(report.averageExpense, decimals: 0)}',
                    icon: Icons.local_fire_department_rounded,
                    accentColor: AppColors.accent,
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.lg),
            LayoutBuilder(
              builder: (context, constraints) {
                if (constraints.maxWidth >= 700) {
                  return Column(
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: MonthlyExpenseBarChart(
                              points: report.monthlyPoints,
                            ),
                          ),
                          const SizedBox(width: AppSpacing.lg),
                          Expanded(
                            child: CategoryDonutChart(
                              slices: report.categorySlices,
                              totalExpenses: report.totalExpenses,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.lg),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: GroupContributionChart(
                              items: report.groupContributions,
                            ),
                          ),
                          const SizedBox(width: AppSpacing.lg),
                          Expanded(
                            child: PaymentProgressGauge(report: report),
                          ),
                        ],
                      ),
                    ],
                  );
                }

                return Column(
                  children: [
                    MonthlyExpenseBarChart(points: report.monthlyPoints),
                    const SizedBox(height: AppSpacing.lg),
                    CategoryDonutChart(
                      slices: report.categorySlices,
                      totalExpenses: report.totalExpenses,
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    GroupContributionChart(items: report.groupContributions),
                    const SizedBox(height: AppSpacing.lg),
                    PaymentProgressGauge(report: report),
                  ],
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
