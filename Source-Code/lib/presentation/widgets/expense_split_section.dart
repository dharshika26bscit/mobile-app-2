import 'package:material_ui/material_ui.dart';

import '../../core/constants/app_constants.dart';
import '../../core/constants/app_spacing.dart';
import '../../core/constants/app_strings.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/currency_formatter.dart';
import '../../domain/entities/expense_split.dart';
import '../../domain/usecases/calculate_expense_split.dart';
import 'app_card.dart';

/// Interactive card letting users split an expense equally, by custom amounts,
/// or by percentages while displaying every member's live share clearly.
class ExpenseSplitSection extends StatelessWidget {
  const ExpenseSplitSection({
    super.key,
    required this.members,
    required this.includedMembers,
    required this.method,
    required this.result,
    required this.customControllers,
    required this.percentControllers,
    required this.onMethodChanged,
    required this.onToggleMember,
    required this.onValueChanged,
    required this.onAutoBalance,
  });

  final List<String> members;
  final Set<String> includedMembers;
  final SplitMethod method;
  final SplitCalculationResult result;
  final Map<String, TextEditingController> customControllers;
  final Map<String, TextEditingController> percentControllers;
  final ValueChanged<SplitMethod> onMethodChanged;
  final ValueChanged<String> onToggleMember;
  final VoidCallback onValueChanged;
  final VoidCallback onAutoBalance;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final brightness = theme.brightness;
    final statusColor = result.isValid
        ? AppColors.positiveFor(brightness)
        : AppColors.negativeFor(brightness);

    return AppCard(
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  AppStrings.splitTypeLabel,
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              if (method != SplitMethod.equal)
                TextButton.icon(
                  onPressed: onAutoBalance,
                  icon: const Icon(Icons.auto_fix_high_rounded, size: 16),
                  label: const Text('Even out'),
                  style: TextButton.styleFrom(
                    visualDensity: VisualDensity.compact,
                  ),
                ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          SizedBox(
            width: double.infinity,
            child: SegmentedButton<SplitMethod>(
              segments: const [
                ButtonSegment(
                  value: SplitMethod.equal,
                  icon: Icon(Icons.balance_rounded, size: 17),
                  label: Text(AppStrings.splitEqually),
                ),
                ButtonSegment(
                  value: SplitMethod.custom,
                  icon: Icon(Icons.pin_rounded, size: 17),
                  label: Text('Custom'),
                ),
                ButtonSegment(
                  value: SplitMethod.percentage,
                  icon: Icon(Icons.percent_rounded, size: 17),
                  label: Text(AppStrings.splitPercent),
                ),
              ],
              selected: {method},
              onSelectionChanged: (selection) {
                onMethodChanged(selection.first);
              },
            ),
          ),
          const SizedBox(height: AppSpacing.md),

          // Per-member controls and live calculated shares.
          for (var i = 0; i < members.length; i++) ...[
            _MemberSplitRow(
              name: members[i],
              included: includedMembers.contains(members[i]),
              method: method,
              share: _findShare(members[i]),
              controller: method == SplitMethod.custom
                  ? customControllers[members[i]]
                  : method == SplitMethod.percentage
                      ? percentControllers[members[i]]
                      : null,
              onToggle: () => onToggleMember(members[i]),
              onChanged: (_) => onValueChanged(),
            ),
            if (i < members.length - 1) const SizedBox(height: AppSpacing.sm),
          ],

          const SizedBox(height: AppSpacing.md),

          // Allocation status banner.
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.md,
              vertical: AppSpacing.sm,
            ),
            decoration: BoxDecoration(
              color: statusColor.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
            ),
            child: Row(
              children: [
                Icon(
                  result.isValid
                      ? Icons.check_circle_rounded
                      : Icons.error_outline_rounded,
                  size: 16,
                  color: statusColor,
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: Text(
                    result.isValid
                        ? 'Allocated ${CurrencyFormatter.format(result.allocatedAmount)} (${result.allocatedPercent.toStringAsFixed(0)}%)'
                        : (result.errorMessage ?? 'Check split values'),
                    style: theme.textTheme.labelMedium?.copyWith(
                      color: statusColor,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
          ),
          if (result.shares.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.sm),
            Text(
              '${result.shares.length} ${result.shares.length == 1 ? 'member' : 'members'} included in this split',
              textAlign: TextAlign.center,
              style: theme.textTheme.labelSmall?.copyWith(
                color: colors.onSurfaceVariant,
              ),
            ),
          ],
        ],
      ),
    );
  }

  MemberSplitShare? _findShare(String name) {
    for (final share in result.shares) {
      if (share.memberName == name) return share;
    }
    return null;
  }
}

class _MemberSplitRow extends StatelessWidget {
  const _MemberSplitRow({
    required this.name,
    required this.included,
    required this.method,
    required this.share,
    required this.controller,
    required this.onToggle,
    required this.onChanged,
  });

  final String name;
  final bool included;
  final SplitMethod method;
  final MemberSplitShare? share;
  final TextEditingController? controller;
  final VoidCallback onToggle;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final pct = share?.percentage ?? 0.0;
    final amount = share?.amount ?? 0.0;

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.sm,
        vertical: AppSpacing.xs + 2,
      ),
      decoration: BoxDecoration(
        color: included
            ? colors.surfaceContainerHighest.withValues(alpha: 0.35)
            : Colors.transparent,
        borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
        border: Border.all(
          color: colors.outlineVariant.withValues(alpha: included ? 0.8 : 0.4),
        ),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Checkbox(
                value: included,
                onChanged: (_) => onToggle(),
                visualDensity: VisualDensity.compact,
              ),
              CircleAvatar(
                radius: 14,
                backgroundColor: included
                    ? colors.primaryContainer
                    : colors.surfaceContainerHighest,
                child: Text(
                  name.isNotEmpty ? name[0].toUpperCase() : '?',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                    color: included
                        ? colors.onPrimaryContainer
                        : colors.onSurfaceVariant,
                  ),
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                        color: included
                            ? colors.onSurface
                            : colors.onSurfaceVariant,
                      ),
                    ),
                    if (included)
                      Text(
                        '${CurrencyFormatter.format(amount)} • ${pct.toStringAsFixed(1)}%',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: colors.primary,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                  ],
                ),
              ),
              if (included && method != SplitMethod.equal && controller != null)
                SizedBox(
                  width: 92,
                  child: TextField(
                    controller: controller,
                    keyboardType:
                        const TextInputType.numberWithOptions(decimal: true),
                    textAlign: TextAlign.end,
                    onChanged: onChanged,
                    style: theme.textTheme.bodySmall?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                    decoration: InputDecoration(
                      isDense: true,
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.sm,
                        vertical: AppSpacing.sm,
                      ),
                      prefixText: method == SplitMethod.custom
                          ? AppConstants.defaultCurrencySymbol
                          : null,
                      suffixText:
                          method == SplitMethod.percentage ? '%' : null,
                      hintText: '0',
                    ),
                  ),
                )
              else if (included)
                Padding(
                  padding: const EdgeInsets.only(right: AppSpacing.sm),
                  child: Text(
                    CurrencyFormatter.format(amount),
                    style: theme.textTheme.labelLarge?.copyWith(
                      color: colors.primary,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
            ],
          ),
          if (included && pct > 0)
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.sm,
                AppSpacing.xxs,
                AppSpacing.sm,
                AppSpacing.xxs,
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(999),
                child: LinearProgressIndicator(
                  value: (pct / 100.0).clamp(0.0, 1.0),
                  minHeight: 4,
                  backgroundColor: colors.outlineVariant.withValues(alpha: 0.35),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// Read-only breakdown showing each member's saved share inside details view.
class SplitShareBreakdown extends StatelessWidget {
  const SplitShareBreakdown({
    super.key,
    required this.shares,
  });

  final List<MemberSplitShare> shares;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Column(
      children: [
        for (var i = 0; i < shares.length; i++) ...[
          Row(
            children: [
              CircleAvatar(
                radius: 14,
                backgroundColor: colors.primaryContainer,
                child: Text(
                  shares[i].memberName.isNotEmpty
                      ? shares[i].memberName[0].toUpperCase()
                      : '?',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                    color: colors.onPrimaryContainer,
                  ),
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Flexible(
                          child: Text(
                            shares[i].memberName,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.bodyMedium?.copyWith(
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        const SizedBox(width: AppSpacing.sm),
                        Text(
                          '${CurrencyFormatter.format(shares[i].amount)} (${shares[i].percentage.toStringAsFixed(1)}%)',
                          style: theme.textTheme.labelMedium?.copyWith(
                            color: colors.primary,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(999),
                      child: LinearProgressIndicator(
                        value: (shares[i].percentage / 100.0).clamp(0.0, 1.0),
                        minHeight: 4,
                        backgroundColor:
                            colors.outlineVariant.withValues(alpha: 0.35),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          if (i < shares.length - 1) const SizedBox(height: AppSpacing.sm),
        ],
      ],
    );
  }
}
