import 'package:material_ui/material_ui.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/constants/app_spacing.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/currency_formatter.dart';
import '../../widgets/app_button.dart';
import '../../widgets/app_card.dart';
import '../../widgets/section_header.dart';
import '../../widgets/summary_stat_card.dart';

/// Landing dashboard screen showing balance overview and quick actions.
class HomeScreen extends StatelessWidget {
  const HomeScreen({
    super.key,
    required this.onOpenGroups,
    required this.onOpenActivity,
  });

  final VoidCallback onOpenGroups;
  final VoidCallback onOpenActivity;

  void _showComingSoon(BuildContext context) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        const SnackBar(content: Text(AppStrings.comingSoonMessage)),
      );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.xl,
          AppSpacing.lg,
          AppSpacing.xl,
          AppSpacing.xxl,
        ),
        children: [
          Text(AppConstants.appName, style: theme.textTheme.headlineMedium),
          const SizedBox(height: AppSpacing.xs),
          Text(
            AppConstants.appTagline,
            style: theme.textTheme.titleMedium?.copyWith(
              color: colors.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: AppSpacing.xl),
          Container(
            padding: const EdgeInsets.all(AppSpacing.xl),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [colors.primary, AppColors.secondary],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(AppSpacing.radiusXl),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  AppStrings.netBalance.toUpperCase(),
                  style: theme.textTheme.labelMedium?.copyWith(
                    color: Colors.white70,
                    letterSpacing: 1.0,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: AppSpacing.sm),
                Text(
                  CurrencyFormatter.format(0),
                  style: theme.textTheme.displaySmall?.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: AppSpacing.sm),
                Text(
                  AppStrings.welcomeSubtitle,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: Colors.white.withValues(alpha: 0.9),
                  ),
                ),
                const SizedBox(height: AppSpacing.lg),
                FilledButton.icon(
                  onPressed: onOpenGroups,
                  style: FilledButton.styleFrom(
                    backgroundColor: Colors.white,
                    foregroundColor: colors.primary,
                  ),
                  icon: const Icon(Icons.group_add_rounded),
                  label: const Text(AppStrings.getStartedCta),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.xxl),
          SectionHeader(title: AppStrings.balanceOverview),
          const SizedBox(height: AppSpacing.sm),
          Row(
            children: [
              Expanded(
                child: SummaryStatCard(
                  label: AppStrings.youAreOwed,
                  value: CurrencyFormatter.format(0),
                  icon: Icons.south_west_rounded,
                  accentColor: AppColors.positive,
                ),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: SummaryStatCard(
                  label: AppStrings.youOwe,
                  value: CurrencyFormatter.format(0),
                  icon: Icons.north_east_rounded,
                  accentColor: AppColors.negative,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.xxl),
          SectionHeader(
            title: AppStrings.quickActions,
            actionLabel: AppStrings.viewGroups,
            onAction: onOpenGroups,
          ),
          const SizedBox(height: AppSpacing.sm),
          AppCard(
            child: Column(
              children: [
                AppButton(
                  label: AppStrings.createGroup,
                  icon: Icons.groups_rounded,
                  expand: true,
                  onPressed: onOpenGroups,
                ),
                const SizedBox(height: AppSpacing.md),
                AppButton(
                  label: AppStrings.addExpense,
                  icon: Icons.receipt_long_rounded,
                  variant: AppButtonVariant.secondary,
                  expand: true,
                  onPressed: () => _showComingSoon(context),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.xxl),
          SectionHeader(
            title: AppStrings.navActivity,
            actionLabel: 'See all',
            onAction: onOpenActivity,
          ),
          const SizedBox(height: AppSpacing.sm),
          AppCard(
            onTap: onOpenActivity,
            child: Row(
              children: [
                CircleAvatar(
                  backgroundColor: colors.primaryContainer,
                  foregroundColor: colors.primary,
                  child: const Icon(Icons.history_rounded),
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        AppStrings.noActivityTitle,
                        style: theme.textTheme.titleMedium,
                      ),
                      const SizedBox(height: 2),
                      Text(
                        AppStrings.noActivityMessage,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: colors.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
