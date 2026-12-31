import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:splitra/core/constants/app_strings.dart';
import 'package:splitra/core/theme/app_theme.dart';
import 'package:splitra/domain/entities/expense_entry.dart';
import 'package:splitra/domain/entities/payment_record.dart';
import 'package:splitra/domain/entities/transaction_item.dart';
import 'package:splitra/domain/usecases/build_transaction_history.dart';
import 'package:splitra/presentation/screens/activity/activity_screen.dart';

void main() {
  final now = DateTime.now();
  final sampleExpenses = <ExpenseEntry>[
    ExpenseEntry(
      id: 'EXP-101',
      title: 'Beachfront Dinner',
      amount: 1200,
      category: ExpenseCategory.food,
      date: now,
      payerName: 'You',
      paymentMode: PaymentMode.card,
      groupName: 'Goa Weekend',
      createdAt: now,
    ),
    ExpenseEntry(
      id: 'EXP-102',
      title: 'Settled with Rohan',
      amount: 500,
      category: ExpenseCategory.settlement,
      date: now.subtract(const Duration(days: 10)),
      payerName: 'Rohan',
      paymentMode: PaymentMode.upi,
      groupName: 'Friday Dinners',
      createdAt: now.subtract(const Duration(days: 10)),
    ),
  ];

  final samplePayments = <PaymentRecord>[
    PaymentRecord(
      id: 'PAY-201',
      groupId: 'GRP-1',
      groupName: 'Goa Weekend',
      memberName: 'Ananya',
      amountDue: 700,
      amountPaid: 0,
      status: PaymentStatus.unpaid,
    ),
    PaymentRecord(
      id: 'PAY-202',
      groupId: 'GRP-2',
      groupName: 'Flat 3B Expenses',
      memberName: 'Vikram',
      amountDue: 450,
      amountPaid: 450,
      status: PaymentStatus.paid,
      paidAt: now.subtract(const Duration(days: 1)),
      paymentMethod: 'UPI',
    ),
  ];

  group('BuildTransactionHistory', () {
    const builder = BuildTransactionHistory();

    test('merges expenses and payments sorted newest first', () {
      final all = builder.build(
        expenses: sampleExpenses,
        payments: samplePayments,
      );
      expect(all, hasLength(4));
      for (var i = 0; i < all.length - 1; i++) {
        expect(all[i].date.isBefore(all[i + 1].date), isFalse);
      }
    });

    test('filters by query, kind, status, and category accurately', () {
      final all = builder.build(
        expenses: sampleExpenses,
        payments: samplePayments,
      );

      expect(
        builder.filter(items: all, query: 'beachfront'),
        hasLength(1),
      );
      expect(
        builder.filter(items: all, kind: TransactionKind.payment),
        hasLength(2),
      );
      expect(
        builder.filter(items: all, status: TransactionStatus.pending),
        hasLength(1),
      );
      expect(
        builder.filter(items: all, category: 'Food'),
        hasLength(1),
      );
      expect(
        builder.filter(items: all, query: 'PAY-202'),
        hasLength(1),
      );
    });
  });

  testWidgets(
      'ActivityScreen shows unified history with search, status, and category filters',
      (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: ActivityScreen(
          expenses: sampleExpenses,
          payments: samplePayments,
          onAddExpense: () {},
        ),
      ),
    );
    await tester.pumpAndSettle();

    // Both expenses and payment records appear initially.
    expect(find.text('Beachfront Dinner'), findsOneWidget);
    expect(find.text('Ananya balance due'), findsOneWidget);
    expect(find.text('Vikram payment'), findsOneWidget);

    // Filter to Pending transactions only.
    await tester.tap(find.widgetWithText(ChoiceChip, 'Pending'));
    await tester.pumpAndSettle();
    expect(find.text('Ananya balance due'), findsOneWidget);
    expect(find.text('Beachfront Dinner'), findsNothing);

    // Reset to All and search by keyword.
    await tester.tap(find.widgetWithText(ChoiceChip, 'All'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'rohan');
    await tester.pumpAndSettle();
    expect(find.text('Settled with Rohan'), findsOneWidget);
    expect(find.text('Beachfront Dinner'), findsNothing);

    // Unknown search shows empty state with clear button.
    await tester.enterText(find.byType(TextField), 'zzz-no-match');
    await tester.pumpAndSettle();
    expect(find.text(AppStrings.noActivityTitle), findsOneWidget);
    await tester.tap(find.text(AppStrings.clearFilter).last);
    await tester.pumpAndSettle();
    expect(find.text('Beachfront Dinner'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('ActivityScreen renders cleanly on compact mobile screens',
      (tester) async {
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: ActivityScreen(
          expenses: sampleExpenses,
          payments: samplePayments,
          onAddExpense: () {},
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text(AppStrings.navActivity), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
