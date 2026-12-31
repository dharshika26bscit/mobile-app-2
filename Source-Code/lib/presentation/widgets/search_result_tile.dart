import 'package:material_ui/material_ui.dart';

import '../../core/constants/app_spacing.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/currency_formatter.dart';
import '../../domain/entities/search_models.dart';
import '../utils/expense_style.dart';
import 'category_icon_badge.dart';

/// Clean row rendering any result from Splitra's unified global search index.
class SearchResultTile extends StatelessWidget {
  const SearchResultTile({
    super.key,
    required this.result,
    required this.onTap,
  });

  final GlobalSearchResult result;
  final VoidCallback onTap;

  static String typeLabel(SearchEntityType type) => switch (type) {
        SearchEntityType.all => 'All',
        SearchEntityType.group => 'Group',
        SearchEntityType.member => 'Member',
        SearchEntityType.expense => 'Expense',
        SearchEntityType.transaction => 'Transaction',
      };

  static IconData typeIcon(SearchEntityType type) => switch (type) {
        SearchEntityType.all => Icons.search_rounded,
        SearchEntityType.group => Icons.groups_rounded,
        SearchEntityType.member => Icons.person_rounded,
        SearchEntityType.expense => Icons.receipt_long_rounded,
        SearchEntityType.transaction => Icons.payments_rounded,
      };

  static Color typeColor(SearchEntityType type) => switch (type) {
        SearchEntityType.all => AppColors.primarySeed,
        SearchEntityType.group => AppColors.travel,
        SearchEntityType.member => AppColors.home,
        SearchEntityType.expense => AppColors.food,
        SearchEntityType.transaction => AppColors.primarySeed,
      };

  static Color _statusColor(String status, Brightness brightness) {
    final normalized = status.toLowerCase();
    if (normalized == 'paid' ||
        normalized == 'settled' ||
        normalized == 'active') {
      return AppColors.positiveFor(brightness);
    }
    if (normalized == 'pending') return AppColors.accent;
    if (normalized == 'rejected') return AppColors.negativeFor(brightness);
    return AppColors.neutral;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final brightness = theme.brightness;
    final tint = typeColor(result.type);
    final sColor = _statusColor(result.statusLabel, brightness);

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
              icon: typeIcon(result.type),
              color: tint,
              size: 42,
              iconSize: 20,
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    result.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    result.subtitle,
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
                      _ResultPill(
                        label: typeLabel(result.type),
                        color: tint,
                      ),
                      _ResultPill(
                        label: result.categoryLabel,
                        color: colors.secondary,
                      ),
                      _ResultPill(
                        label: result.statusLabel,
                        color: sColor,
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
                if (result.amount != null)
                  Text(
                    CurrencyFormatter.format(result.amount!),
                    style: theme.textTheme.labelLarge?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                const SizedBox(height: 2),
                Text(
                  ExpenseStyle.formatDate(result.date, relative: true),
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

class _ResultPill extends StatelessWidget {
  const _ResultPill({required this.label, required this.color});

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
