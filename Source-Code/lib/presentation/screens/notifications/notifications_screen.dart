import 'package:material_ui/material_ui.dart';

import '../../../core/constants/app_spacing.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/utils/responsive.dart';
import '../../../domain/entities/app_notification.dart';
import '../../utils/notification_style.dart';
import '../../widgets/app_card.dart';
import '../../widgets/empty_state_view.dart';
import '../../widgets/notification_tile.dart';

/// Full Notification History screen with category filtering, unread tracking,
/// mark-all-read, payment reminder trigger, and clear history support.
class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({
    super.key,
    required this.notifications,
    required this.onMarkRead,
    required this.onMarkAllRead,
    required this.onClearAll,
    this.onSendPaymentReminders,
  });

  final List<AppNotification> notifications;
  final Future<void> Function(String id) onMarkRead;
  final Future<void> Function() onMarkAllRead;
  final Future<void> Function() onClearAll;
  final Future<List<AppNotification>> Function()? onSendPaymentReminders;

  static Future<void> open(
    BuildContext context, {
    required List<AppNotification> notifications,
    required Future<void> Function(String id) onMarkRead,
    required Future<void> Function() onMarkAllRead,
    required Future<void> Function() onClearAll,
    Future<List<AppNotification>> Function()? onSendPaymentReminders,
  }) {
    return Navigator.of(context).push<void>(
      MaterialPageRoute(
        builder: (_) => NotificationsScreen(
          notifications: notifications,
          onMarkRead: onMarkRead,
          onMarkAllRead: onMarkAllRead,
          onClearAll: onClearAll,
          onSendPaymentReminders: onSendPaymentReminders,
        ),
      ),
    );
  }

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  late List<AppNotification> _items = [...widget.notifications];
  NotificationType? _selectedType;

  List<AppNotification> get _filteredItems {
    final sorted = [..._items]
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    if (_selectedType == null) return sorted;
    return sorted.where((item) => item.type == _selectedType).toList();
  }

  int get _unreadCount => _items.where((item) => !item.isRead).length;

  Future<void> _markRead(String id) async {
    setState(() {
      _items = _items
          .map((item) => item.id == id ? item.copyWith(isRead: true) : item)
          .toList();
    });
    await widget.onMarkRead(id);
  }

  Future<void> _markAllRead() async {
    setState(() {
      _items = _items.map((item) => item.copyWith(isRead: true)).toList();
    });
    await widget.onMarkAllRead();
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        const SnackBar(content: Text('All notifications marked as read')),
      );
  }

  Future<void> _clearAll() async {
    setState(() => _items = []);
    await widget.onClearAll();
  }

  Future<void> _triggerReminders() async {
    final callback = widget.onSendPaymentReminders;
    if (callback == null) return;
    final generated = await callback();
    if (!mounted) return;
    if (generated.isEmpty) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          const SnackBar(
            content: Text('Everyone has paid — no reminders needed.'),
          ),
        );
      return;
    }
    setState(() {
      _items = [...generated, ..._items];
    });
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            generated.length == 1
                ? 'Sent 1 payment reminder'
                : 'Sent ${generated.length} payment reminders',
          ),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final paddingH = Responsive.horizontalPadding(context);
    final filtered = _filteredItems;
    final unread = _unreadCount;

    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(AppStrings.notificationsTitle),
            if (unread > 0)
              Text(
                '$unread unread',
                style: theme.textTheme.labelSmall?.copyWith(
                  color: colors.primary,
                  fontWeight: FontWeight.w700,
                ),
              ),
          ],
        ),
        actions: [
          if (widget.onSendPaymentReminders != null)
            IconButton(
              tooltip: AppStrings.sendReminder,
              onPressed: _triggerReminders,
              icon: const Icon(Icons.notifications_active_outlined),
            ),
          if (unread > 0)
            IconButton(
              tooltip: AppStrings.markAllRead,
              onPressed: _markAllRead,
              icon: const Icon(Icons.done_all_rounded),
            ),
          if (_items.isNotEmpty)
            IconButton(
              tooltip: AppStrings.clearNotifications,
              onPressed: _clearAll,
              icon: const Icon(Icons.delete_sweep_outlined),
            ),
        ],
      ),
      body: ResponsiveContainer(
        maxWidth: 680,
        child: Column(
          children: [
            const SizedBox(height: AppSpacing.xs),
            SizedBox(
              height: 44,
              child: ListView(
                scrollDirection: Axis.horizontal,
                padding: EdgeInsets.symmetric(horizontal: paddingH),
                children: [
                  FilterChip(
                    selected: _selectedType == null,
                    label: const Text('All'),
                    onSelected: (_) => setState(() => _selectedType = null),
                  ),
                  for (final type in NotificationType.values) ...[
                    const SizedBox(width: AppSpacing.sm),
                    FilterChip(
                      selected: _selectedType == type,
                      avatar: Icon(
                        NotificationStyle.iconFor(type),
                        size: 15,
                        color: NotificationStyle.colorFor(
                          type,
                          theme.brightness,
                        ),
                      ),
                      label: Text(NotificationStyle.labelFor(type)),
                      onSelected: (_) => setState(() => _selectedType = type),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            Expanded(
              child: filtered.isEmpty
                  ? EmptyStateView(
                      icon: Icons.notifications_none_rounded,
                      title: AppStrings.noNotificationsTitle,
                      message: AppStrings.noNotificationsMessage,
                      actionLabel:
                          _selectedType != null ? AppStrings.clearFilter : null,
                      onAction: _selectedType != null
                          ? () => setState(() => _selectedType = null)
                          : null,
                    )
                  : ListView(
                      padding: EdgeInsets.fromLTRB(
                        paddingH,
                        AppSpacing.xs,
                        paddingH,
                        AppSpacing.xxl,
                      ),
                      children: [
                        AppCard(
                          padding: EdgeInsets.zero,
                          child: Column(
                            children: [
                              for (var i = 0; i < filtered.length; i++) ...[
                                NotificationTile(
                                  notification: filtered[i],
                                  onTap: () => _markRead(filtered[i].id),
                                ),
                                if (i < filtered.length - 1)
                                  const Divider(height: 1, indent: 72),
                              ],
                            ],
                          ),
                        ),
                      ],
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
