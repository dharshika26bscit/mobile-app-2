import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_colors.dart';
import '../../domain/entities/app_notification.dart';

/// Maps notification types and timestamps to consistent icons, colors, and copy.
abstract final class NotificationStyle {
  static String labelFor(NotificationType type) => switch (type) {
        NotificationType.request => 'Requests',
        NotificationType.approval => 'Approvals',
        NotificationType.rejection => 'Rejections',
        NotificationType.paymentReminder => 'Reminders',
        NotificationType.groupUpdate => 'Groups',
      };

  static IconData iconFor(NotificationType type) => switch (type) {
        NotificationType.request => Icons.send_rounded,
        NotificationType.approval => Icons.verified_rounded,
        NotificationType.rejection => Icons.cancel_rounded,
        NotificationType.paymentReminder => Icons.notifications_active_rounded,
        NotificationType.groupUpdate => Icons.groups_rounded,
      };

  static Color colorFor(NotificationType type, Brightness brightness) =>
      switch (type) {
        NotificationType.request => AppColors.primarySeed,
        NotificationType.approval => AppColors.positiveFor(brightness),
        NotificationType.rejection => AppColors.negativeFor(brightness),
        NotificationType.paymentReminder => AppColors.accent,
        NotificationType.groupUpdate => AppColors.travel,
      };

  static String timeAgo(DateTime timestamp, {DateTime? now}) {
    final reference = now ?? DateTime.now();
    final diff = reference.difference(timestamp);
    if (diff.inMinutes < 1) return 'Just now';
    if (diff.inMinutes < 60) return '${diff.inMinutes}m ago';
    if (diff.inHours < 24) return '${diff.inHours}h ago';
    if (diff.inDays == 1) return 'Yesterday';
    if (diff.inDays < 7) return '${diff.inDays}d ago';
    return '${timestamp.day}/${timestamp.month}/${timestamp.year}';
  }
}
