import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:splitra/core/constants/app_strings.dart';
import 'package:splitra/core/theme/app_theme.dart';
import 'package:splitra/domain/entities/expense_entry.dart';
import 'package:splitra/domain/entities/expense_group.dart';
import 'package:splitra/domain/entities/group_member.dart';
import 'package:splitra/domain/entities/payment_record.dart';
import 'package:splitra/domain/entities/search_models.dart';
import 'package:splitra/domain/usecases/global_search_usecase.dart';
import 'package:splitra/presentation/screens/search/global_search_screen.dart';
import 'package:splitra/presentation/widgets/search_filter_sheet.dart';

void main() {
  final now = DateTime(2026, 12, 31);

  final sampleGroups = <ExpenseGroup>[
    ExpenseGroup(
      id: 'GRP-GOA201',
      name: 'Goa Weekend',
      description: 'Villa & beach scooters',
      members: const ['You', 'Ananya'],
      memberProfiles: [
        GroupMember(
          id: 'MEM-1',
          name: 'You',
          email: 'you@splitra.app',
          role: MemberRole.admin,
          status: ParticipationStatus.active,
          inviteMethod: MemberInviteMethod.manual,
          joinedAt: now.subtract(const Duration(days: 2)),
        ),
        GroupMember(
          id: 'MEM-2',
          name: 'Ananya',
          email: 'ananya@splitra.app',
          role: MemberRole.coAdmin,
          status: ParticipationStatus.pending,
          inviteMethod: MemberInviteMethod.email,
          joinedAt: now.subtract(const Duration(days: 1)),
        ),
      ],
      category: ExpenseGroupCategory.trips,
      createdAt: now.subtract(const Duration(days: 5)),
      balance: 1800,
    ),
  ];

  final sampleExpenses = <ExpenseEntry>[
    ExpenseEntry(
      id: 'EXP-1',
      title: 'Beachfront Villa',
      amount: 2400,
      category: ExpenseCategory.travel,
      date: now,
      payerName: 'You',
      paymentMode: PaymentMode.card,
      groupName: 'Goa Weekend',
      createdAt: now,
    ),
    ExpenseEntry(
      id: 'EXP-2',
      title: 'Old Coffee Run',
      amount: 320,
      category: ExpenseCategory.food,
      date: now.subtract(const Duration(days: 40)),
      payerName: 'Ananya',
      paymentMode: PaymentMode.upi,
      groupName: 'Goa Weekend',
      createdAt: now.subtract(const Duration(days: 40)),
    ),
  ];

  final samplePayments = <PaymentRecord>[
    PaymentRecord(
      id: 'PAY-1',
      groupId: 'GRP-GOA201',
      groupName: 'Goa Weekend',
      memberName: 'Rohan',
      amountDue: 900,
      amountPaid: 0,
      status: PaymentStatus.unpaid,
    ),
  ];

  group('GlobalSearchUseCase', () {
    const useCase = GlobalSearchUseCase();

    test('indexes groups, members, expenses, and transactions', () {
      final index = useCase.buildIndex(
        groups: sampleGroups,
        expenses: sampleExpenses,
        payments: samplePayments,
        fallbackDate: now,
      );

      // 1 group + 2 members + 2 expenses + 1 transaction = 6
      expect(index, hasLength(6));
      expect(
        useCase.applyFilters(
          items: index,
          criteria: const SearchFilterCriteria(entityType: SearchEntityType.group),
          now: now,
        ),
        hasLength(1),
      );
      expect(
        useCase.applyFilters(
          items: index,
          criteria: const SearchFilterCriteria(entityType: SearchEntityType.member),
          now: now,
        ),
        hasLength(2),
      );
      expect(
        useCase.applyFilters(
          items: index,
          criteria: const SearchFilterCriteria(entityType: SearchEntityType.expense),
          now: now,
        ),
        hasLength(2),
      );
      expect(
        useCase.applyFilters(
          items: index,
          criteria: const SearchFilterCriteria(
            entityType: SearchEntityType.transaction,
          ),
          now: now,
        ),
        hasLength(1),
      );
    });

    test('filters by query, date, amount, category, and status', () {
      final index = useCase.buildIndex(
        groups: sampleGroups,
        expenses: sampleExpenses,
        payments: samplePayments,
        fallbackDate: now,
      );

      expect(
        useCase.applyFilters(
          items: index,
          criteria: const SearchFilterCriteria(query: 'ananya@splitra.app'),
          now: now,
        ),
        hasLength(1),
      );
      expect(
        useCase.applyFilters(
          items: index,
          criteria: const SearchFilterCriteria(
            datePreset: DateRangePreset.last7Days,
            entityType: SearchEntityType.expense,
          ),
          now: now,
        ),
        hasLength(1),
      );
      expect(
        useCase.applyFilters(
          items: index,
          criteria: const SearchFilterCriteria(
            amountPreset: AmountRangePreset.under500,
          ),
          now: now,
        ),
        hasLength(1),
      );
      expect(
        useCase.applyFilters(
          items: index,
          criteria: const SearchFilterCriteria(
            amountPreset: AmountRangePreset.from500To1500,
          ),
          now: now,
        ),
        hasLength(1),
      );
      expect(
        useCase.applyFilters(
          items: index,
          criteria: const SearchFilterCriteria(category: 'Travel'),
          now: now,
        ),
        hasLength(1),
      );
      expect(
        useCase.applyFilters(
          items: index,
          criteria: const SearchFilterCriteria(status: 'Pending'),
          now: now,
        ),
        hasLength(2), // Ananya (member) + Rohan (payment)
      );
    });
  });

  testWidgets(
      'GlobalSearchScreen searches across entities and applies multi-facet filters',
      (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: GlobalSearchScreen(
          groups: sampleGroups,
          expenses: sampleExpenses,
          payments: samplePayments,
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('6 results'), findsOneWidget);

    // Scope to Members only.
    await tester.tap(find.widgetWithText(FilterChip, 'Members'));
    await tester.pumpAndSettle();
    expect(find.text('2 results'), findsOneWidget);
    expect(find.text('Ananya'), findsOneWidget);

    // Reset back to All and search by keyword.
    await tester.tap(find.widgetWithText(FilterChip, 'All'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'rohan');
    await tester.pumpAndSettle();
    expect(find.text('1 result'), findsOneWidget);
    expect(find.text('Rohan balance due'), findsOneWidget);

    // Clear query and open filter sheet for amount & status.
    await tester.tap(find.byTooltip(AppStrings.clearFilter));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip(AppStrings.filtersLabel));
    await tester.pumpAndSettle();
    expect(find.byType(SearchFilterSheet), findsOneWidget);

    await tester.tap(find.widgetWithText(ChoiceChip, 'Over ₹1,500'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('${AppStrings.applyFiltersCta} (1)'));
    await tester.pumpAndSettle();

    expect(find.text('2 results'), findsOneWidget); // Goa Weekend + Beachfront Villa
    expect(tester.takeException(), isNull);
  });

  testWidgets('GlobalSearchScreen fits cleanly on compact mobile screens',
      (tester) async {
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: GlobalSearchScreen(
          groups: sampleGroups,
          expenses: sampleExpenses,
          payments: samplePayments,
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text(AppStrings.globalSearchTitle), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
