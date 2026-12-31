import 'package:material_ui/material_ui.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/constants/app_spacing.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/currency_formatter.dart';
import '../../../core/utils/responsive.dart';
import '../../../domain/entities/expense_entry.dart';
import '../../../domain/entities/expense_group.dart';
import '../../models/preview_data.dart';
import '../../widgets/activity_tile.dart';
import '../../widgets/app_card.dart';
import '../../widgets/balance_hero_card.dart';
import '../../widgets/expense_details_sheet.dart';
import '../../widgets/group_details_sheet.dart';
import '../../widgets/group_preview_card.dart';
import '../../widgets/quick_action_tile.dart';
import '../../widgets/section_header.dart';
import '../../widgets/splitra_logo.dart';
import '../../widgets/summary_stat_card.dart';

/// Polished Splitra dashboard displaying net balance, shared expense stats,
/// pending requests, completed payments, quick actions, group summaries,
/// and recent activities.
class HomeScreen extends StatelessWidget {
  const HomeScreen({
    super.key,
    required this.onOpenGroups,
    required this.onOpenActivity,
    required this.onQuickAddExpense,
    required this.onCreateGroup,
    required this.groups,
    required this.expenses,
    this.onUpdateGroup,
    this.userName,
  });

  final VoidCallback onOpenGroups;
  final VoidCallback onOpenActivity;
  final VoidCallback onQuickAddExpense;
  final VoidCallback onCreateGroup;
  final List<ExpenseGroup> groups;
  final List<ExpenseEntry> expenses;
  final Future<void> Function(ExpenseGroup group)? onUpdateGroup;
  final String? userName;

  void _showPreviewNotice(BuildContext context, String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final paddingH = Responsive.horizontalPadding(context);
    final actionColumns = Responsive.quickActionColumns(context);
    final groupColumns = Responsive.gridColumns(context);
    final brightness = theme.brightness;

    final greeting = (userName != null && userName!.trim().isNotEmpty)
        ? 'Hi, ${userName!.trim()}'
        : AppConstants.appName;

    final quickActions = <Widget>[
      QuickActionTile(
        icon: Icons.add_card_rounded,
        label: AppStrings.addExpense,
        color: AppColors.primarySeed,
        onTap: onQuickAddExpense,
      ),
      QuickActionTile(
        icon: Icons.group_add_rounded,
        label: AppStrings.createGroup,
        color: AppColors.travel,
        onTap: onCreateGroup,
      ),
      QuickActionTile(
        icon: Icons.handshake_rounded,
        label: AppStrings.settleUp,
        color: AppColors.settled,
        onTap: () => _showPreviewNotice(context, AppStrings.comingSoonMessage),
      ),
      QuickActionTile(
        icon: Icons.document_scanner_rounded,
        label: AppStrings.scanBill,
        color: AppColors.accent,
        onTap: () => _showPreviewNotice(context, AppStrings.comingSoonMessage),
      ),
    ];

    final totalExpensesAmount = expenses.fold<double>(
      0,
      (sum, entry) => sum + entry.amount,
    );
    final totalSharedCard = SummaryStatCard(
      label: AppStrings.totalSharedExpenses,
      value: CurrencyFormatter.format(totalExpensesAmount),
      subtitle:
          '${expenses.length} logged • ${groups.length} ${groups.length == 1 ? 'group' : 'groups'}',
      badgeText: 'Live total',
      icon: Icons.account_balance_wallet_rounded,
      accentColor: AppColors.primarySeed,
      onTap: onOpenActivity,
    );
    final pendingRequestsCard = SummaryStatCard(
      label: AppStrings.pendingRequests,
      value: '${PreviewData.pendingRequestsCount} pending',
      subtitle:
          '${CurrencyFormatter.format(PreviewData.pendingRequestsTotal)} awaiting',
      badgeText: 'Action due',
      icon: Icons.hourglass_top_rounded,
      accentColor: AppColors.accent,
      onTap: onOpenActivity,
    );
    final completedPaymentsCard = SummaryStatCard(
      label: AppStrings.completedPayments,
      value: '${PreviewData.completedPaymentsCount} settled',
      subtitle:
          '${CurrencyFormatter.format(PreviewData.completedPaymentsTotal)} cleared',
      badgeText: 'Completed',
      icon: Icons.verified_rounded,
      accentColor: AppColors.positiveFor(brightness),
      onTap: onOpenActivity,
    );

    final featuredGroups = groups;
    final recentActivities = ([...expenses]
          ..sort((a, b) => b.date.compareTo(a.date)))
        .take(3)
        .toList();

    return SafeArea(
      child: ResponsiveContainer(
        child: ListView(
          padding: EdgeInsets.fromLTRB(
            paddingH,
            AppSpacing.lg,
            paddingH,
            100,
          ),
          children: [
            Row(
              children: [
                const SplitraLogo(size: 42, onDark: false, showShadow: false),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        greeting,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.headlineSmall?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      Text(
                        AppStrings.greetingSubtitle,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: colors.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                IconButton.filledTonal(
                  tooltip: AppStrings.notifications,
                  onPressed: () => _showPreviewNotice(
                    context,
                    '${PreviewData.pendingRequestsCount} pending payment requests.',
                  ),
                  icon: Badge.count(
                    count: PreviewData.pendingRequestsCount,
                    child: const Icon(Icons.notifications_none_rounded),
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.xl),
            BalanceHeroCard(
              netBalance: PreviewData.netBalance,
              youAreOwed: PreviewData.totalOwed,
              youOwe: PreviewData.totalYouOwe,
              onAddExpense: onQuickAddExpense,
              onSettleUp: () =>
                  _showPreviewNotice(context, AppStrings.comingSoonMessage),
            ),
            const SizedBox(height: AppSpacing.xxl),
            const SectionHeader(title: AppStrings.overviewStats),
            const SizedBox(height: AppSpacing.sm),
            LayoutBuilder(
              builder: (context, constraints) {
                if (constraints.maxWidth >= 600) {
                  return Row(
                    children: [
                      Expanded(child: totalSharedCard),
                      const SizedBox(width: AppSpacing.md),
                      Expanded(child: pendingRequestsCard),
                      const SizedBox(width: AppSpacing.md),
                      Expanded(child: completedPaymentsCard),
                    ],
                  );
                }
                if (constraints.maxWidth < 330) {
                  return Column(
                    children: [
                      totalSharedCard,
                      const SizedBox(height: AppSpacing.sm),
                      pendingRequestsCard,
                      const SizedBox(height: AppSpacing.sm),
                      completedPaymentsCard,
                    ],
                  );
                }
                return Column(
                  children: [
                    totalSharedCard,
                    const SizedBox(height: AppSpacing.sm),
                    Row(
                      children: [
                        Expanded(child: pendingRequestsCard),
                        const SizedBox(width: AppSpacing.sm),
                        Expanded(child: completedPaymentsCard),
                      ],
                    ),
                  ],
                );
              },
            ),
            const SizedBox(height: AppSpacing.xxl),
            const SectionHeader(title: AppStrings.quickActions),
            const SizedBox(height: AppSpacing.sm),
            _ResponsiveTileGrid(
              columns: actionColumns,
              spacing: AppSpacing.sm,
              children: quickActions,
            ),
            const SizedBox(height: AppSpacing.xxl),
            SectionHeader(
              title: AppStrings.yourGroups,
              actionLabel: AppStrings.seeAll,
              onAction: onOpenGroups,
            ),
            const SizedBox(height: AppSpacing.sm),
            _ResponsiveTileGrid(
              columns: groupColumns,
              spacing: AppSpacing.md,
              children: featuredGroups
                  .map(
                    (group) => GroupPreviewCard(
                      group: group,
                      onTap: () => GroupDetailsSheet.show(
                        context,
                        group,
                        onGroupUpdated: onUpdateGroup,
                      ),
                    ),
                  )
                  .toList(),
            ),
            const SizedBox(height: AppSpacing.xxl),
            SectionHeader(
              title: AppStrings.recentActivity,
              actionLabel: AppStrings.seeAll,
              onAction: onOpenActivity,
            ),
            const SizedBox(height: AppSpacing.sm),
            AppCard(
              padding: EdgeInsets.zero,
              child: Column(
                children: [
                  for (var i = 0; i < recentActivities.length; i++) ...[
                    ActivityTile(
                      activity: recentActivities[i],
                      onTap: () => ExpenseDetailsSheet.show(
                        context,
                        recentActivities[i],
                      ),
                    ),
                    if (i < recentActivities.length - 1)
                      const Divider(height: 1, indent: 72),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Simple non-scrollable responsive grid built with Rows so it lives safely
/// inside a ListView with zero intrinsic-height surprises.
class _ResponsiveTileGrid extends StatelessWidget {
  const _ResponsiveTileGrid({
    required this.columns,
    required this.spacing,
    required this.children,
  });

  final int columns;
  final double spacing;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final rows = <Widget>[];
    for (var i = 0; i < children.length; i += columns) {
      final rowChildren = <Widget>[];
      for (var c = 0; c < columns; c++) {
        final idx = i + c;
        rowChildren.add(
          Expanded(
            child: idx < children.length
                ? children[idx]
                : const SizedBox.shrink(),
          ),
        );
        if (c < columns - 1) {
          rowChildren.add(SizedBox(width: spacing));
        }
      }
      rows.add(Row(children: rowChildren));
      if (i + columns < children.length) {
        rows.add(SizedBox(height: spacing));
      }
    }
    return Column(children: rows);
  }
}
