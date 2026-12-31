import 'package:material_ui/material_ui.dart';

import '../../core/constants/app_spacing.dart';
import '../../core/constants/app_strings.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/currency_formatter.dart';
import '../../domain/entities/expense_request.dart';
import '../utils/request_style.dart';
import 'app_card.dart';

/// Rounded card presenting a shared expense request with amount, reason,
/// due date warning, status pill, and quick lifecycle actions.
class ExpenseRequestCard extends StatelessWidget {
  const ExpenseRequestCard({
    super.key,
    required this.request,
    required this.onStatusChanged,
    this.onDelete,
  });

  final ExpenseRequest request;
  final ValueChanged<ExpenseRequestStatus> onStatusChanged;
  final VoidCallback? onDelete;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final brightness = theme.brightness;
    final now = DateTime.now();

    final statusColor = RequestStyle.statusColor(request.status, brightness);
    final isOverdue = request.isOverdueRelativeTo(now);
    final dueColor = isOverdue
        ? AppColors.negativeFor(brightness)
        : colors.onSurfaceVariant;
    final initials = request.recipientName.trim().isNotEmpty
        ? request.recipientName.trim()[0].toUpperCase()
        : '?';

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
                      request.recipientName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 1),
                    Text(
                      '${request.groupName} • ${request.id}',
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
                    CurrencyFormatter.format(request.amount),
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.sm,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      color: statusColor.withValues(alpha: 0.12),
                      borderRadius:
                          BorderRadius.circular(AppSpacing.radiusPill),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          RequestStyle.statusIcon(request.status),
                          size: 12,
                          color: statusColor,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          RequestStyle.statusLabel(request.status),
                          style: TextStyle(
                            color: statusColor,
                            fontSize: 10.5,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          Text(
            request.reason,
            style: theme.textTheme.bodyMedium?.copyWith(
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          Row(
            children: [
              Icon(
                isOverdue
                    ? Icons.warning_amber_rounded
                    : Icons.calendar_today_rounded,
                size: 14,
                color: dueColor,
              ),
              const SizedBox(width: 5),
              Expanded(
                child: Text(
                  RequestStyle.dueLabel(request, now: now),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: dueColor,
                    fontWeight:
                        isOverdue ? FontWeight.w700 : FontWeight.w500,
                  ),
                ),
              ),
              PopupMenuButton<String>(
                tooltip: 'Request actions',
                icon: Icon(
                  Icons.more_horiz_rounded,
                  color: colors.onSurfaceVariant,
                ),
                onSelected: (value) {
                  switch (value) {
                    case 'pending':
                      onStatusChanged(ExpenseRequestStatus.pending);
                    case 'accepted':
                      onStatusChanged(ExpenseRequestStatus.accepted);
                    case 'paid':
                      onStatusChanged(ExpenseRequestStatus.paid);
                    case 'declined':
                      onStatusChanged(ExpenseRequestStatus.declined);
                    case 'delete':
                      onDelete?.call();
                  }
                },
                itemBuilder: (_) => [
                  const PopupMenuItem(
                    value: 'accepted',
                    child: Text('Approve request'),
                  ),
                  const PopupMenuItem(
                    value: 'paid',
                    child: Text('Mark Paid'),
                  ),
                  const PopupMenuItem(
                    value: 'pending',
                    child: Text('Mark Pending'),
                  ),
                  const PopupMenuItem(
                    value: 'declined',
                    child: Text('Reject request'),
                  ),
                  if (onDelete != null) ...[
                    const PopupMenuDivider(),
                    PopupMenuItem(
                      value: 'delete',
                      child: Text(
                        AppStrings.deleteRequest,
                        style: TextStyle(color: colors.error),
                      ),
                    ),
                  ],
                ],
              ),
            ],
          ),
          if (request.status == ExpenseRequestStatus.pending ||
              request.status == ExpenseRequestStatus.accepted) ...[
            const SizedBox(height: AppSpacing.xs),
            Wrap(
              spacing: AppSpacing.sm,
              runSpacing: AppSpacing.xs,
              children: [
                if (request.status == ExpenseRequestStatus.pending)
                  FilledButton.tonalIcon(
                    onPressed: () =>
                        onStatusChanged(ExpenseRequestStatus.accepted),
                    icon: const Icon(Icons.check_rounded, size: 16),
                    label: const Text('Accept'),
                    style: FilledButton.styleFrom(
                      minimumSize: const Size(0, 36),
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.md,
                      ),
                    ),
                  ),
                if (request.status == ExpenseRequestStatus.pending)
                  OutlinedButton.icon(
                    onPressed: () =>
                        onStatusChanged(ExpenseRequestStatus.declined),
                    icon: const Icon(Icons.close_rounded, size: 16),
                    label: const Text('Reject'),
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size(0, 36),
                      foregroundColor: colors.error,
                      side: BorderSide(
                        color: colors.error.withValues(alpha: 0.45),
                      ),
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.md,
                      ),
                    ),
                  ),
                if (request.status == ExpenseRequestStatus.accepted)
                  FilledButton.tonalIcon(
                    onPressed: () => onStatusChanged(ExpenseRequestStatus.paid),
                    icon: const Icon(Icons.check_rounded, size: 16),
                    label: const Text('Mark paid'),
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
        ],
      ),
    );
  }
}
