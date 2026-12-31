import 'package:material_ui/material_ui.dart';

import '../../../core/constants/app_spacing.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/responsive.dart';
import '../../../domain/entities/payment_reminder.dart';
import '../../widgets/empty_state_view.dart';
import '../../widgets/reminder_tile.dart';
import '../../widgets/section_header.dart';
import '../../widgets/summary_stat_card.dart';

enum _ReminderFilter { all, active, completed }

/// Displays automatic reminders generated from pending expense requests
/// and unpaid balances with scheduled reminder dates and completion controls.
class RemindersScreen extends StatefulWidget {
  const RemindersScreen({
    super.key,
    required this.reminders,
    required this.onToggleCompleted,
    this.onSyncReminders,
  });

  final List<PaymentReminder> reminders;
  final Future<void> Function(String id, bool completed) onToggleCompleted;
  final Future<List<PaymentReminder>> Function()? onSyncReminders;

  static Future<void> open(
    BuildContext context, {
    required List<PaymentReminder> reminders,
    required Future<void> Function(String id, bool completed) onToggleCompleted,
    Future<List<PaymentReminder>> Function()? onSyncReminders,
  }) {
    return Navigator.of(context).push<void>(
      MaterialPageRoute(
        builder: (_) => RemindersScreen(
          reminders: reminders,
          onToggleCompleted: onToggleCompleted,
          onSyncReminders: onSyncReminders,
        ),
      ),
    );
  }

  @override
  State<RemindersScreen> createState() => _RemindersScreenState();
}

class _RemindersScreenState extends State<RemindersScreen> {
  late List<PaymentReminder> _reminders = [...widget.reminders];
  _ReminderFilter _filter = _ReminderFilter.all;

  Future<void> _toggleCompleted(PaymentReminder reminder) async {
    final nextCompleted = !reminder.isCompleted;
    setState(() {
      _reminders = _reminders
          .map(
            (item) => item.id == reminder.id
                ? item.copyWith(
                    isCompleted: nextCompleted,
                    completedAt: nextCompleted ? DateTime.now() : null,
                    clearCompletedAt: !nextCompleted,
                  )
                : item,
          )
          .toList();
    });
    await widget.onToggleCompleted(reminder.id, nextCompleted);
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            nextCompleted
                ? AppStrings.reminderCompletedMessage
                : 'Reminder reopened',
          ),
        ),
      );
  }

  Future<void> _syncNow() async {
    final callback = widget.onSyncReminders;
    if (callback == null) return;
    final refreshed = await callback();
    if (!mounted) return;
    setState(() => _reminders = [...refreshed]);
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        const SnackBar(content: Text('Automatic reminders synced')),
      );
  }

  @override
  Widget build(BuildContext context) {
    final brightness = Theme.of(context).brightness;
    final paddingH = Responsive.horizontalPadding(context);

    final active = _reminders.where((r) => !r.isCompleted).toList()
      ..sort((a, b) => a.reminderDate.compareTo(b.reminderDate));
    final completed = _reminders.where((r) => r.isCompleted).toList()
      ..sort((a, b) {
        final dateA = a.completedAt ?? a.reminderDate;
        final dateB = b.completedAt ?? b.reminderDate;
        return dateB.compareTo(dateA);
      });

    final overdueCount = active
        .where((r) => r.isOverdueRelativeTo(DateTime.now()))
        .length;

    final visibleActive =
        _filter == _ReminderFilter.completed ? <PaymentReminder>[] : active;
    final visibleCompleted =
        _filter == _ReminderFilter.active ? <PaymentReminder>[] : completed;

    return Scaffold(
      appBar: AppBar(
        title: const Text(AppStrings.remindersTitle),
        actions: [
          if (widget.onSyncReminders != null)
            IconButton(
              tooltip: AppStrings.refreshRemindersTooltip,
              onPressed: _syncNow,
              icon: const Icon(Icons.sync_rounded),
            ),
        ],
      ),
      body: ResponsiveContainer(
        maxWidth: 680,
        child: ListView(
          padding: EdgeInsets.fromLTRB(
            paddingH,
            AppSpacing.sm,
            paddingH,
            AppSpacing.xxxl,
          ),
          children: [
            Row(
              children: [
                Expanded(
                  child: SummaryStatCard(
                    label: 'Active',
                    value: '${active.length}',
                    subtitle: overdueCount > 0
                        ? '$overdueCount overdue'
                        : 'Scheduled',
                    icon: Icons.alarm_rounded,
                    accentColor: overdueCount > 0
                        ? AppColors.negativeFor(brightness)
                        : AppColors.accent,
                    onTap: () =>
                        setState(() => _filter = _ReminderFilter.active),
                  ),
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: SummaryStatCard(
                    label: 'Completed',
                    value: '${completed.length}',
                    subtitle: 'Resolved',
                    icon: Icons.task_alt_rounded,
                    accentColor: AppColors.positiveFor(brightness),
                    onTap: () =>
                        setState(() => _filter = _ReminderFilter.completed),
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.lg),
            Wrap(
              spacing: AppSpacing.sm,
              children: [
                ChoiceChip(
                  selected: _filter == _ReminderFilter.all,
                  label: const Text('All'),
                  onSelected: (_) =>
                      setState(() => _filter = _ReminderFilter.all),
                ),
                ChoiceChip(
                  selected: _filter == _ReminderFilter.active,
                  label: Text('Active (${active.length})'),
                  onSelected: (_) =>
                      setState(() => _filter = _ReminderFilter.active),
                ),
                ChoiceChip(
                  selected: _filter == _ReminderFilter.completed,
                  label: Text('Completed (${completed.length})'),
                  onSelected: (_) =>
                      setState(() => _filter = _ReminderFilter.completed),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.xl),
            if (visibleActive.isEmpty && visibleCompleted.isEmpty)
              EmptyStateView(
                icon: Icons.alarm_on_rounded,
                title: AppStrings.noRemindersTitle,
                message: AppStrings.noRemindersMessage,
                actionLabel:
                    _filter != _ReminderFilter.all ? AppStrings.clearFilter : null,
                onAction: _filter != _ReminderFilter.all
                    ? () => setState(() => _filter = _ReminderFilter.all)
                    : null,
              )
            else ...[
              if (visibleActive.isNotEmpty) ...[
                SectionHeader(
                  title:
                      '${AppStrings.remindersActiveSection} (${visibleActive.length})',
                ),
                const SizedBox(height: AppSpacing.sm),
                for (var i = 0; i < visibleActive.length; i++) ...[
                  ReminderTile(
                    reminder: visibleActive[i],
                    onToggleCompleted: () => _toggleCompleted(visibleActive[i]),
                  ),
                  if (i < visibleActive.length - 1)
                    const SizedBox(height: AppSpacing.sm),
                ],
                const SizedBox(height: AppSpacing.xl),
              ],
              if (visibleCompleted.isNotEmpty) ...[
                SectionHeader(
                  title:
                      '${AppStrings.remindersCompletedSection} (${visibleCompleted.length})',
                ),
                const SizedBox(height: AppSpacing.sm),
                for (var i = 0; i < visibleCompleted.length; i++) ...[
                  ReminderTile(
                    reminder: visibleCompleted[i],
                    onToggleCompleted: () =>
                        _toggleCompleted(visibleCompleted[i]),
                  ),
                  if (i < visibleCompleted.length - 1)
                    const SizedBox(height: AppSpacing.sm),
                ],
              ],
            ],
          ],
        ),
      ),
    );
  }
}
