import 'dart:convert';

import '../../core/constants/app_constants.dart';
import '../../domain/entities/app_notification.dart';
import '../../domain/repositories/notification_repository.dart';
import '../datasources/local_storage_service.dart';
import '../models/app_notification_model.dart';

/// Offline-first [NotificationRepository] backed by [LocalStorageService].
class LocalNotificationRepository implements NotificationRepository {
  LocalNotificationRepository(this._storage);

  final LocalStorageService? _storage;

  /// Seeded notification history showcasing all 5 Splitra alert categories.
  static List<AppNotification> seedNotifications() {
    final now = DateTime.now();
    return [
      AppNotification(
        id: 'NTF-101',
        type: NotificationType.request,
        title: 'New expense request',
        message: 'Requested ₹720.00 from Ananya for beachfront villa deposit.',
        groupName: 'Goa Weekend',
        createdAt: now.subtract(const Duration(minutes: 25)),
        isRead: false,
      ),
      AppNotification(
        id: 'NTF-102',
        type: NotificationType.paymentReminder,
        title: 'Payment reminder',
        message: 'Vikram has ₹280.00 remaining for monthly fiber Wi-Fi share.',
        groupName: 'Flat 3B Expenses',
        createdAt: now.subtract(const Duration(hours: 3)),
        isRead: false,
      ),
      AppNotification(
        id: 'NTF-103',
        type: NotificationType.approval,
        title: 'Request approved',
        message: 'Diya approved your ₹440.00 request for wood-fired pizza night.',
        groupName: 'Friday Dinners',
        createdAt: now.subtract(const Duration(days: 1)),
        isRead: true,
      ),
      AppNotification(
        id: 'NTF-104',
        type: NotificationType.rejection,
        title: 'Request rejected',
        message: 'Arjun rejected a duplicate ₹250.00 cab split request.',
        groupName: 'Friday Dinners',
        createdAt: now.subtract(const Duration(days: 2)),
        isRead: true,
      ),
      AppNotification(
        id: 'NTF-105',
        type: NotificationType.groupUpdate,
        title: 'Group updated',
        message: 'Kabir was invited to Goa Weekend via shareable invite link.',
        groupName: 'Goa Weekend',
        createdAt: now.subtract(const Duration(days: 3)),
        isRead: true,
      ),
    ];
  }

  @override
  List<AppNotification> loadNotifications() {
    final raw = _storage?.readString(AppConstants.notificationsStorageKey);
    if (raw == null || raw.trim().isEmpty) {
      return seedNotifications();
    }

    try {
      final decoded = jsonDecode(raw);
      if (decoded is! List) return seedNotifications();
      return decoded
          .whereType<Map<String, dynamic>>()
          .map((item) => AppNotificationModel.fromJson(item).toEntity())
          .toList();
    } on FormatException {
      return seedNotifications();
    }
  }

  @override
  Future<void> saveNotifications(List<AppNotification> notifications) async {
    final storage = _storage;
    if (storage == null) return;
    final payload = notifications
        .map((item) => AppNotificationModel.fromEntity(item).toJson())
        .toList();
    await storage.writeString(
      AppConstants.notificationsStorageKey,
      jsonEncode(payload),
    );
  }
}
