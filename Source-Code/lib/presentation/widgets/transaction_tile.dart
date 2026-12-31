import 'package:material_ui/material_ui.dart';

import '../../core/constants/app_spacing.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/currency_formatter.dart';
import '../../domain/entities/transaction_item.dart';
import '../utils/expense_style.dart';
import 'category_icon_badge.dart';

/// Unified row widget displaying an expense or payment record with its date,
/// category pill, status badge, group, and formatted amount.
class TransactionTile extends StatelessWidget {
  const TransactionTile({
    super.key,
    required this.item,
    required this.onTap,
  });

  final TransactionItem item;
  final VoidCallback onTap;

  static String statusLabel(TransactionStatus status) => switch (status) {
        TransactionStatus.settled => 'Settled',
        TransactionStatus.paid => 'Paid',
        TransactionStatus.pending => 'Pending',
      };

  static Color statusColor(TransactionStatus status, Brightness brightness) =>
      switch (status) {
        TransactionStatus.settled => AppColors.settled,
        TransactionStatus.paid => AppColors.positiveFor(brightness),
        TransactionStatus.pending => AppColors.accent,
      };

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final brightness = theme.brightness;

    final amountColor = item.isCredit
        ? AppColors.positiveFor(brightness)
        : AppColors.negativeFor(brightness);
    final amountText =
        '${item.isCredit ? '+' : '-'}${CurrencyFormatter.format(item.amount)}';

    final IconData icon;
    final Color tint;
    if (item.expense != null) {
      icon = ExpenseStyle.categoryIcon(item.expense!.category);
      tint = ExpenseStyle.categoryColor(item.expense!.category);
    } else {
      icon = item.status == TransactionStatus.paid
          ? Icons.verified_rounded
          : Icons.hourglass_bottom_rounded;
      tint = statusColor(item.status, brightness);
    }

    final badgeColor = statusColor(item.status, brightness);

    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.lg,
          vertical: AppSpacing.md,
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            CategoryIconBadge(
              icon: icon,
              color: tint,
              size: 44,
              iconSize: 21,
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '${item.groupName} • ${item.subtitle}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: colors.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  Wrap(
                    spacing: AppSpacing.xs,
                    runSpacing: AppSpacing.xs,
                    children: [
                      _Pill(
                        label: item.categoryLabel,
                        color: tint,
                      ),
                      _Pill(
                        label: statusLabel(item.status),
                        color: badgeColor,
                      ),
                    ],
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
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  ExpenseStyle.formatDate(item.date, relative: true),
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

class _Pill extends StatelessWidget {
  const _Pill({required this.label, required this.color});

  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(AppSpacing.radiusPill),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: color,
          fontSize: 10.5,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}
