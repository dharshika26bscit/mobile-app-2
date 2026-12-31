import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:splitra/app.dart';
import 'package:splitra/core/constants/app_constants.dart';
import 'package:splitra/core/constants/app_strings.dart';
import 'package:splitra/core/utils/currency_formatter.dart';
import 'package:splitra/data/datasources/local_storage_service.dart';
import 'package:splitra/data/repositories/local_expense_repository.dart';
import 'package:splitra/data/repositories/local_group_repository.dart';
import 'package:splitra/data/repositories/local_payment_repository.dart';
import 'package:splitra/domain/entities/expense_split.dart';
import 'package:splitra/domain/usecases/calculate_expense_split.dart';

void main() {
  group('QA calculation fixes', () {
    test('CurrencyFormatter handles negative zero, NaN, and Infinity safely',
        () {
      expect(CurrencyFormatter.format(-0.001), '₹0.00');
      expect(CurrencyFormatter.format(double.nan), '₹0.00');
      expect(CurrencyFormatter.format(double.infinity), '₹0.00');
      expect(CurrencyFormatter.format(-12.5), '-₹12.50');
    });

    test('CalculateExpenseSplit rejects 1-paise custom amount mismatch', () {
      const calculator = CalculateExpenseSplit();
      final result = calculator.calculate(
        totalAmount: 100.00,
        members: const ['You', 'Ananya'],
        method: SplitMethod.custom,
        customAmounts: const {'You': 50.00, 'Ananya': 49.99},
      );
      expect(result.isValid, isFalse);
      expect(result.errorMessage, contains('0.01'));
    });
  });

  group('QA corrupted storage recovery', () {
    test('repositories recover cleanly when persisted JSON has invalid types',
        () async {
      SharedPreferences.setMockInitialValues({
        AppConstants.expensesStorageKey: '[{"amount":"not-a-number"}]',
        AppConstants.groupsStorageKey: '[{"members":123,"balance":"bad"}]',
        AppConstants.paymentsStorageKey: '[{"amountDue":"oops"}]',
      });
      final storage = await LocalStorageService.create();

      expect(LocalExpenseRepository(storage).loadExpenses(), isNotEmpty);
      expect(LocalGroupRepository(storage).loadGroups(), isNotEmpty);
      expect(LocalPaymentRepository(storage).loadPayments(), isNotEmpty);
    });
  });

  testWidgets('QA end-to-end navigation across all screens with zero errors',
      (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    SharedPreferences.setMockInitialValues({});
    final storage = await LocalStorageService.create();

    await tester.pumpWidget(SplitraApp(localStorage: storage, skipIntro: true));
    await tester.pumpAndSettle();

    Future<void> openAndPopTooltip(String tooltip, String expectedTitle) async {
      await tester.tap(find.byTooltip(tooltip));
      await tester.pumpAndSettle();
      expect(find.text(expectedTitle), findsWidgets);
      Navigator.of(tester.element(find.text(expectedTitle).first)).pop();
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    }

    // Header pushed screens
    await openAndPopTooltip(
      AppStrings.analyticsTitle,
      AppStrings.analyticsTitle,
    );
    await openAndPopTooltip(
      AppStrings.notificationsTitle,
      AppStrings.notificationsTitle,
    );

    // Global search pushed screen
    await tester.tap(find.text(AppStrings.globalSearchHint));
    await tester.pumpAndSettle();
    expect(find.text(AppStrings.globalSearchTitle), findsOneWidget);
    Navigator.of(tester.element(find.text(AppStrings.globalSearchTitle))).pop();
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);

    // Real-time sync modal sheet
    await tester.tap(find.textContaining('Local live sync'));
    await tester.pumpAndSettle();
    expect(find.text('Real-time sync'), findsOneWidget);
    Navigator.of(tester.element(find.text('Real-time sync'))).pop();
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);

    // Quick action pushed screens (Payments / Requests)
    final homeScroll = find.byType(Scrollable).first;
    await tester.scrollUntilVisible(
      find.text(AppStrings.settleUp),
      200,
      scrollable: homeScroll,
    );
    await tester.tap(find.text(AppStrings.settleUp).last);
    await tester.pumpAndSettle();
    expect(find.text(AppStrings.paymentsTitle), findsOneWidget);
    Navigator.of(tester.element(find.text(AppStrings.paymentsTitle))).pop();
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);

    // Bottom navigation tabs
    final navBar = find.byType(NavigationBar);
    for (final tabLabel in const [
      AppStrings.navGroups,
      AppStrings.navActivity,
      AppStrings.navProfile,
      AppStrings.navHome,
    ]) {
      await tester.tap(find.descendant(of: navBar, matching: find.text(tabLabel)));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    }
  });
}
