import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:splitra/core/constants/app_strings.dart';
import 'package:splitra/core/errors/failures.dart';
import 'package:splitra/core/theme/app_theme.dart';
import 'package:splitra/data/models/expense_entry_model.dart';
import 'package:splitra/domain/entities/expense_entry.dart';
import 'package:splitra/domain/entities/expense_group.dart';
import 'package:splitra/domain/usecases/create_expense_entry.dart';
import 'package:splitra/presentation/screens/activity/activity_screen.dart';
import 'package:splitra/presentation/screens/expenses/expense_entry_screen.dart';
import 'package:splitra/presentation/widgets/expense_details_sheet.dart';

void main() {
  final sampleGroup = ExpenseGroup(
    id: 'GRP-GOA201',
    name: 'Goa Weekend',
    description: 'Trip expenses',
    members: const ['You', 'Ananya', 'Rohan'],
    category: ExpenseGroupCategory.trips,
    createdAt: DateTime(2026, 12, 28),
  );

  group('CreateExpenseEntry & ExpenseEntryModel', () {
    const useCase = CreateExpenseEntry();

    test('validates title, amount, and payer details', () {
      expect(
        () => useCase(
          title: 'X',
          amount: 100,
          category: ExpenseCategory.food,
          date: DateTime(2026, 12, 31),
          description: '',
          payerName: 'You',
          paymentMode: PaymentMode.upi,
          existingExpenses: const [],
        ),
        throwsA(isA<ValidationFailure>()),
      );
      expect(
        () => useCase(
          title: 'Dinner',
          amount: 0,
          category: ExpenseCategory.food,
          date: DateTime(2026, 12, 31),
          description: '',
          payerName: 'You',
          paymentMode: PaymentMode.upi,
          existingExpenses: const [],
        ),
        throwsA(isA<ValidationFailure>()),
      );
      expect(
        () => useCase(
          title: 'Dinner',
          amount: 500,
          category: ExpenseCategory.food,
          date: DateTime(2026, 12, 31),
          description: '',
          payerName: ' ',
          paymentMode: PaymentMode.upi,
          existingExpenses: const [],
        ),
        throwsA(isA<ValidationFailure>()),
      );
    });

    test('creates unique EXP-XXXXXX IDs and round-trips JSON model', () {
      final entry = useCase(
        title: '  Scooter Rental  ',
        amount: 950.5,
        category: ExpenseCategory.travel,
        date: DateTime(2026, 12, 31),
        description: '  Two scooters for beach day  ',
        payerName: 'Ananya',
        paymentMode: PaymentMode.card,
        existingExpenses: const [],
        groupId: sampleGroup.id,
        groupName: sampleGroup.name,
      );

      expect(entry.id, matches(RegExp(r'^EXP-[A-Z0-9]{6}$')));
      expect(entry.title, 'Scooter Rental');
      expect(entry.description, 'Two scooters for beach day');

      final json = ExpenseEntryModel.fromEntity(entry).toJson();
      final restored = ExpenseEntryModel.fromJson(json).toEntity();
      expect(restored.id, entry.id);
      expect(restored.amount, entry.amount);
      expect(restored.category, ExpenseCategory.travel);
      expect(restored.paymentMode, PaymentMode.card);
      expect(restored.payerName, 'Ananya');
      expect(restored.groupName, 'Goa Weekend');
    });
  });

  testWidgets(
      'ExpenseEntryScreen saves expense and displays it in ActivityScreen list',
      (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    var expenses = <ExpenseEntry>[];

    await tester.pumpWidget(
      StatefulBuilder(
        builder: (context, setState) {
          return MaterialApp(
            theme: AppTheme.light,
            home: Builder(
              builder: (navContext) {
                return ActivityScreen(
                  expenses: expenses,
                  onAddExpense: () async {
                    final created = await ExpenseEntryScreen.open(
                      navContext,
                      groups: [sampleGroup],
                      existingExpenses: expenses,
                    );
                    if (created != null) {
                      setState(() => expenses = [created, ...expenses]);
                    }
                  },
                );
              },
            ),
          );
        },
      ),
    );

    // Open full ExpenseEntryScreen from Activity AppBar action.
    await tester.tap(find.byTooltip(AppStrings.addExpense));
    await tester.pumpAndSettle();
    expect(find.byType(ExpenseEntryScreen), findsOneWidget);

    await tester.enterText(
      find.widgetWithText(TextFormField, AppStrings.expenseTitleLabel),
      'Sunset Dinner',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, AppStrings.expenseAmountLabel),
      '1280',
    );

    // Select Travel category.
    await tester.ensureVisible(find.widgetWithText(ChoiceChip, 'Travel'));
    await tester.tap(find.widgetWithText(ChoiceChip, 'Travel'));
    await tester.pumpAndSettle();

    // Add description.
    await tester.ensureVisible(
      find.widgetWithText(TextFormField, AppStrings.expenseDescriptionLabel),
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, AppStrings.expenseDescriptionLabel),
      'Seafood shack near Anjuna beach',
    );

    // Choose payer and payment mode.
    await tester.ensureVisible(find.widgetWithText(ChoiceChip, 'Ananya'));
    await tester.tap(find.widgetWithText(ChoiceChip, 'Ananya'));
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.widgetWithText(ChoiceChip, 'Card'));
    await tester.tap(find.widgetWithText(ChoiceChip, 'Card'));
    await tester.pumpAndSettle();

    // Save expense.
    final saveButton =
        find.widgetWithText(FilledButton, AppStrings.saveExpenseCta);
    await tester.ensureVisible(saveButton);
    await tester.tap(saveButton);
    await tester.pumpAndSettle();

    expect(expenses, hasLength(1));
    expect(find.text('Sunset Dinner'), findsOneWidget);
    expect(find.text('-₹1280.00'), findsOneWidget);
    expect(find.textContaining('Ananya paid • Card'), findsOneWidget);

    // Open expense details sheet.
    await tester.tap(find.text('Sunset Dinner'));
    await tester.pumpAndSettle();
    expect(find.byType(ExpenseDetailsSheet), findsOneWidget);
    expect(find.text('Seafood shack near Anjuna beach'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('ExpenseEntryScreen renders without overflow on compact screens',
      (tester) async {
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: ExpenseEntryScreen(
          groups: [sampleGroup],
          existingExpenses: const [],
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text(AppStrings.quickAddTitle), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
