import 'package:material_ui/material_ui.dart';

import '../../core/constants/app_spacing.dart';
import '../../core/constants/app_strings.dart';
import '../../domain/entities/search_models.dart';

/// Modal bottom sheet letting users filter global search results by
/// Date, Amount, Category, and Status.
class SearchFilterSheet extends StatefulWidget {
  const SearchFilterSheet({
    super.key,
    required this.initialCriteria,
    required this.categories,
    required this.statuses,
  });

  final SearchFilterCriteria initialCriteria;
  final List<String> categories;
  final List<String> statuses;

  static Future<SearchFilterCriteria?> show(
    BuildContext context, {
    required SearchFilterCriteria initialCriteria,
    required List<String> categories,
    required List<String> statuses,
  }) {
    return showModalBottomSheet<SearchFilterCriteria>(
      context: context,
      isScrollControlled: true,
      builder: (_) => SearchFilterSheet(
        initialCriteria: initialCriteria,
        categories: categories,
        statuses: statuses,
      ),
    );
  }

  static String dateLabel(DateRangePreset preset) => switch (preset) {
        DateRangePreset.all => 'Any time',
        DateRangePreset.today => 'Today',
        DateRangePreset.last7Days => 'Last 7 days',
        DateRangePreset.last30Days => 'Last 30 days',
        DateRangePreset.thisMonth => 'This month',
      };

  static String amountLabel(AmountRangePreset preset) => switch (preset) {
        AmountRangePreset.all => 'Any amount',
        AmountRangePreset.under500 => 'Under ₹500',
        AmountRangePreset.from500To1500 => '₹500 – ₹1,500',
        AmountRangePreset.over1500 => 'Over ₹1,500',
      };

  @override
  State<SearchFilterSheet> createState() => _SearchFilterSheetState();
}

class _SearchFilterSheetState extends State<SearchFilterSheet> {
  late SearchFilterCriteria _draft = widget.initialCriteria;

  void _reset() {
    setState(() {
      _draft = SearchFilterCriteria(
        query: _draft.query,
        entityType: _draft.entityType,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final maxHeight = MediaQuery.sizeOf(context).height * 0.85;

    return ConstrainedBox(
      constraints: BoxConstraints(maxHeight: maxHeight),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.xl,
          AppSpacing.sm,
          AppSpacing.xl,
          AppSpacing.xl,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Icon(Icons.tune_rounded, color: colors.primary),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: Text(
                    AppStrings.filtersLabel,
                    style: theme.textTheme.titleLarge,
                  ),
                ),
                TextButton(
                  onPressed: _reset,
                  child: const Text(AppStrings.resetFiltersCta),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.md),
            Flexible(
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Date filter
                    Text('Date', style: theme.textTheme.labelLarge),
                    const SizedBox(height: AppSpacing.sm),
                    Wrap(
                      spacing: AppSpacing.xs,
                      runSpacing: AppSpacing.xs,
                      children: DateRangePreset.values.map((preset) {
                        return ChoiceChip(
                          selected: _draft.datePreset == preset,
                          label: Text(SearchFilterSheet.dateLabel(preset)),
                          onSelected: (_) => setState(
                            () => _draft = _draft.copyWith(datePreset: preset),
                          ),
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: AppSpacing.lg),

                    // Amount filter
                    Text('Amount', style: theme.textTheme.labelLarge),
                    const SizedBox(height: AppSpacing.sm),
                    Wrap(
                      spacing: AppSpacing.xs,
                      runSpacing: AppSpacing.xs,
                      children: AmountRangePreset.values.map((preset) {
                        return ChoiceChip(
                          selected: _draft.amountPreset == preset,
                          label: Text(SearchFilterSheet.amountLabel(preset)),
                          onSelected: (_) => setState(
                            () =>
                                _draft = _draft.copyWith(amountPreset: preset),
                          ),
                        );
                      }).toList(),
                    ),
                    if (widget.categories.isNotEmpty) ...[
                      const SizedBox(height: AppSpacing.lg),
                      Text('Category', style: theme.textTheme.labelLarge),
                      const SizedBox(height: AppSpacing.sm),
                      Wrap(
                        spacing: AppSpacing.xs,
                        runSpacing: AppSpacing.xs,
                        children: [
                          ChoiceChip(
                            selected: _draft.category == null,
                            label: const Text('All'),
                            onSelected: (_) => setState(
                              () =>
                                  _draft = _draft.copyWith(clearCategory: true),
                            ),
                          ),
                          for (final cat in widget.categories)
                            ChoiceChip(
                              selected: _draft.category == cat,
                              label: Text(cat),
                              onSelected: (_) => setState(
                                () => _draft = _draft.copyWith(category: cat),
                              ),
                            ),
                        ],
                      ),
                    ],
                    if (widget.statuses.isNotEmpty) ...[
                      const SizedBox(height: AppSpacing.lg),
                      Text('Status', style: theme.textTheme.labelLarge),
                      const SizedBox(height: AppSpacing.sm),
                      Wrap(
                        spacing: AppSpacing.xs,
                        runSpacing: AppSpacing.xs,
                        children: [
                          ChoiceChip(
                            selected: _draft.status == null,
                            label: const Text('All'),
                            onSelected: (_) => setState(
                              () => _draft = _draft.copyWith(clearStatus: true),
                            ),
                          ),
                          for (final status in widget.statuses)
                            ChoiceChip(
                              selected: _draft.status == status,
                              label: Text(status),
                              onSelected: (_) => setState(
                                () => _draft = _draft.copyWith(status: status),
                              ),
                            ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            FilledButton.icon(
              onPressed: () => Navigator.of(context).pop(_draft),
              icon: const Icon(Icons.check_rounded),
              label: Text(
                _draft.activeFilterCount > 0
                    ? '${AppStrings.applyFiltersCta} (${_draft.activeFilterCount})'
                    : AppStrings.applyFiltersCta,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
