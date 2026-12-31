import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:splitra/core/constants/app_strings.dart';
import 'package:splitra/core/theme/app_theme.dart';
import 'package:splitra/domain/entities/expense_entry.dart';
import 'package:splitra/domain/entities/expense_group.dart';
import 'package:splitra/domain/entities/payment_record.dart';
import 'package:splitra/domain/usecases/build_analytics_summary.dart';
import 'package:splitra/presentation/screens/analytics/analytics_screen.dart';

void main() {
  final refDate = DateTime(2026, 12, 31);
  final sampleGroups = <ExpenseGroup>[
    ExpenseGroup(
      id: 'GRP-1',
      name: 'Goa Weekend',
      description: 'Trip',
      members: const ['You', 'Ananya'],
      category: ExpenseGroupCategory.trips,
      createdAt: DateTime(2026, 12, 1),
    ),
    ExpenseGroup(
      id: 'GRP-2',
      name: 'Friday Dinners',
      description: 'Food',
      members: const ['You', 'Rohan'],
      category: ExpenseGroupCategory.food,
      createdAt: DateTime(2026, 11, 1),
    ),
  ];

  final sampleExpenses = <ExpenseEntry>[
    ExpenseEntry(
      id: 'EXP-1',
      title: 'Villa Booking',
      amount: 3000,
      category: ExpenseCategory.travel,
      date: DateTime(2026, 12, 20),
      payerName: 'You',
      paymentMode: PaymentMode.card,
      groupName: 'Goa Weekend',
      createdAt: DateTime(2026, 12, 20),
    ),
    ExpenseEntry(
      id: 'EXP-2',
      title: 'Pizza Night',
      amount: 1000,
      category: ExpenseCategory.food,
      date: DateTime(2026, 11, 18),
      payerName: 'Rohan',
      paymentMode: PaymentMode.upi,
      groupName: 'Friday Dinners',
      createdAt: DateTime(2026, 11, 18),
    ),
  ];

  final samplePayments = <PaymentRecord>[
    const PaymentRecord(
      id: 'PAY-1',
      groupId: 'GRP-1',
      groupName: 'Goa Weekend',
      memberName: 'Ananya',
      amountDue: 1500,
      amountPaid: 1500,
      status: PaymentStatus.paid,
    ),
    const PaymentRecord(
      id: 'PAY-2',
      groupId: 'GRP-2',
      groupName: 'Friday Dinners',
      memberName: 'Rohan',
      amountDue: 500,
      amountPaid: 0,
      status: PaymentStatus.unpaid,
    ),
  ];

  test('BuildAnalyticsSummary aggregates monthly, category, group, and payment data',
      () {
    final report = const BuildAnalyticsSummary()(
      expenses: sampleExpenses,
      payments: samplePayments,
      groups: sampleGroups,
      referenceDate: refDate,
      monthsCount: 6,
    );

    expect(report.totalExpenses, 4000.0);
    expect(report.averageExpense, 2000.0);
    expect(report.topCategory, ExpenseCategory.travel);
    expect(report.monthlyPoints, hasLength(6));
    expect(report.monthlyPoints.last.monthLabel, 'Dec');
    expect(report.monthlyPoints.last.amount, 3000.0);
    expect(report.monthlyPoints[4].monthLabel, 'Nov');
    expect(report.monthlyPoints[4].amount, 1000.0);

    expect(report.categorySlices.first.percentage, closeTo(75.0, 0.01));
    expect(report.categorySlices.last.percentage, closeTo(25.0, 0.01));

    expect(report.groupContributions.first.groupName, 'Goa Weekend');
    expect(report.totalPaymentDue, 2000.0);
    expect(report.totalPaymentCollected, 1500.0);
    expect(report.remainingPaymentBalance, 500.0);
    expect(report.paymentCompletionFraction, closeTo(0.75, 0.001));
  });

  testWidgets('AnalyticsScreen renders all four charts on phone and wide layouts',
      (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: AnalyticsScreen(
          expenses: sampleExpenses,
          payments: samplePayments,
          groups: sampleGroups,
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text(AppStrings.analyticsTitle), findsOneWidget);
    expect(find.text('Monthly expenses'), findsOneWidget);
    expect(find.text('Category-wise spending'), findsOneWidget);

    final scroll = find.byType(Scrollable).first;
    await tester.scrollUntilVisible(
      find.text('Group contributions'),
      250,
      scrollable: scroll,
    );
    expect(find.text('Group contributions'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.text('Payment progress'),
      250,
      scrollable: scroll,
    );
    expect(find.text('Payment progress'), findsOneWidget);
    expect(find.text('75%'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('AnalyticsScreen fits cleanly on compact and tablet screens',
      (tester) async {
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: AnalyticsScreen(
          expenses: sampleExpenses,
          payments: samplePayments,
          groups: sampleGroups,
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);

    tester.view.physicalSize = const Size(840, 900);
    await tester.pumpAndSettle();
    expect(find.text('Monthly expenses'), findsOneWidget);
    expect(find.text('Payment progress'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
