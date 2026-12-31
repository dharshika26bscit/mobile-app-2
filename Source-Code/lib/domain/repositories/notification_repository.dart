import '../entities/app_notification.dart';

/// Contract for loading and persisting Splitra notification history.
abstract interface class NotificationRepository {
  List<AppNotification> loadNotifications();

  Future<void> saveNotifications(List<AppNotification> notifications);
}
