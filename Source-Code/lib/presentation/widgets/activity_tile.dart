import 'package:material_ui/material_ui.dart';

import '../../core/constants/app_spacing.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/currency_formatter.dart';
import '../../domain/entities/expense_entry.dart';
import '../utils/expense_style.dart';
import 'category_icon_badge.dart';

/// Clean row component representing a single saved expense or settlement entry.
class ActivityTile extends StatelessWidget {
  const ActivityTile({
    super.key,
    required this.activity,
    required this.onTap,
  });

  final ExpenseEntry activity;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final brightness = theme.brightness;

    final isCredit = activity.isPaidByYou || activity.isSettlement;
    final amountText = isCredit
        ? '+${CurrencyFormatter.format(activity.amount)}'
        : '-${CurrencyFormatter.format(activity.amount)}';
    final amountColor = isCredit
        ? AppColors.positiveFor(brightness)
        : AppColors.negativeFor(brightness);

    final payerSummary = activity.isPaidByYou
        ? 'You paid'
        : '${activity.payerName} paid';
    final modeLabel = ExpenseStyle.paymentModeLabel(activity.paymentMode);

    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.lg,
          vertical: AppSpacing.md,
        ),
        child: Row(
          children: [
            CategoryIconBadge(
              icon: ExpenseStyle.categoryIcon(activity.category),
              color: ExpenseStyle.categoryColor(activity.category),
              size: 44,
              iconSize: 21,
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    activity.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xxs),
                  Text(
                    '${activity.groupName} • $payerSummary • $modeLabel',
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
                Text(
                  amountText,
                  style: theme.textTheme.labelLarge?.copyWith(
                    color: amountColor,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: AppSpacing.xxs),
                Text(
                  ExpenseStyle.formatDate(activity.date, relative: true),
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: colors.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
