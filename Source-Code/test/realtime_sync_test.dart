import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:splitra/app.dart';
import 'package:splitra/data/repositories/realtime_sync_service.dart';
import 'package:splitra/domain/entities/expense_entry.dart';
import 'package:splitra/domain/entities/sync_event.dart';

void main() {
  group('SyncEvent & LocalRealtimeSyncService', () {
    test('round-trips SyncEvent JSON and broadcasts events to listeners',
        () async {
      final service = LocalRealtimeSyncService();
      addTearDown(service.dispose);

      final received = <SyncEvent>[];
      final sub = service.eventStream.listen(received.add);
      addTearDown(sub.cancel);

      final event = SyncEvent(
        id: 'SYN-1',
        action: SyncActionType.requestApproved,
        actorName: 'Rohan',
        summary: 'Rohan approved ₹750.00 for Dinner.',
        timestamp: DateTime(2026, 12, 31, 15, 25),
        groupId: 'GRP-1',
        groupName: 'Goa Weekend',
        isRemote: true,
      );

      final decoded = SyncEvent.fromJson(event.toJson(), isRemote: true);
      expect(decoded.id, event.id);
      expect(decoded.action, SyncActionType.requestApproved);
      expect(decoded.actorName, 'Rohan');
      expect(decoded.isRemote, isTrue);

      await service.publishEvent(decoded);
      await Future<void>.delayed(Duration.zero);

      expect(received, hasLength(1));
      expect(service.recentEvents.first.summary, event.summary);
      expect(service.currentStatus, SyncStatus.localLive);
    });
  });

  testWidgets(
      'SplitraApp updates dashboard in real time when remote member adds expense or approves request',
      (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final sync = LocalRealtimeSyncService();
    addTearDown(sync.dispose);

    await tester.pumpWidget(SplitraApp(skipIntro: true, realtimeSync: sync));
    await tester.pumpAndSettle();

    expect(find.text('Local live sync'), findsOneWidget);

    // Simulate another group member adding a new expense remotely.
    final remoteExpense = ExpenseEntry(
      id: 'EXP-REMOTE-1',
      title: 'Airport taxi',
      amount: 1250,
      category: ExpenseCategory.travel,
      date: DateTime.now(),
      description: 'Shared cab from airport',
      payerName: 'Rohan',
      paymentMode: PaymentMode.upi,
      groupName: 'Goa Weekend',
      createdAt: DateTime.now(),
    );
    sync.emitExpenses([remoteExpense]);
    await sync.publishEvent(
      SyncEvent(
        id: 'SYN-REMOTE-1',
        action: SyncActionType.expenseCreated,
        actorName: 'Rohan',
        summary: 'Rohan added "Airport taxi" (₹1250.00).',
        timestamp: DateTime.now(),
        groupName: 'Goa Weekend',
        isRemote: true,
      ),
    );
    await tester.pumpAndSettle();

    // Dashboard total updates automatically from the live stream.
    expect(find.text('₹1250.00'), findsWidgets);

    // Open Live Sync Activity Sheet and verify remote event appears.
    await tester.tap(find.textContaining('Local live sync'));
    await tester.pumpAndSettle();
    expect(find.text('Real-time sync'), findsOneWidget);
    expect(find.text('Rohan added "Airport taxi" (₹1250.00).'), findsOneWidget);
    expect(find.text('Member'), findsOneWidget);
  });

  testWidgets('LiveSyncChip renders cleanly on compact 320x640 screen',
      (tester) async {
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final sync = LocalRealtimeSyncService();
    addTearDown(sync.dispose);

    await tester.pumpWidget(SplitraApp(skipIntro: true, realtimeSync: sync));
    await tester.pumpAndSettle();
    expect(find.text('Local live sync'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
