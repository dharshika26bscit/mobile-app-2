import 'package:material_ui/material_ui.dart';

import '../../core/constants/app_spacing.dart';
import '../../core/constants/app_strings.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/currency_formatter.dart';
import '../../domain/entities/payment_reminder.dart';
import '../utils/expense_style.dart';
import 'app_card.dart';
import 'category_icon_badge.dart';

/// Card presenting a scheduled automatic reminder with its reminder date,
/// source badge, amount, and Mark completed / Reopen action button.
class ReminderTile extends StatelessWidget {
  const ReminderTile({
    super.key,
    required this.reminder,
    required this.onToggleCompleted,
  });

  final PaymentReminder reminder;
  final VoidCallback onToggleCompleted;

  String _dateLabel(DateTime now) {
    if (reminder.isCompleted) {
      if (reminder.completedAt != null) {
        return 'Completed ${ExpenseStyle.formatDate(reminder.completedAt!, relative: true)}';
      }
      return 'Completed';
    }
    final today = DateTime(now.year, now.month, now.day);
    final target = DateTime(
      reminder.reminderDate.year,
      reminder.reminderDate.month,
      reminder.reminderDate.day,
    );
    final diff = target.difference(today).inDays;
    final formatted = ExpenseStyle.formatDate(reminder.reminderDate);
    if (diff < 0) {
      final daysLate = diff.abs();
      return 'Overdue ${daysLate}d • $formatted';
    }
    if (diff == 0) return 'Today • $formatted';
    if (diff == 1) return 'Tomorrow • $formatted';
    return 'Scheduled • $formatted';
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final brightness = theme.brightness;
    final now = DateTime.now();

    final isRequest = reminder.sourceType == ReminderSourceType.pendingRequest;
    final isOverdue = reminder.isOverdueRelativeTo(now);
    final tint = reminder.isCompleted
        ? AppColors.positiveFor(brightness)
        : isOverdue
            ? AppColors.negativeFor(brightness)
            : (isRequest ? AppColors.primarySeed : AppColors.accent);

    final typeLabel = isRequest ? 'Pending request' : 'Unpaid balance';

    return AppCard(
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              CategoryIconBadge(
                icon: reminder.isCompleted
                    ? Icons.task_alt_rounded
                    : (isRequest
                        ? Icons.schedule_send_rounded
                        : Icons.alarm_rounded),
                color: tint,
                size: 44,
                iconSize: 22,
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      reminder.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                        decoration: reminder.isCompleted
                            ? TextDecoration.lineThrough
                            : null,
                        color: reminder.isCompleted
                            ? colors.onSurfaceVariant
                            : colors.onSurface,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      reminder.message,
                      maxLines: 2,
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
                    CurrencyFormatter.format(reminder.amount),
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w800,
                      color: reminder.isCompleted
                          ? colors.onSurfaceVariant
                          : colors.onSurface,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.sm,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      color: tint.withValues(alpha: 0.12),
                      borderRadius:
                          BorderRadius.circular(AppSpacing.radiusPill),
                    ),
                    child: Text(
                      reminder.isCompleted ? 'Completed' : typeLabel,
                      style: TextStyle(
                        color: tint,
                        fontSize: 10.5,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          Row(
            children: [
              Icon(
                reminder.isCompleted
                    ? Icons.check_circle_outline_rounded
                    : (isOverdue
                        ? Icons.warning_amber_rounded
                        : Icons.event_rounded),
                size: 14,
                color: tint,
              ),
              const SizedBox(width: 5),
              Expanded(
                child: Text(
                  '${_dateLabel(now)} • ${reminder.groupName}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: isOverdue ? tint : colors.onSurfaceVariant,
                    fontWeight: isOverdue ? FontWeight.w700 : FontWeight.w500,
                  ),
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              if (reminder.isCompleted)
                TextButton.icon(
                  onPressed: onToggleCompleted,
                  icon: const Icon(Icons.replay_rounded, size: 15),
                  label: const Text(AppStrings.reopenReminderCta),
                  style: TextButton.styleFrom(
                    visualDensity: VisualDensity.compact,
                    foregroundColor: colors.onSurfaceVariant,
                  ),
                )
              else
                FilledButton.tonalIcon(
                  onPressed: onToggleCompleted,
                  icon: const Icon(Icons.check_rounded, size: 16),
                  label: const Text(AppStrings.markCompletedCta),
                  style: FilledButton.styleFrom(
                    minimumSize: const Size(0, 34),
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
