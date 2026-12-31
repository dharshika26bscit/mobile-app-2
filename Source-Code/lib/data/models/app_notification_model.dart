import '../../domain/entities/app_notification.dart';

/// JSON-serializable model mapping between storage and [AppNotification].
class AppNotificationModel {
  const AppNotificationModel({
    required this.id,
    required this.type,
    required this.title,
    required this.message,
    required this.createdAtIso,
    this.isRead = false,
    this.groupName,
  });

  factory AppNotificationModel.fromEntity(AppNotification entity) {
    return AppNotificationModel(
      id: entity.id,
      type: entity.type.name,
      title: entity.title,
      message: entity.message,
      createdAtIso: entity.createdAt.toIso8601String(),
      isRead: entity.isRead,
      groupName: entity.groupName,
    );
  }

  factory AppNotificationModel.fromJson(Map<String, dynamic> json) {
    return AppNotificationModel(
      id: json['id']?.toString() ?? '',
      type: json['type']?.toString() ?? NotificationType.groupUpdate.name,
      title: json['title']?.toString() ?? '',
      message: json['message']?.toString() ?? '',
      createdAtIso:
          json['createdAt']?.toString() ?? DateTime.now().toIso8601String(),
      isRead: json['isRead'] == true,
      groupName: json['groupName']?.toString(),
    );
  }

  final String id;
  final String type;
  final String title;
  final String message;
  final String createdAtIso;
  final bool isRead;
  final String? groupName;

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'type': type,
      'title': title,
      'message': message,
      'createdAt': createdAtIso,
      'isRead': isRead,
      if (groupName != null) 'groupName': groupName,
    };
  }

  AppNotification toEntity() {
    final parsedType = NotificationType.values.firstWhere(
      (t) => t.name == type,
      orElse: () => NotificationType.groupUpdate,
    );
    return AppNotification(
      id: id,
      type: parsedType,
      title: title,
      message: message,
      createdAt: DateTime.tryParse(createdAtIso) ?? DateTime.now(),
      isRead: isRead,
      groupName: groupName,
    );
  }
}
