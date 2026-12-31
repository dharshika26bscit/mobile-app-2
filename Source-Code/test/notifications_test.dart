import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:splitra/core/constants/app_strings.dart';
import 'package:splitra/core/theme/app_theme.dart';
import 'package:splitra/data/models/app_notification_model.dart';
import 'package:splitra/domain/entities/app_notification.dart';
import 'package:splitra/presentation/screens/notifications/notifications_screen.dart';

void main() {
  final sampleNotifications = <AppNotification>[
    AppNotification(
      id: 'NTF-1',
      type: NotificationType.request,
      title: 'New expense request',
      message: 'Requested ₹720 from Ananya.',
      groupName: 'Goa Weekend',
      createdAt: DateTime.now().subtract(const Duration(minutes: 10)),
      isRead: false,
    ),
    AppNotification(
      id: 'NTF-2',
      type: NotificationType.approval,
      title: 'Request approved',
      message: 'Diya approved ₹440.',
      groupName: 'Friday Dinners',
      createdAt: DateTime.now().subtract(const Duration(hours: 2)),
      isRead: false,
    ),
    AppNotification(
      id: 'NTF-3',
      type: NotificationType.rejection,
      title: 'Request rejected',
      message: 'Arjun rejected duplicate request.',
      groupName: 'Friday Dinners',
      createdAt: DateTime.now().subtract(const Duration(days: 1)),
      isRead: true,
    ),
    AppNotification(
      id: 'NTF-4',
      type: NotificationType.paymentReminder,
      title: 'Payment reminder',
      message: 'Vikram owes ₹280.',
      groupName: 'Flat 3B Expenses',
      createdAt: DateTime.now().subtract(const Duration(days: 2)),
      isRead: true,
    ),
    AppNotification(
      id: 'NTF-5',
      type: NotificationType.groupUpdate,
      title: 'Group updated',
      message: 'Kabir joined Goa Weekend.',
      groupName: 'Goa Weekend',
      createdAt: DateTime.now().subtract(const Duration(days: 3)),
      isRead: true,
    ),
  ];

  test('AppNotificationModel round-trips all notification types cleanly', () {
    for (final item in sampleNotifications) {
      final json = AppNotificationModel.fromEntity(item).toJson();
      final restored = AppNotificationModel.fromJson(json).toEntity();
      expect(restored.id, item.id);
      expect(restored.type, item.type);
      expect(restored.title, item.title);
      expect(restored.message, item.message);
      expect(restored.isRead, item.isRead);
      expect(restored.groupName, item.groupName);
    }
  });

  testWidgets(
      'NotificationsScreen filters by type, marks read, triggers reminders, and clears',
      (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    var items = [...sampleNotifications];

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: NotificationsScreen(
          notifications: items,
          onMarkRead: (id) async {
            items = items
                .map((n) => n.id == id ? n.copyWith(isRead: true) : n)
                .toList();
          },
          onMarkAllRead: () async {
            items = items.map((n) => n.copyWith(isRead: true)).toList();
          },
          onClearAll: () async {
            items = [];
          },
          onSendPaymentReminders: () async {
            final reminder = AppNotification(
              id: 'NTF-NEW',
              type: NotificationType.paymentReminder,
              title: 'Fresh payment reminder',
              message: 'Reminded Ananya about ₹720.00.',
              groupName: 'Goa Weekend',
              createdAt: DateTime.now(),
              isRead: false,
            );
            items = [reminder, ...items];
            return [reminder];
          },
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('2 unread'), findsOneWidget);
    expect(find.text('New expense request'), findsOneWidget);
    expect(find.text('Request approved'), findsOneWidget);

    // Filter to Approvals only (ensure chip is visible in horizontal bar).
    final chipScroll = find.byType(Scrollable).first;
    final approvalsChip = find.widgetWithText(FilterChip, 'Approvals');
    await tester.scrollUntilVisible(
      approvalsChip,
      120,
      scrollable: chipScroll,
    );
    await tester.pumpAndSettle();
    await tester.tap(approvalsChip);
    await tester.pumpAndSettle();
    expect(find.text('Request approved'), findsOneWidget);
    expect(find.text('New expense request'), findsNothing);

    // Clear filter back to All.
    final allChip = find.widgetWithText(FilterChip, 'All');
    await tester.scrollUntilVisible(
      allChip,
      -120,
      scrollable: chipScroll,
    );
    await tester.pumpAndSettle();
    await tester.tap(allChip);
    await tester.pumpAndSettle();

    // Mark all read.
    await tester.tap(find.byTooltip(AppStrings.markAllRead));
    await tester.pumpAndSettle();
    expect(items.every((n) => n.isRead), isTrue);

    // Send payment reminder.
    await tester.tap(find.byTooltip(AppStrings.sendReminder));
    await tester.pumpAndSettle();
    expect(find.text('Fresh payment reminder'), findsOneWidget);
    expect(find.text('1 unread'), findsOneWidget);

    // Clear all notifications.
    await tester.tap(find.byTooltip(AppStrings.clearNotifications));
    await tester.pumpAndSettle();
    expect(find.text(AppStrings.noNotificationsTitle), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('NotificationsScreen fits cleanly on compact mobile screens',
      (tester) async {
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: NotificationsScreen(
          notifications: sampleNotifications,
          onMarkRead: (_) async {},
          onMarkAllRead: () async {},
          onClearAll: () async {},
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text(AppStrings.notificationsTitle), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
