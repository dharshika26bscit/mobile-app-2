import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:splitra/core/constants/app_strings.dart';
import 'package:splitra/core/theme/app_theme.dart';
import 'package:splitra/data/models/payment_record_model.dart';
import 'package:splitra/domain/entities/payment_record.dart';
import 'package:splitra/domain/usecases/build_payment_summary.dart';
import 'package:splitra/presentation/screens/payments/payments_screen.dart';
import 'package:splitra/presentation/widgets/payment_confirmation_sheet.dart';

void main() {
  final sampleRecords = <PaymentRecord>[
    const PaymentRecord(
      id: 'PAY-1',
      groupId: 'GRP-GOA201',
      groupName: 'Goa Weekend',
      memberName: 'Rohan',
      amountDue: 1000,
      amountPaid: 1000,
      status: PaymentStatus.paid,
      paymentMethod: 'UPI',
    ),
    const PaymentRecord(
      id: 'PAY-2',
      groupId: 'GRP-GOA201',
      groupName: 'Goa Weekend',
      memberName: 'Ananya',
      amountDue: 600,
      amountPaid: 200,
      status: PaymentStatus.unpaid,
      note: 'Partial payment',
    ),
  ];

  group('BuildPaymentSummary & PaymentRecordModel', () {
    const summaryBuilder = BuildPaymentSummary();

    test('computes paid/unpaid lists, contributions, and remaining balance',
        () {
      final summary = summaryBuilder(sampleRecords);

      expect(summary.totalDue, 1600.0);
      expect(summary.totalContributions, 1200.0);
      expect(summary.remainingBalance, 400.0);
      expect(summary.paidCount, 1);
      expect(summary.unpaidCount, 1);
      expect(summary.paidMembers.single.memberName, 'Rohan');
      expect(summary.unpaidMembers.single.memberName, 'Ananya');
      expect(summary.completionFraction, closeTo(0.75, 0.001));
    });

    test('round-trips PaymentRecordModel cleanly', () {
      final record = PaymentRecord(
        id: 'PAY-99',
        groupId: 'GRP-DIN403',
        groupName: 'Friday Dinners',
        memberName: 'Diya',
        amountDue: 520,
        amountPaid: 520,
        status: PaymentStatus.paid,
        paidAt: DateTime(2026, 12, 31, 14, 0),
        paymentMethod: 'Card',
        note: 'Settled',
      );
      final json = PaymentRecordModel.fromEntity(record).toJson();
      final restored = PaymentRecordModel.fromJson(json).toEntity();

      expect(restored.id, record.id);
      expect(restored.memberName, 'Diya');
      expect(restored.isPaid, isTrue);
      expect(restored.remainingBalance, 0.0);
      expect(restored.paymentMethod, 'Card');
    });
  });

  testWidgets(
      'PaymentsScreen updates payment status and totals only after confirmation',
      (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    var records = [...sampleRecords];

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: PaymentsScreen(
          records: records,
          onUpdateRecord: (updated) async {
            records = records
                .map((r) => r.id == updated.id ? updated : r)
                .toList();
          },
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('₹1200.00'), findsOneWidget);
    expect(find.text('1 of 2 paid'), findsOneWidget);

    // Open confirmation sheet for Ananya and Cancel -> no change.
    final scroll = find.byType(Scrollable).first;
    await tester.scrollUntilVisible(
      find.text(AppStrings.confirmPaymentCta),
      250,
      scrollable: scroll,
    );
    await tester.ensureVisible(find.text(AppStrings.confirmPaymentCta).first);
    await tester.pumpAndSettle();
    await tester.tap(find.text(AppStrings.confirmPaymentCta).first);
    await tester.pumpAndSettle();
    expect(find.byType(PaymentConfirmationSheet), findsOneWidget);

    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(records.last.isPaid, isFalse);

    // Re-open confirmation sheet and Confirm paid -> totals update.
    await tester.tap(find.text(AppStrings.confirmPaymentCta).first);
    await tester.pumpAndSettle();
    final confirmBtn = find.descendant(
      of: find.byType(PaymentConfirmationSheet),
      matching: find.text(AppStrings.confirmPaymentCta),
    );
    await tester.ensureVisible(confirmBtn);
    await tester.tap(confirmBtn);
    await tester.pumpAndSettle();

    expect(records.last.isPaid, isTrue);
    await tester.scrollUntilVisible(
      find.text('2 of 2 paid'),
      -250,
      scrollable: scroll,
    );
    expect(find.text('₹1600.00'), findsOneWidget);
    expect(find.text('2 of 2 paid'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('PaymentConfirmationSheet fits cleanly on compact screens',
      (tester) async {
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: Scaffold(
          body: PaymentConfirmationSheet(
            record: sampleRecords.last,
            markAsPaid: true,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text(AppStrings.confirmPaymentTitle), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
