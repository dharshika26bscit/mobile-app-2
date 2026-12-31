import 'package:material_ui/material_ui.dart';

import '../../../core/constants/app_spacing.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/utils/responsive.dart';
import '../../../domain/entities/expense_entry.dart';
import '../../../domain/entities/expense_group.dart';
import '../../../domain/entities/payment_record.dart';
import '../../../domain/entities/search_models.dart';
import '../../../domain/usecases/global_search_usecase.dart';
import '../../widgets/app_card.dart';
import '../../widgets/empty_state_view.dart';
import '../../widgets/expense_details_sheet.dart';
import '../../widgets/group_details_sheet.dart';
import '../../widgets/payment_confirmation_sheet.dart';
import '../../widgets/search_filter_sheet.dart';
import '../../widgets/search_result_tile.dart';

/// Unified Global Search & Filtering screen spanning groups, members,
/// expenses, and transactions with date, amount, category, and status filters.
class GlobalSearchScreen extends StatefulWidget {
  const GlobalSearchScreen({
    super.key,
    required this.groups,
    required this.expenses,
    required this.payments,
    this.onUpdateGroup,
    this.onDeleteExpense,
    this.onUpdatePayment,
  });

  final List<ExpenseGroup> groups;
  final List<ExpenseEntry> expenses;
  final List<PaymentRecord> payments;
  final Future<void> Function(ExpenseGroup updated)? onUpdateGroup;
  final Future<void> Function(ExpenseEntry entry)? onDeleteExpense;
  final Future<void> Function(PaymentRecord updated)? onUpdatePayment;

  static Future<void> open(
    BuildContext context, {
    required List<ExpenseGroup> groups,
    required List<ExpenseEntry> expenses,
    required List<PaymentRecord> payments,
    Future<void> Function(ExpenseGroup updated)? onUpdateGroup,
    Future<void> Function(ExpenseEntry entry)? onDeleteExpense,
    Future<void> Function(PaymentRecord updated)? onUpdatePayment,
  }) {
    return Navigator.of(context).push<void>(
      MaterialPageRoute(
        builder: (_) => GlobalSearchScreen(
          groups: groups,
          expenses: expenses,
          payments: payments,
          onUpdateGroup: onUpdateGroup,
          onDeleteExpense: onDeleteExpense,
          onUpdatePayment: onUpdatePayment,
        ),
      ),
    );
  }

  @override
  State<GlobalSearchScreen> createState() => _GlobalSearchScreenState();
}

class _GlobalSearchScreenState extends State<GlobalSearchScreen> {
  final _searchUseCase = const GlobalSearchUseCase();
  final _searchController = TextEditingController();
  SearchFilterCriteria _criteria = const SearchFilterCriteria();

  late List<ExpenseGroup> _groups = widget.groups;
  late List<ExpenseEntry> _expenses = widget.expenses;
  late List<PaymentRecord> _payments = widget.payments;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  String _scopeLabel(SearchEntityType type) => switch (type) {
        SearchEntityType.all => 'All',
        SearchEntityType.group => 'Groups',
        SearchEntityType.member => 'Members',
        SearchEntityType.expense => 'Expenses',
        SearchEntityType.transaction => 'Transactions',
      };

  void _resetAll() {
    _searchController.clear();
    setState(() => _criteria = const SearchFilterCriteria());
  }

  Future<void> _openFilterSheet(
    List<String> categories,
    List<String> statuses,
  ) async {
    final updated = await SearchFilterSheet.show(
      context,
      initialCriteria: _criteria,
      categories: categories,
      statuses: statuses,
    );
    if (updated != null && mounted) {
      setState(() => _criteria = updated);
    }
  }

  Future<void> _openResult(GlobalSearchResult result) async {
    if (result.group != null) {
      await GroupDetailsSheet.show(
        context,
        result.group!,
        onGroupUpdated: (updated) async {
          setState(() {
            _groups = _groups
                .map((g) => g.id == updated.id ? updated : g)
                .toList();
          });
          await widget.onUpdateGroup?.call(updated);
        },
      );
      return;
    }

    if (result.expense != null) {
      await ExpenseDetailsSheet.show(
        context,
        result.expense!,
        onDelete: widget.onDeleteExpense != null
            ? () async {
                setState(() {
                  _expenses = _expenses
                      .where((e) => e.id != result.expense!.id)
                      .toList();
                });
                await widget.onDeleteExpense!(result.expense!);
              }
            : null,
      );
      return;
    }

    if (result.payment != null && widget.onUpdatePayment != null) {
      final confirmed = await PaymentConfirmationSheet.show(
        context,
        record: result.payment!,
        markAsPaid: !result.payment!.isPaid,
      );
      if (confirmed != null && mounted) {
        setState(() {
          _payments = _payments
              .map((p) => p.id == confirmed.id ? confirmed : p)
              .toList();
        });
        await widget.onUpdatePayment!(confirmed);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final paddingH = Responsive.horizontalPadding(context);

    final index = _searchUseCase.buildIndex(
      groups: _groups,
      expenses: _expenses,
      payments: _payments,
    );
    final categories = _searchUseCase.extractCategories(index);
    final statuses = _searchUseCase.extractStatuses(index);
    final filtered = _searchUseCase.applyFilters(
      items: index,
      criteria: _criteria,
    );
    final activeCount = _criteria.activeFilterCount;

    return Scaffold(
      appBar: AppBar(
        title: const Text(AppStrings.globalSearchTitle),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: AppSpacing.sm),
            child: IconButton.filledTonal(
              tooltip: AppStrings.filtersLabel,
              onPressed: () => _openFilterSheet(categories, statuses),
              icon: Badge.count(
                count: activeCount,
                isLabelVisible: activeCount > 0,
                child: const Icon(Icons.tune_rounded),
              ),
            ),
          ),
        ],
      ),
      body: ResponsiveContainer(
        maxWidth: 720,
        child: Column(
          children: [
            // Search bar
            Padding(
              padding: EdgeInsets.fromLTRB(
                paddingH,
                AppSpacing.xs,
                paddingH,
                AppSpacing.sm,
              ),
              child: TextField(
                controller: _searchController,
                onChanged: (value) => setState(
                  () => _criteria = _criteria.copyWith(query: value),
                ),
                decoration: InputDecoration(
                  hintText: AppStrings.globalSearchHint,
                  prefixIcon: const Icon(Icons.search_rounded),
                  suffixIcon: _criteria.query.isNotEmpty
                      ? IconButton(
                          tooltip: AppStrings.clearFilter,
                          onPressed: () {
                            _searchController.clear();
                            setState(
                              () => _criteria = _criteria.copyWith(query: ''),
                            );
                          },
                          icon: const Icon(Icons.close_rounded),
                        )
                      : null,
                ),
              ),
            ),

            // Entity type scope bar
            SizedBox(
              height: 44,
              child: ListView(
                scrollDirection: Axis.horizontal,
                padding: EdgeInsets.symmetric(horizontal: paddingH),
                children: [
                  for (final type in SearchEntityType.values) ...[
                    FilterChip(
                      selected: _criteria.entityType == type,
                      label: Text(_scopeLabel(type)),
                      onSelected: (_) => setState(
                        () => _criteria = _criteria.copyWith(entityType: type),
                      ),
                    ),
                    if (type != SearchEntityType.values.last)
                      const SizedBox(width: AppSpacing.sm),
                  ],
                ],
              ),
            ),

            // Active facet pills bar + result count
            Padding(
              padding: EdgeInsets.fromLTRB(
                paddingH,
                AppSpacing.sm,
                paddingH,
                AppSpacing.xs,
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      '${filtered.length} ${filtered.length == 1 ? 'result' : 'results'}',
                      style: theme.textTheme.labelMedium?.copyWith(
                        color: colors.onSurfaceVariant,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  if (_criteria.hasAnyFilter)
                    TextButton(
                      onPressed: _resetAll,
                      style: TextButton.styleFrom(
                        visualDensity: VisualDensity.compact,
                      ),
                      child: const Text(AppStrings.resetFiltersCta),
                    ),
                ],
              ),
            ),

            if (activeCount > 0)
              SizedBox(
                height: 40,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  padding: EdgeInsets.symmetric(horizontal: paddingH),
                  children: [
                    if (_criteria.datePreset != DateRangePreset.all) ...[
                      InputChip(
                        label: Text(
                          SearchFilterSheet.dateLabel(_criteria.datePreset),
                        ),
                        onDeleted: () => setState(
                          () => _criteria = _criteria.copyWith(
                            datePreset: DateRangePreset.all,
                          ),
                        ),
                      ),
                      const SizedBox(width: AppSpacing.xs),
                    ],
                    if (_criteria.amountPreset != AmountRangePreset.all) ...[
                      InputChip(
                        label: Text(
                          SearchFilterSheet.amountLabel(_criteria.amountPreset),
                        ),
                        onDeleted: () => setState(
                          () => _criteria = _criteria.copyWith(
                            amountPreset: AmountRangePreset.all,
                          ),
                        ),
                      ),
                      const SizedBox(width: AppSpacing.xs),
                    ],
                    if (_criteria.category != null) ...[
                      InputChip(
                        label: Text(_criteria.category!),
                        onDeleted: () => setState(
                          () => _criteria =
                              _criteria.copyWith(clearCategory: true),
                        ),
                      ),
                      const SizedBox(width: AppSpacing.xs),
                    ],
                    if (_criteria.status != null)
                      InputChip(
                        label: Text(_criteria.status!),
                        onDeleted: () => setState(
                          () => _criteria =
                              _criteria.copyWith(clearStatus: true),
                        ),
                      ),
                  ],
                ),
              ),

            const SizedBox(height: AppSpacing.xs),

            // Results list
            Expanded(
              child: filtered.isEmpty
                  ? EmptyStateView(
                      icon: Icons.search_off_rounded,
                      title: AppStrings.noSearchResultsTitle,
                      message: AppStrings.noSearchResultsMessage,
                      actionLabel: AppStrings.resetFiltersCta,
                      onAction: _resetAll,
                    )
                  : ListView(
                      padding: EdgeInsets.fromLTRB(
                        paddingH,
                        AppSpacing.xs,
                        paddingH,
                        AppSpacing.xxl,
                      ),
                      children: [
                        AppCard(
                          padding: EdgeInsets.zero,
                          child: Column(
                            children: [
                              for (var i = 0; i < filtered.length; i++) ...[
                                SearchResultTile(
                                  result: filtered[i],
                                  onTap: () => _openResult(filtered[i]),
                                ),
                                if (i < filtered.length - 1)
                                  const Divider(height: 1, indent: 70),
                              ],
                            ],
                          ),
                        ),
                      ],
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
