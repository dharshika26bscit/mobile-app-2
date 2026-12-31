import 'package:material_ui/material_ui.dart';

import '../../core/constants/app_spacing.dart';
import '../../core/constants/app_strings.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/currency_formatter.dart';
import '../../domain/entities/payment_record.dart';
import '../utils/expense_style.dart';
import 'app_card.dart';

/// Card displaying a member's contribution, remaining balance, Paid / Not paid
/// status pill, and confirmation action button.
class PaymentMemberTile extends StatelessWidget {
  const PaymentMemberTile({
    super.key,
    required this.record,
    required this.onTogglePaid,
  });

  final PaymentRecord record;
  final VoidCallback onTogglePaid;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final brightness = theme.brightness;
    final isPaid = record.isPaid;

    final statusColor = isPaid
        ? AppColors.positiveFor(brightness)
        : AppColors.negativeFor(brightness);
    final initials = record.memberName.trim().isNotEmpty
        ? record.memberName.trim()[0].toUpperCase()
        : '?';

    final detailText = isPaid
        ? [
            if (record.paymentMethod != null) record.paymentMethod!,
            if (record.paidAt != null)
              ExpenseStyle.formatDate(record.paidAt!, relative: true),
          ].join(' • ')
        : 'Remaining ${CurrencyFormatter.format(record.remainingBalance)}';

    return AppCard(
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 22,
                backgroundColor: statusColor.withValues(alpha: 0.14),
                child: Text(
                  initials,
                  style: TextStyle(
                    color: statusColor,
                    fontWeight: FontWeight.w800,
                    fontSize: 15,
                  ),
                ),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      record.memberName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 1),
                    Text(
                      record.groupName,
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
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.sm,
                  vertical: 3,
                ),
                decoration: BoxDecoration(
                  color: statusColor.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(AppSpacing.radiusPill),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      isPaid
                          ? Icons.check_circle_rounded
                          : Icons.hourglass_bottom_rounded,
                      size: 13,
                      color: statusColor,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      isPaid ? 'Paid' : 'Not paid',
                      style: TextStyle(
                        color: statusColor,
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          Row(
            children: [
              Expanded(
                child: Text(
                  'Paid ${CurrencyFormatter.format(isPaid ? record.amountDue : record.amountPaid)} of ${CurrencyFormatter.format(record.amountDue)}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.bodySmall?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Text(
                '${(record.progressFraction * 100).round()}%',
                style: theme.textTheme.labelSmall?.copyWith(
                  color: statusColor,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          ClipRRect(
            borderRadius: BorderRadius.circular(999),
            child: LinearProgressIndicator(
              value: record.progressFraction,
              minHeight: 6,
              color: statusColor,
              backgroundColor: colors.outlineVariant.withValues(alpha: 0.35),
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          Row(
            children: [
              Expanded(
                child: Text(
                  detailText.isNotEmpty ? detailText : record.note,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: isPaid
                        ? colors.onSurfaceVariant
                        : AppColors.negativeFor(brightness),
                    fontWeight: isPaid ? FontWeight.w500 : FontWeight.w700,
                  ),
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              if (isPaid)
                TextButton.icon(
                  onPressed: onTogglePaid,
                  icon: const Icon(Icons.restore_rounded, size: 15),
                  label: const Text('Revert'),
                  style: TextButton.styleFrom(
                    visualDensity: VisualDensity.compact,
                    foregroundColor: colors.onSurfaceVariant,
                  ),
                )
              else
                FilledButton.tonalIcon(
                  onPressed: onTogglePaid,
                  icon: const Icon(Icons.check_rounded, size: 16),
                  label: const Text(AppStrings.confirmPaymentCta),
                  style: FilledButton.styleFrom(
                    minimumSize: const Size(0, 36),
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.md,
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
