import 'package:material_ui/material_ui.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/constants/app_spacing.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/responsive.dart';
import '../../models/preview_data.dart';
import '../../widgets/activity_tile.dart';
import '../../widgets/app_card.dart';
import '../../widgets/balance_hero_card.dart';
import '../../widgets/group_preview_card.dart';
import '../../widgets/quick_action_tile.dart';
import '../../widgets/section_header.dart';

/// Polished landing dashboard showing net balance, shortcuts, groups, and activity.
class HomeScreen extends StatelessWidget {
  const HomeScreen({
    super.key,
    required this.onOpenGroups,
    required this.onOpenActivity,
    required this.onQuickAddExpense,
  });

  final VoidCallback onOpenGroups;
  final VoidCallback onOpenActivity;
  final VoidCallback onQuickAddExpense;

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
        onTap: onOpenGroups,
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

    final featuredGroups = PreviewData.groups.take(2).toList();
    final recentActivities = PreviewData.activities.take(3).toList();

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
                Container(
                  width: 42,
                  height: 42,
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [AppColors.primaryDeep, AppColors.secondary],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
                  ),
                  child: const Icon(
                    Icons.call_split_rounded,
                    color: Colors.white,
                    size: 22,
                  ),
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        AppConstants.appName,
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
                  onPressed: () =>
                      _showPreviewNotice(context, 'All caught up! No new alerts.'),
                  icon: const Icon(Icons.notifications_none_rounded),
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
                      onTap: onOpenGroups,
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
                      onTap: onOpenActivity,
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
