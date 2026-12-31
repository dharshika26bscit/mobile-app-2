import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:splitra/core/constants/app_strings.dart';
import 'package:splitra/core/theme/app_theme.dart';
import 'package:splitra/data/models/payment_reminder_model.dart';
import 'package:splitra/domain/entities/expense_request.dart';
import 'package:splitra/domain/entities/payment_record.dart';
import 'package:splitra/domain/entities/payment_reminder.dart';
import 'package:splitra/domain/usecases/sync_automatic_reminders.dart';
import 'package:splitra/presentation/screens/reminders/reminders_screen.dart';

void main() {
  final now = DateTime(2026, 12, 31, 12, 0);

  final sampleRequests = <ExpenseRequest>[
    ExpenseRequest(
      id: 'REQ-1',
      groupName: 'Goa Weekend',
      senderName: 'You',
      recipientName: 'Ananya',
      amount: 720,
      reason: 'Villa deposit',
      dueDate: now.add(const Duration(days: 3)),
      status: ExpenseRequestStatus.pending,
      createdAt: now,
    ),
    ExpenseRequest(
      id: 'REQ-2',
      groupName: 'Friday Dinners',
      senderName: 'You',
      recipientName: 'Diya',
      amount: 440,
      reason: 'Pizza night',
      dueDate: now.add(const Duration(days: 2)),
      status: ExpenseRequestStatus.accepted,
      createdAt: now,
    ),
  ];

  final samplePayments = <PaymentRecord>[
    const PaymentRecord(
      id: 'PAY-1',
      groupId: 'GRP-1',
      groupName: 'Flat 3B Expenses',
      memberName: 'Vikram',
      amountDue: 480,
      amountPaid: 200,
      status: PaymentStatus.unpaid,
      note: 'Partial payment received',
    ),
    const PaymentRecord(
      id: 'PAY-2',
      groupId: 'GRP-2',
      groupName: 'Goa Weekend',
      memberName: 'Rohan',
      amountDue: 720,
      amountPaid: 720,
      status: PaymentStatus.paid,
    ),
  ];

  group('SyncAutomaticReminders & PaymentReminderModel', () {
    const syncUseCase = SyncAutomaticReminders();

    test('creates reminders only for pending requests and unpaid balances', () {
      final reminders = syncUseCase(
        existing: const [],
        requests: sampleRequests,
        payments: samplePayments,
        now: now,
      );

      expect(reminders, hasLength(2));
      final reqReminder = reminders.firstWhere(
        (r) => r.sourceType == ReminderSourceType.pendingRequest,
      );
      final payReminder = reminders.firstWhere(
        (r) => r.sourceType == ReminderSourceType.unpaidBalance,
      );
      expect(reqReminder.amount, 720);
      expect(payReminder.amount, 280);
      expect(reqReminder.isCompleted, isFalse);
      expect(payReminder.isCompleted, isFalse);
    });

    test('preserves completed status across re-sync and round-trips JSON', () {
      final initial = syncUseCase(
        existing: const [],
        requests: sampleRequests,
        payments: samplePayments,
        now: now,
      );
      final completedFirst = initial.first.copyWith(
        isCompleted: true,
        completedAt: now,
      );

      final resynced = syncUseCase(
        existing: [completedFirst, initial.last],
        requests: sampleRequests,
        payments: samplePayments,
        now: now,
      );
      expect(
        resynced.firstWhere((r) => r.id == completedFirst.id).isCompleted,
        isTrue,
      );

      final json = PaymentReminderModel.fromEntity(completedFirst).toJson();
      final restored = PaymentReminderModel.fromJson(json).toEntity();
      expect(restored.id, completedFirst.id);
      expect(restored.isCompleted, isTrue);
      expect(restored.sourceType, completedFirst.sourceType);
    });
  });

  testWidgets(
      'RemindersScreen displays reminder dates and toggles completed state',
      (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    var reminders = const SyncAutomaticReminders()(
      existing: const [],
      requests: sampleRequests,
      payments: samplePayments,
      now: DateTime.now(),
    );

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: RemindersScreen(
          reminders: reminders,
          onToggleCompleted: (id, completed) async {
            reminders = reminders
                .map(
                  (r) => r.id == id
                      ? r.copyWith(
                          isCompleted: completed,
                          completedAt: completed ? DateTime.now() : null,
                          clearCompletedAt: !completed,
                        )
                      : r,
                )
                .toList();
          },
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text(AppStrings.remindersTitle), findsOneWidget);
    expect(find.text('Active reminders (2)'), findsOneWidget);
    expect(find.text('Pending request: Ananya'), findsOneWidget);
    expect(find.text('Unpaid balance: Vikram'), findsOneWidget);

    // Mark first reminder completed.
    await tester.tap(find.text(AppStrings.markCompletedCta).first);
    await tester.pumpAndSettle();

    expect(reminders.any((r) => r.isCompleted), isTrue);
    expect(find.text('Active reminders (1)'), findsOneWidget);
    expect(find.text('Completed reminders (1)'), findsOneWidget);

    // Reopen completed reminder.
    await tester.ensureVisible(find.text(AppStrings.reopenReminderCta).first);
    await tester.tap(find.text(AppStrings.reopenReminderCta).first);
    await tester.pumpAndSettle();

    expect(reminders.every((r) => !r.isCompleted), isTrue);
    expect(find.text('Active reminders (2)'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('RemindersScreen fits cleanly on compact mobile screens',
      (tester) async {
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final reminders = const SyncAutomaticReminders()(
      existing: const [],
      requests: sampleRequests,
      payments: samplePayments,
      now: DateTime.now(),
    );

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: RemindersScreen(
          reminders: reminders,
          onToggleCompleted: (_, _) async {},
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text(AppStrings.remindersTitle), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
