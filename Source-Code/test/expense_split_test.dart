import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:splitra/core/constants/app_strings.dart';
import 'package:splitra/core/theme/app_theme.dart';
import 'package:splitra/data/models/expense_entry_model.dart';
import 'package:splitra/domain/entities/expense_entry.dart';
import 'package:splitra/domain/entities/expense_group.dart';
import 'package:splitra/domain/entities/expense_split.dart';
import 'package:splitra/domain/usecases/calculate_expense_split.dart';
import 'package:splitra/presentation/screens/expenses/expense_entry_screen.dart';
import 'package:splitra/presentation/widgets/expense_details_sheet.dart';

void main() {
  const calculator = CalculateExpenseSplit();
  final sampleGroup = ExpenseGroup(
    id: 'GRP-GOA201',
    name: 'Goa Weekend',
    description: 'Trip costs',
    members: const ['You', 'Ananya', 'Rohan'],
    category: ExpenseGroupCategory.trips,
    createdAt: DateTime(2026, 12, 28),
  );

  group('CalculateExpenseSplit', () {
    test('splits equal amounts with exact paise rounding', () {
      final result = calculator.calculate(
        totalAmount: 100.0,
        members: const ['You', 'Ananya', 'Rohan'],
        method: SplitMethod.equal,
      );

      expect(result.isValid, isTrue);
      expect(result.shares, hasLength(3));
      expect(result.shares[0].amount, 33.34);
      expect(result.shares[1].amount, 33.33);
      expect(result.shares[2].amount, 33.33);
      final sum = result.shares.fold<double>(0, (a, s) => a + s.amount);
      expect(sum, closeTo(100.0, 0.001));
    });

    test('validates custom amount splits and reports remaining balance', () {
      final invalid = calculator.calculate(
        totalAmount: 1000.0,
        members: const ['You', 'Ananya'],
        method: SplitMethod.custom,
        customAmounts: const {'You': 600.0, 'Ananya': 250.0},
      );
      expect(invalid.isValid, isFalse);
      expect(invalid.errorMessage, contains('150.00'));

      final valid = calculator.calculate(
        totalAmount: 1000.0,
        members: const ['You', 'Ananya'],
        method: SplitMethod.custom,
        customAmounts: const {'You': 600.0, 'Ananya': 400.0},
      );
      expect(valid.isValid, isTrue);
      expect(valid.shares[0].percentage, 60.0);
      expect(valid.shares[1].percentage, 40.0);
    });

    test('validates percentage splits and balances total to exact amount', () {
      final invalid = calculator.calculate(
        totalAmount: 1000.0,
        members: const ['You', 'Ananya'],
        method: SplitMethod.percentage,
        percentages: const {'You': 50.0, 'Ananya': 30.0},
      );
      expect(invalid.isValid, isFalse);
      expect(invalid.errorMessage, contains('20.0%'));

      final valid = calculator.calculate(
        totalAmount: 100.0,
        members: const ['You', 'Ananya', 'Rohan'],
        method: SplitMethod.percentage,
        percentages: const {'You': 50.0, 'Ananya': 25.0, 'Rohan': 25.0},
      );
      expect(valid.isValid, isTrue);
      expect(valid.shares[0].amount, 50.0);
      expect(valid.shares[1].amount, 25.0);
      expect(valid.shares[2].amount, 25.0);
    });

    test('round-trips splitMethod and shares in ExpenseEntryModel', () {
      final entry = ExpenseEntry(
        id: 'EXP-SPL001',
        title: 'Dinner',
        amount: 900.0,
        category: ExpenseCategory.food,
        date: DateTime(2026, 12, 31),
        payerName: 'You',
        paymentMode: PaymentMode.upi,
        createdAt: DateTime(2026, 12, 31),
        splitMethod: SplitMethod.percentage,
        shares: const [
          MemberSplitShare(memberName: 'You', amount: 450, percentage: 50),
          MemberSplitShare(memberName: 'Ananya', amount: 450, percentage: 50),
        ],
      );

      final json = ExpenseEntryModel.fromEntity(entry).toJson();
      final restored = ExpenseEntryModel.fromJson(json).toEntity();
      expect(restored.splitMethod, SplitMethod.percentage);
      expect(restored.shares, hasLength(2));
      expect(restored.shares.first.amount, 450.0);
      expect(restored.shares.last.percentage, 50.0);
    });
  });

  testWidgets(
      'ExpenseEntryScreen displays live equal, custom, and percent splits',
      (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    ExpenseEntry? savedEntry;

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: Builder(
          builder: (navContext) {
            return Scaffold(
              body: Center(
                child: FilledButton(
                  onPressed: () async {
                    savedEntry = await ExpenseEntryScreen.open(
                      navContext,
                      groups: [sampleGroup],
                      existingExpenses: const [],
                    );
                  },
                  child: const Text('Open'),
                ),
              ),
            );
          },
        ),
      ),
    );

    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();

    await tester.enterText(
      find.widgetWithText(TextFormField, AppStrings.expenseTitleLabel),
      'Beach Cab',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, AppStrings.expenseAmountLabel),
      '900',
    );
    await tester.pumpAndSettle();

    // Scroll down to Split section (lazily built inside ListView).
    final entryList = find.byType(Scrollable).first;
    await tester.scrollUntilVisible(
      find.text('Equal'),
      250,
      scrollable: entryList,
    );
    await tester.pumpAndSettle();
    expect(find.text('₹300.00'), findsNWidgets(3));

    // Switch to Custom split mode.
    await tester.tap(find.text('Custom'));
    await tester.pumpAndSettle();
    expect(find.text('Even out'), findsOneWidget);

    // Switch to Percent split mode.
    await tester.tap(find.text(AppStrings.splitPercent));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.textContaining('Allocated ₹900.00 (100%)'),
      150,
      scrollable: entryList,
    );
    expect(find.textContaining('Allocated ₹900.00 (100%)'), findsOneWidget);

    // Save expense and verify split shares persisted on entity.
    final saveButton =
        find.widgetWithText(FilledButton, AppStrings.saveExpenseCta);
    await tester.ensureVisible(saveButton);
    await tester.tap(saveButton);
    await tester.pumpAndSettle();

    expect(savedEntry, isNotNull);
    expect(savedEntry!.splitMethod, SplitMethod.percentage);
    expect(savedEntry!.shares, hasLength(3));
    expect(tester.takeException(), isNull);
  });

  testWidgets('ExpenseDetailsSheet displays saved member share breakdown',
      (tester) async {
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final entry = ExpenseEntry(
      id: 'EXP-BRK001',
      title: 'Villa Dinner',
      amount: 1000,
      category: ExpenseCategory.food,
      date: DateTime(2026, 12, 31),
      payerName: 'You',
      paymentMode: PaymentMode.card,
      createdAt: DateTime(2026, 12, 31),
      splitMethod: SplitMethod.custom,
      shares: const [
        MemberSplitShare(memberName: 'You', amount: 600, percentage: 60),
        MemberSplitShare(memberName: 'Ananya', amount: 400, percentage: 40),
      ],
    );

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: Scaffold(body: ExpenseDetailsSheet(expense: entry)),
      ),
    );

    expect(find.text('Split breakdown'), findsOneWidget);
    expect(find.text('Custom amounts'), findsOneWidget);
    expect(find.text('₹600.00 (60.0%)'), findsOneWidget);
    expect(find.text('₹400.00 (40.0%)'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
