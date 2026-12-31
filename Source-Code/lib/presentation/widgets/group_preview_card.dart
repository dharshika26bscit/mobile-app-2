import 'package:material_ui/material_ui.dart';

import '../../core/constants/app_spacing.dart';
import '../../core/constants/app_strings.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/currency_formatter.dart';
import '../models/preview_data.dart';
import 'app_card.dart';
import 'category_icon_badge.dart';

/// Rounded card summarizing a shared expense group and its net balance.
class GroupPreviewCard extends StatelessWidget {
  const GroupPreviewCard({
    super.key,
    required this.group,
    required this.onTap,
  });

  final GroupPreview group;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final brightness = theme.brightness;

    final (statusText, statusColor) = switch (group.balance) {
      > 0 => (
          '+${CurrencyFormatter.format(group.balance)}',
          AppColors.positiveFor(brightness),
        ),
      < 0 => (
          CurrencyFormatter.format(group.balance),
          AppColors.negativeFor(brightness),
        ),
      _ => (AppStrings.settledBadge, colors.onSurfaceVariant),
    };

    final subStatus = switch (group.balance) {
      > 0 => AppStrings.youAreOwed,
      < 0 => AppStrings.youOwe,
      _ => 'All clear',
    };

    return AppCard(
      onTap: onTap,
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Row(
        children: [
          CategoryIconBadge(
            icon: group.icon,
            color: group.tint,
            size: 48,
            iconSize: 24,
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  group.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.titleMedium,
                ),
                const SizedBox(height: AppSpacing.xxs),
                Text(
                  '${group.memberCount} members • ${group.lastUpdated}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: colors.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.sm,
                  vertical: AppSpacing.xs,
                ),
                decoration: BoxDecoration(
                  color: statusColor.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(AppSpacing.radiusPill),
                ),
                child: Text(
                  statusText,
                  style: theme.textTheme.labelMedium?.copyWith(
                    color: statusColor,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.xxs),
              Text(
                subStatus,
                style: theme.textTheme.labelSmall?.copyWith(
                  color: colors.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
