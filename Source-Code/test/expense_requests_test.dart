import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:splitra/core/constants/app_strings.dart';
import 'package:splitra/core/errors/failures.dart';
import 'package:splitra/core/theme/app_theme.dart';
import 'package:splitra/data/models/expense_request_model.dart';
import 'package:splitra/domain/entities/expense_group.dart';
import 'package:splitra/domain/entities/expense_request.dart';
import 'package:splitra/domain/usecases/create_expense_request.dart';
import 'package:splitra/presentation/screens/requests/requests_screen.dart';
import 'package:splitra/presentation/widgets/send_request_sheet.dart';

void main() {
  final sampleGroup = ExpenseGroup(
    id: 'GRP-GOA201',
    name: 'Goa Weekend',
    description: 'Trip costs',
    members: const ['You', 'Ananya', 'Rohan'],
    category: ExpenseGroupCategory.trips,
    createdAt: DateTime(2026, 12, 28),
  );

  group('CreateExpenseRequest & ExpenseRequestModel', () {
    const useCase = CreateExpenseRequest();

    test('validates recipients, amount, and reason', () {
      expect(
        () => useCase(
          recipients: const [],
          amount: 500,
          reason: 'Dinner',
          dueDate: DateTime(2027, 1, 5),
          senderName: 'You',
          existingRequests: const [],
        ),
        throwsA(isA<ValidationFailure>()),
      );
      expect(
        () => useCase(
          recipients: const ['Ananya'],
          amount: 0,
          reason: 'Dinner',
          dueDate: DateTime(2027, 1, 5),
          senderName: 'You',
          existingRequests: const [],
        ),
        throwsA(isA<ValidationFailure>()),
      );
      expect(
        () => useCase(
          recipients: const ['Ananya'],
          amount: 500,
          reason: ' ',
          dueDate: DateTime(2027, 1, 5),
          senderName: 'You',
          existingRequests: const [],
        ),
        throwsA(isA<ValidationFailure>()),
      );
    });

    test('splits equally across multiple unique members with REQ- IDs', () {
      final created = useCase(
        recipients: const ['Ananya', 'rohan', 'ananya', 'Meera'],
        amount: 100.0,
        reason: 'Cab fare',
        dueDate: DateTime(2027, 1, 10),
        senderName: 'You',
        existingRequests: const [],
        groupId: sampleGroup.id,
        groupName: sampleGroup.name,
        splitEqually: true,
      );

      expect(created, hasLength(3));
      expect(created[0].id, matches(RegExp(r'^REQ-[A-Z0-9]{6}$')));
      expect(created.map((r) => r.id).toSet(), hasLength(3));
      expect(created[0].amount, 33.34);
      expect(created[1].amount, 33.33);
      expect(created[2].amount, 33.33);
      expect(created.every((r) => r.status == ExpenseRequestStatus.pending),
          isTrue);
    });

    test('round-trips JSON model and evaluates overdue status accurately', () {
      final past = DateTime.now().subtract(const Duration(days: 2));
      final request = ExpenseRequest(
        id: 'REQ-ABC123',
        groupId: sampleGroup.id,
        groupName: sampleGroup.name,
        senderName: 'You',
        recipientName: 'Ananya',
        amount: 750.0,
        reason: 'Villa booking deposit',
        dueDate: past,
        status: ExpenseRequestStatus.pending,
        createdAt: past.subtract(const Duration(days: 1)),
      );

      expect(request.isOverdueRelativeTo(DateTime.now()), isTrue);
      expect(
        request
            .copyWith(status: ExpenseRequestStatus.paid)
            .isOverdueRelativeTo(DateTime.now()),
        isFalse,
      );

      final json = ExpenseRequestModel.fromEntity(request).toJson();
      final restored = ExpenseRequestModel.fromJson(json).toEntity();
      expect(restored.id, request.id);
      expect(restored.recipientName, 'Ananya');
      expect(restored.amount, 750.0);
      expect(restored.reason, 'Villa booking deposit');
      expect(restored.status, ExpenseRequestStatus.pending);
    });
  });

  testWidgets(
      'RequestsScreen sends a new request and updates status through lifecycle',
      (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    var requests = <ExpenseRequest>[];

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: RequestsScreen(
          requests: requests,
          groups: [sampleGroup],
          onCreateRequests: (created) async {
            requests = [...created, ...requests];
          },
          onUpdateStatus: (id, status) async {
            requests = requests
                .map((r) => r.id == id ? r.copyWith(status: status) : r)
                .toList();
          },
          onDeleteRequest: (id) async {
            requests = requests.where((r) => r.id != id).toList();
          },
        ),
      ),
    );

    // Open Send Request sheet from AppBar icon button.
    await tester.tap(find.byTooltip(AppStrings.sendRequestCta));
    await tester.pumpAndSettle();
    expect(find.byType(SendRequestSheet), findsOneWidget);

    await tester.enterText(
      find.widgetWithText(TextFormField, AppStrings.requestAmountLabel),
      '650',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, AppStrings.requestReasonLabel),
      'Scooter fuel share',
    );

    final submitBtn = find.descendant(
      of: find.byType(SendRequestSheet),
      matching: find.widgetWithText(FilledButton, AppStrings.sendRequestCta),
    );
    await tester.ensureVisible(submitBtn);
    await tester.tap(submitBtn);
    await tester.pumpAndSettle();

    expect(requests, hasLength(1));
    expect(find.text('Scooter fuel share'), findsOneWidget);
    expect(find.text('₹650.00'), findsOneWidget);

    // Transition Pending -> Accepted -> Paid.
    await tester.tap(find.text('Accept'));
    await tester.pumpAndSettle();
    expect(requests.first.status, ExpenseRequestStatus.accepted);

    await tester.tap(find.text('Mark paid'));
    await tester.pumpAndSettle();
    expect(requests.first.status, ExpenseRequestStatus.paid);
    expect(tester.takeException(), isNull);
  });

  testWidgets('SendRequestSheet renders cleanly on compact mobile screens',
      (tester) async {
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: Scaffold(
          body: SendRequestSheet(
            groups: [sampleGroup],
            existingRequests: const [],
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text(AppStrings.sendRequestTitle), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
