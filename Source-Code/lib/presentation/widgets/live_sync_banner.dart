import 'package:material_ui/material_ui.dart';

import '../../core/constants/app_spacing.dart';
import '../../core/theme/app_colors.dart';
import '../../domain/entities/sync_event.dart';
import 'category_icon_badge.dart';
import 'empty_state_view.dart';

/// Compact pill displaying real-time synchronization status.
class LiveSyncChip extends StatelessWidget {
  const LiveSyncChip({
    super.key,
    required this.status,
    required this.eventCount,
    this.onTap,
  });

  final SyncStatus status;
  final int eventCount;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final brightness = theme.brightness;

    final (dotColor, icon) = switch (status) {
      SyncStatus.live => (
          AppColors.positiveFor(brightness),
          Icons.cloud_done_rounded,
        ),
      SyncStatus.syncing => (
          AppColors.accent,
          Icons.sync_rounded,
        ),
      SyncStatus.localLive => (
          AppColors.secondary,
          Icons.bolt_rounded,
        ),
      SyncStatus.error => (
          AppColors.negativeFor(brightness),
          Icons.cloud_off_rounded,
        ),
    };

    return Material(
      color: dotColor.withValues(alpha: brightness == Brightness.dark ? 0.18 : 0.1),
      borderRadius: BorderRadius.circular(AppSpacing.radiusPill),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.md,
            vertical: AppSpacing.xs,
          ),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppSpacing.radiusPill),
            border: Border.all(color: dotColor.withValues(alpha: 0.35)),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 14, color: dotColor),
              const SizedBox(width: AppSpacing.xs),
              Flexible(
                child: Text(
                  status.label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: dotColor,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              if (eventCount > 0) ...[
                const SizedBox(width: AppSpacing.xs),
                Text(
                  '• $eventCount',
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: dotColor,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// Bottom sheet displaying live sync connectivity, counts, and recent updates.
class LiveSyncActivitySheet extends StatelessWidget {
  const LiveSyncActivitySheet({
    super.key,
    required this.status,
    required this.events,
    required this.groupsCount,
    required this.expensesCount,
    required this.requestsCount,
    required this.paymentsCount,
    this.lastSyncedAt,
  });

  final SyncStatus status;
  final List<SyncEvent> events;
  final int groupsCount;
  final int expensesCount;
  final int requestsCount;
  final int paymentsCount;
  final DateTime? lastSyncedAt;

  static Future<void> show(
    BuildContext context, {
    required SyncStatus status,
    required List<SyncEvent> events,
    required int groupsCount,
    required int expensesCount,
    required int requestsCount,
    required int paymentsCount,
    DateTime? lastSyncedAt,
  }) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      builder: (_) => LiveSyncActivitySheet(
        status: status,
        events: events,
        groupsCount: groupsCount,
        expensesCount: expensesCount,
        requestsCount: requestsCount,
        paymentsCount: paymentsCount,
        lastSyncedAt: lastSyncedAt,
      ),
    );
  }

  String _formatTime(DateTime? time) {
    if (time == null) return 'Not synced yet';
    final h = time.hour.toString().padLeft(2, '0');
    final m = time.minute.toString().padLeft(2, '0');
    final s = time.second.toString().padLeft(2, '0');
    return '$h:$m:$s';
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return FractionallySizedBox(
      heightFactor: 0.72,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.xl,
              0,
              AppSpacing.xl,
              AppSpacing.md,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        'Real-time sync',
                        style: theme.textTheme.titleLarge,
                      ),
                    ),
                    LiveSyncChip(status: status, eventCount: 0),
                  ],
                ),
                const SizedBox(height: AppSpacing.xxs),
                Text(
                  'Last synced at ${_formatTime(lastSyncedAt)}',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: colors.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                Wrap(
                  spacing: AppSpacing.sm,
                  runSpacing: AppSpacing.sm,
                  children: [
                    _SyncCountPill(label: 'Groups', count: groupsCount),
                    _SyncCountPill(label: 'Expenses', count: expensesCount),
                    _SyncCountPill(label: 'Requests', count: requestsCount),
                    _SyncCountPill(label: 'Payments', count: paymentsCount),
                  ],
                ),
              ],
            ),
          ),
          const Divider(height: 1),
          Expanded(
            child: events.isEmpty
                ? const EmptyStateView(
                    icon: Icons.sync_rounded,
                    title: 'No sync events yet',
                    message:
                        'When any group member creates, approves, rejects, or updates an expense, changes appear here in real time.',
                  )
                : ListView.separated(
                    padding: const EdgeInsets.all(AppSpacing.lg),
                    itemCount: events.length,
                    separatorBuilder: (_, _) =>
                        const SizedBox(height: AppSpacing.sm),
                    itemBuilder: (context, index) {
                      final event = events[index];
                      final (icon, color) = _styleFor(
                        event.action,
                        theme.brightness,
                      );
                      return Card(
                        margin: EdgeInsets.zero,
                        child: ListTile(
                          leading: CategoryIconBadge(
                            icon: icon,
                            color: color,
                            size: 38,
                            iconSize: 19,
                          ),
                          title: Text(
                            event.action.label,
                            style: theme.textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          subtitle: Text(
                            event.summary,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                          trailing: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              Text(
                                _formatTime(event.timestamp),
                                style: theme.textTheme.labelSmall?.copyWith(
                                  color: colors.onSurfaceVariant,
                                ),
                              ),
                              if (event.isRemote)
                                Text(
                                  'Member',
                                  style: theme.textTheme.labelSmall?.copyWith(
                                    color: colors.primary,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }

  (IconData, Color) _styleFor(SyncActionType action, Brightness brightness) {
    return switch (action) {
      SyncActionType.requestApproved => (
          Icons.check_circle_outline_rounded,
          AppColors.positiveFor(brightness),
        ),
      SyncActionType.requestRejected => (
          Icons.cancel_outlined,
          AppColors.negativeFor(brightness),
        ),
      SyncActionType.expenseDeleted => (
          Icons.delete_outline_rounded,
          AppColors.negativeFor(brightness),
        ),
      SyncActionType.expenseCreated ||
      SyncActionType.expenseUpdated => (
          Icons.receipt_long_outlined,
          AppColors.primarySeed,
        ),
      SyncActionType.groupCreated || SyncActionType.groupUpdated => (
          Icons.groups_outlined,
          AppColors.travel,
        ),
      SyncActionType.requestCreated || SyncActionType.requestUpdated => (
          Icons.send_outlined,
          AppColors.accent,
        ),
      SyncActionType.paymentUpdated => (
          Icons.handshake_outlined,
          AppColors.settled,
        ),
    };
  }
}

class _SyncCountPill extends StatelessWidget {
  const _SyncCountPill({required this.label, required this.count});

  final String label;
  final int count;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.xs,
      ),
      decoration: BoxDecoration(
        color: colors.surfaceContainerHighest.withValues(alpha: 0.6),
        borderRadius: BorderRadius.circular(AppSpacing.radiusPill),
      ),
      child: Text(
        '$count $label',
        style: theme.textTheme.labelMedium?.copyWith(
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
