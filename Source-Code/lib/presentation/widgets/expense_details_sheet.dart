import 'package:material_ui/material_ui.dart';

import '../../core/constants/app_spacing.dart';
import '../../core/constants/app_strings.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/currency_formatter.dart';
import '../../domain/entities/expense_entry.dart';
import '../utils/expense_style.dart';
import 'category_icon_badge.dart';
import 'expense_split_section.dart';

/// Modal bottom sheet displaying full metadata for a saved expense entry.
class ExpenseDetailsSheet extends StatelessWidget {
  const ExpenseDetailsSheet({
    super.key,
    required this.expense,
    this.onDelete,
  });

  final ExpenseEntry expense;
  final VoidCallback? onDelete;

  static Future<void> show(
    BuildContext context,
    ExpenseEntry expense, {
    VoidCallback? onDelete,
  }) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (_) => ExpenseDetailsSheet(
        expense: expense,
        onDelete: onDelete,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final brightness = theme.brightness;
    final tint = ExpenseStyle.categoryColor(expense.category);
    final amountColor = expense.isPaidByYou || expense.isSettlement
        ? AppColors.positiveFor(brightness)
        : AppColors.negativeFor(brightness);

    return ConstrainedBox(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.sizeOf(context).height * 0.85,
      ),
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.xl,
          AppSpacing.sm,
          AppSpacing.xl,
          AppSpacing.xxl,
        ),
        child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              CategoryIconBadge(
                icon: ExpenseStyle.categoryIcon(expense.category),
                color: tint,
                size: 52,
                iconSize: 26,
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(expense.title, style: theme.textTheme.titleLarge),
                    const SizedBox(height: 2),
                    Text(
                      '${ExpenseStyle.categoryLabel(expense.category)} • ${expense.id}',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: colors.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.lg),
          Container(
            padding: const EdgeInsets.all(AppSpacing.lg),
            decoration: BoxDecoration(
              color: amountColor.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        AppStrings.expenseAmountLabel,
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: colors.onSurfaceVariant,
                        ),
                      ),
                      Text(
                        CurrencyFormatter.format(expense.amount),
                        style: theme.textTheme.headlineSmall?.copyWith(
                          color: amountColor,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ],
                  ),
                ),
                Chip(
                  avatar: Icon(
                    ExpenseStyle.paymentModeIcon(expense.paymentMode),
                    size: 16,
                  ),
                  label: Text(
                    ExpenseStyle.paymentModeLabel(expense.paymentMode),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          _DetailRow(
            icon: Icons.person_outline_rounded,
            label: AppStrings.paidByLabel,
            value: expense.payerName,
          ),
          const SizedBox(height: AppSpacing.sm),
          _DetailRow(
            icon: Icons.groups_outlined,
            label: 'Group',
            value: expense.groupName,
          ),
          const SizedBox(height: AppSpacing.sm),
          _DetailRow(
            icon: Icons.calendar_today_rounded,
            label: AppStrings.expenseDateLabel,
            value: ExpenseStyle.formatDate(expense.date),
          ),
          if (expense.description.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.lg),
            Text(
              AppStrings.expenseDescriptionLabel,
              style: theme.textTheme.labelLarge,
            ),
            const SizedBox(height: AppSpacing.xs),
            Text(
              expense.description,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: colors.onSurfaceVariant,
              ),
            ),
          ],
          if (expense.shares.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.lg),
            Row(
              children: [
                Expanded(
                  child: Text(
                    'Split breakdown',
                    style: theme.textTheme.labelLarge,
                  ),
                ),
                Chip(
                  avatar: Icon(
                    ExpenseStyle.splitMethodIcon(expense.splitMethod),
                    size: 15,
                  ),
                  label: Text(
                    ExpenseStyle.splitMethodLabel(expense.splitMethod),
                  ),
                  visualDensity: VisualDensity.compact,
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.sm),
            SplitShareBreakdown(shares: expense.shares),
          ],
          if (onDelete != null) ...[
            const SizedBox(height: AppSpacing.xl),
            OutlinedButton.icon(
              onPressed: () {
                Navigator.of(context).pop();
                onDelete?.call();
              },
              icon: Icon(Icons.delete_outline_rounded, color: colors.error),
              label: Text(
                AppStrings.deleteExpense,
                style: TextStyle(color: colors.error),
              ),
            ),
          ],
        ],
      ),
    ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  const _DetailRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    return Row(
      children: [
        Icon(icon, size: 18, color: colors.onSurfaceVariant),
        const SizedBox(width: AppSpacing.sm),
        Text(
          '$label:',
          style: theme.textTheme.bodyMedium?.copyWith(
            color: colors.onSurfaceVariant,
          ),
        ),
        const SizedBox(width: AppSpacing.sm),
        Expanded(
          child: Text(
            value,
            textAlign: TextAlign.end,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.bodyMedium?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }
}
