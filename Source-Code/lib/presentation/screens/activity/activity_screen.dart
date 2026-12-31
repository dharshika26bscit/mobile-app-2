import 'package:material_ui/material_ui.dart';

import '../../../core/constants/app_spacing.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/currency_formatter.dart';
import '../../../core/utils/responsive.dart';
import '../../../domain/entities/expense_entry.dart';
import '../../../domain/entities/payment_record.dart';
import '../../../domain/entities/transaction_item.dart';
import '../../../domain/usecases/build_transaction_history.dart';
import '../../widgets/app_card.dart';
import '../../widgets/empty_state_view.dart';
import '../../widgets/expense_details_sheet.dart';
import '../../widgets/payment_confirmation_sheet.dart';
import '../../widgets/section_header.dart';
import '../../widgets/splitra_app_bar.dart';
import '../../widgets/summary_stat_card.dart';
import '../../widgets/transaction_tile.dart';

enum _HistoryFilter { all, expenses, payments, settled, pending }

/// Unified Transaction History screen combining expenses and payment records
/// with search, type/status filtering, category chips, dates, and status badges.
class ActivityScreen extends StatefulWidget {
  const ActivityScreen({
    super.key,
    required this.expenses,
    required this.onAddExpense,
    this.payments = const [],
    this.onDeleteExpense,
    this.onUpdatePayment,
  });

  final List<ExpenseEntry> expenses;
  final List<PaymentRecord> payments;
  final VoidCallback onAddExpense;
  final Future<void> Function(ExpenseEntry entry)? onDeleteExpense;
  final Future<void> Function(PaymentRecord updated)? onUpdatePayment;

  @override
  State<ActivityScreen> createState() => _ActivityScreenState();
}

class _ActivityScreenState extends State<ActivityScreen> {
  final _historyBuilder = const BuildTransactionHistory();
  final _searchController = TextEditingController();
  _HistoryFilter _filter = _HistoryFilter.all;
  String? _selectedCategory;
  String _query = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  String _labelFor(_HistoryFilter filter) => switch (filter) {
        _HistoryFilter.all => 'All',
        _HistoryFilter.expenses => 'Expenses',
        _HistoryFilter.payments => 'Payments',
        _HistoryFilter.settled => 'Settled',
        _HistoryFilter.pending => 'Pending',
      };

  void _clearFilters() {
    _searchController.clear();
    setState(() {
      _query = '';
      _filter = _HistoryFilter.all;
      _selectedCategory = null;
    });
  }

  Future<void> _handleTap(TransactionItem item) async {
    if (item.expense != null) {
      await ExpenseDetailsSheet.show(
        context,
        item.expense!,
        onDelete: widget.onDeleteExpense != null
            ? () => widget.onDeleteExpense!(item.expense!)
            : null,
      );
      return;
    }

    if (item.payment != null && widget.onUpdatePayment != null) {
      final confirmed = await PaymentConfirmationSheet.show(
        context,
        record: item.payment!,
        markAsPaid: !item.payment!.isPaid,
      );
      if (confirmed != null) {
        await widget.onUpdatePayment!(confirmed);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final paddingH = Responsive.horizontalPadding(context);
    final now = DateTime.now();

    final allItems = _historyBuilder.build(
      expenses: widget.expenses,
      payments: widget.payments,
    );

    final categories = allItems
        .map((item) => item.categoryLabel)
        .toSet()
        .toList()
      ..sort();

    final (TransactionKind? kindFilter, TransactionStatus? statusFilter) =
        switch (_filter) {
      _HistoryFilter.all => (null, null),
      _HistoryFilter.expenses => (TransactionKind.expense, null),
      _HistoryFilter.payments => (TransactionKind.payment, null),
      _HistoryFilter.settled => (null, TransactionStatus.settled),
      _HistoryFilter.pending => (null, TransactionStatus.pending),
    };

    final items = _historyBuilder.filter(
      items: allItems,
      query: _query,
      kind: kindFilter,
      status: statusFilter,
      category: _selectedCategory,
    );

    final recent = items.where((e) => e.isRecentRelativeTo(now)).toList();
    final earlier = items.where((e) => !e.isRecentRelativeTo(now)).toList();

    final totalVolume = allItems.fold<double>(
      0,
      (sum, entry) => sum + entry.amount,
    );
    final settledCount = allItems
        .where(
          (entry) =>
              entry.status == TransactionStatus.settled ||
              entry.status == TransactionStatus.paid,
        )
        .length;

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
                    value: CurrencyFormatter.format(totalVolume, decimals: 0),
                    subtitle: '${allItems.length} transactions',
                    icon: Icons.pie_chart_rounded,
                    accentColor: AppColors.primarySeed,
                  ),
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: SummaryStatCard(
                    label: AppStrings.settlementsLabel,
                    value: '$settledCount',
                    subtitle: 'Paid / settled',
                    icon: Icons.verified_rounded,
                    accentColor: AppColors.settled,
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.lg),
            TextField(
              controller: _searchController,
              onChanged: (value) => setState(() => _query = value),
              decoration: InputDecoration(
                hintText: AppStrings.searchTransactionsHint,
                prefixIcon: const Icon(Icons.search_rounded),
                suffixIcon: _query.isNotEmpty
                    ? IconButton(
                        tooltip: AppStrings.clearFilter,
                        onPressed: _clearFilters,
                        icon: const Icon(Icons.close_rounded),
                      )
                    : null,
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            Wrap(
              spacing: AppSpacing.sm,
              runSpacing: AppSpacing.xs,
              children: _HistoryFilter.values.map((filter) {
                return ChoiceChip(
                  selected: _filter == filter,
                  label: Text(_labelFor(filter)),
                  onSelected: (_) => setState(() => _filter = filter),
                );
              }).toList(),
            ),
            if (categories.length > 1) ...[
              const SizedBox(height: AppSpacing.sm),
              SizedBox(
                height: 40,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  children: [
                    FilterChip(
                      selected: _selectedCategory == null,
                      label: const Text('All categories'),
                      onSelected: (_) =>
                          setState(() => _selectedCategory = null),
                    ),
                    for (final category in categories) ...[
                      const SizedBox(width: AppSpacing.sm),
                      FilterChip(
                        selected: _selectedCategory == category,
                        label: Text(category),
                        onSelected: (_) =>
                            setState(() => _selectedCategory = category),
                      ),
                    ],
                  ],
                ),
              ),
            ],
            const SizedBox(height: AppSpacing.lg),
            if (items.isEmpty)
              EmptyStateView(
                icon: Icons.receipt_long_outlined,
                title: AppStrings.noActivityTitle,
                message: AppStrings.noActivityMessage,
                actionLabel: AppStrings.clearFilter,
                onAction: _clearFilters,
              )
            else ...[
              if (recent.isNotEmpty) ...[
                SectionHeader(title: '${AppStrings.thisWeek} (${recent.length})'),
                const SizedBox(height: AppSpacing.sm),
                _TransactionCardGroup(items: recent, onTap: _handleTap),
                const SizedBox(height: AppSpacing.xl),
              ],
              if (earlier.isNotEmpty) ...[
                SectionHeader(title: '${AppStrings.earlier} (${earlier.length})'),
                const SizedBox(height: AppSpacing.sm),
                _TransactionCardGroup(items: earlier, onTap: _handleTap),
              ],
            ],
          ],
        ),
      ),
    );
  }
}

class _TransactionCardGroup extends StatelessWidget {
  const _TransactionCardGroup({
    required this.items,
    required this.onTap,
  });

  final List<TransactionItem> items;
  final ValueChanged<TransactionItem> onTap;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: EdgeInsets.zero,
      child: Column(
        children: [
          for (var i = 0; i < items.length; i++) ...[
            TransactionTile(
              item: items[i],
              onTap: () => onTap(items[i]),
            ),
            if (i < items.length - 1) const Divider(height: 1, indent: 72),
          ],
        ],
      ),
    );
  }
}
