import 'package:material_ui/material_ui.dart';

import '../../../core/constants/app_spacing.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/currency_formatter.dart';
import '../../../core/utils/responsive.dart';
import '../../../domain/entities/expense_entry.dart';
import '../../widgets/activity_tile.dart';
import '../../widgets/app_card.dart';
import '../../widgets/empty_state_view.dart';
import '../../widgets/expense_details_sheet.dart';
import '../../widgets/section_header.dart';
import '../../widgets/splitra_app_bar.dart';
import '../../widgets/summary_stat_card.dart';

enum _ActivityFilter { all, expenses, settled }

/// Displays categorized shared expenses and settlement entries with summary stats.
class ActivityScreen extends StatefulWidget {
  const ActivityScreen({
    super.key,
    required this.expenses,
    required this.onAddExpense,
    this.onDeleteExpense,
  });

  final List<ExpenseEntry> expenses;
  final VoidCallback onAddExpense;
  final Future<void> Function(ExpenseEntry entry)? onDeleteExpense;

  @override
  State<ActivityScreen> createState() => _ActivityScreenState();
}

class _ActivityScreenState extends State<ActivityScreen> {
  _ActivityFilter _filter = _ActivityFilter.all;

  List<ExpenseEntry> get _filteredExpenses {
    final sorted = [...widget.expenses]
      ..sort((a, b) => b.date.compareTo(a.date));
    return sorted.where((item) {
      return switch (_filter) {
        _ActivityFilter.all => true,
        _ActivityFilter.expenses => !item.isSettlement,
        _ActivityFilter.settled => item.isSettlement,
      };
    }).toList();
  }

  String _labelFor(_ActivityFilter filter) => switch (filter) {
        _ActivityFilter.all => 'All',
        _ActivityFilter.expenses => 'Expenses',
        _ActivityFilter.settled => 'Settled',
      };

  @override
  Widget build(BuildContext context) {
    final paddingH = Responsive.horizontalPadding(context);
    final now = DateTime.now();
    final items = _filteredExpenses;
    final recent = items.where((e) => e.isRecentRelativeTo(now)).toList();
    final earlier = items.where((e) => !e.isRecentRelativeTo(now)).toList();

    final totalSplit = widget.expenses.fold<double>(
      0,
      (sum, entry) => sum + entry.amount,
    );
    final settlementsCount =
        widget.expenses.where((entry) => entry.isSettlement).length;

    return Scaffold(
      appBar: SplitraAppBar(
        title: AppStrings.navActivity,
        subtitle: AppStrings.activitySummary,
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: AppSpacing.sm),
            child: IconButton.filledTonal(
              tooltip: AppStrings.addExpense,
              onPressed: widget.onAddExpense,
              icon: const Icon(Icons.add_rounded),
            ),
          ),
        ],
      ),
      body: ResponsiveContainer(
        child: ListView(
          padding: EdgeInsets.fromLTRB(
            paddingH,
            AppSpacing.sm,
            paddingH,
            100,
          ),
          children: [
            Row(
              children: [
                Expanded(
                  child: SummaryStatCard(
                    label: AppStrings.totalSplitLabel,
                    value: CurrencyFormatter.format(totalSplit, decimals: 0),
                    icon: Icons.pie_chart_rounded,
                    accentColor: AppColors.primarySeed,
                  ),
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: SummaryStatCard(
                    label: AppStrings.settlementsLabel,
                    value: '$settlementsCount',
                    icon: Icons.verified_rounded,
                    accentColor: AppColors.settled,
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.lg),
            Wrap(
              spacing: AppSpacing.sm,
              children: _ActivityFilter.values.map((filter) {
                return ChoiceChip(
                  selected: _filter == filter,
                  label: Text(_labelFor(filter)),
                  onSelected: (_) => setState(() => _filter = filter),
                );
              }).toList(),
            ),
            const SizedBox(height: AppSpacing.lg),
            if (items.isEmpty)
              EmptyStateView(
                icon: Icons.receipt_long_outlined,
                title: AppStrings.noActivityTitle,
                message: AppStrings.noActivityMessage,
                actionLabel: AppStrings.clearFilter,
                onAction: () => setState(() => _filter = _ActivityFilter.all),
              )
            else ...[
              if (recent.isNotEmpty) ...[
                const SectionHeader(title: AppStrings.thisWeek),
                const SizedBox(height: AppSpacing.sm),
                _ActivityCardGroup(
                  items: recent,
                  onTap: (entry) => ExpenseDetailsSheet.show(
                    context,
                    entry,
                    onDelete: widget.onDeleteExpense != null
                        ? () => widget.onDeleteExpense!(entry)
                        : null,
                  ),
                ),
                const SizedBox(height: AppSpacing.xl),
              ],
              if (earlier.isNotEmpty) ...[
                const SectionHeader(title: AppStrings.earlier),
                const SizedBox(height: AppSpacing.sm),
                _ActivityCardGroup(
                  items: earlier,
                  onTap: (entry) => ExpenseDetailsSheet.show(
                    context,
                    entry,
                    onDelete: widget.onDeleteExpense != null
                        ? () => widget.onDeleteExpense!(entry)
                        : null,
                  ),
                ),
              ],
            ],
          ],
        ),
      ),
    );
  }
}

class _ActivityCardGroup extends StatelessWidget {
  const _ActivityCardGroup({
    required this.items,
    required this.onTap,
  });

  final List<ExpenseEntry> items;
  final ValueChanged<ExpenseEntry> onTap;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: EdgeInsets.zero,
      child: Column(
        children: [
          for (var i = 0; i < items.length; i++) ...[
            ActivityTile(
              activity: items[i],
              onTap: () => onTap(items[i]),
            ),
            if (i < items.length - 1) const Divider(height: 1, indent: 72),
          ],
        ],
      ),
    );
  }
}
