import 'package:material_ui/material_ui.dart';

import '../../../core/constants/app_spacing.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/currency_formatter.dart';
import '../../../core/utils/responsive.dart';
import '../../models/preview_data.dart';
import '../../widgets/activity_tile.dart';
import '../../widgets/app_card.dart';
import '../../widgets/empty_state_view.dart';
import '../../widgets/section_header.dart';
import '../../widgets/splitra_app_bar.dart';
import '../../widgets/summary_stat_card.dart';

enum _ActivityFilter { all, expenses, settled }

/// Displays categorized shared expenses and settlement activity with summary stats.
class ActivityScreen extends StatefulWidget {
  const ActivityScreen({super.key});

  @override
  State<ActivityScreen> createState() => _ActivityScreenState();
}

class _ActivityScreenState extends State<ActivityScreen> {
  _ActivityFilter _filter = _ActivityFilter.all;

  List<ActivityPreview> get _filteredActivities {
    return PreviewData.activities.where((item) {
      return switch (_filter) {
        _ActivityFilter.all => true,
        _ActivityFilter.expenses => !item.isSettlement,
        _ActivityFilter.settled => item.isSettlement,
      };
    }).toList();
  }

  void _showPreviewNotice() {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        const SnackBar(content: Text(AppStrings.comingSoonMessage)),
      );
  }

  String _labelFor(_ActivityFilter filter) => switch (filter) {
        _ActivityFilter.all => 'All',
        _ActivityFilter.expenses => 'Expenses',
        _ActivityFilter.settled => 'Settled',
      };

  @override
  Widget build(BuildContext context) {
    final paddingH = Responsive.horizontalPadding(context);
    final items = _filteredActivities;
    final recent = items.where((e) => e.isRecent).toList();
    final earlier = items.where((e) => !e.isRecent).toList();

    return Scaffold(
      appBar: const SplitraAppBar(
        title: AppStrings.navActivity,
        subtitle: AppStrings.activitySummary,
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
                    value: CurrencyFormatter.format(
                      PreviewData.monthlySplit,
                      decimals: 0,
                    ),
                    icon: Icons.pie_chart_rounded,
                    accentColor: AppColors.primarySeed,
                  ),
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: SummaryStatCard(
                    label: AppStrings.settlementsLabel,
                    value: '${PreviewData.settlementsCount}',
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
                _ActivityCardGroup(items: recent, onTap: _showPreviewNotice),
                const SizedBox(height: AppSpacing.xl),
              ],
              if (earlier.isNotEmpty) ...[
                const SectionHeader(title: AppStrings.earlier),
                const SizedBox(height: AppSpacing.sm),
                _ActivityCardGroup(items: earlier, onTap: _showPreviewNotice),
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

  final List<ActivityPreview> items;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: EdgeInsets.zero,
      child: Column(
        children: [
          for (var i = 0; i < items.length; i++) ...[
            ActivityTile(activity: items[i], onTap: onTap),
            if (i < items.length - 1) const Divider(height: 1, indent: 72),
          ],
        ],
      ),
    );
  }
}
