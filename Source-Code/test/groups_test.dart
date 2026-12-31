import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:splitra/core/constants/app_strings.dart';
import 'package:splitra/core/errors/failures.dart';
import 'package:splitra/core/theme/app_theme.dart';
import 'package:splitra/core/utils/group_id_generator.dart';
import 'package:splitra/data/models/expense_group_model.dart';
import 'package:splitra/domain/entities/expense_group.dart';
import 'package:splitra/domain/usecases/create_expense_group.dart';
import 'package:splitra/presentation/screens/groups/groups_screen.dart';
import 'package:splitra/presentation/widgets/group_details_sheet.dart';

void main() {
  group('GroupIdGenerator & CreateExpenseGroup', () {
    test('generates unique GRP-XXXXXX IDs avoiding collisions', () {
      final seen = <String>{};
      for (var i = 0; i < 40; i++) {
        final id = GroupIdGenerator.generate(existingIds: seen);
        expect(id, matches(RegExp(r'^GRP-[A-Z0-9]{6}$')));
        expect(seen.add(id), isTrue);
      }
    });

    test('validates inputs, deduplicates members, and trims values', () {
      const useCase = CreateExpenseGroup();
      expect(
        () => useCase(
          name: 'A',
          description: '',
          members: const ['You'],
          category: ExpenseGroupCategory.trips,
          existingGroups: const [],
        ),
        throwsA(isA<ValidationFailure>()),
      );
      expect(
        () => useCase(
          name: 'Road Trip',
          description: '',
          members: const ['   '],
          category: ExpenseGroupCategory.trips,
          existingGroups: const [],
        ),
        throwsA(isA<ValidationFailure>()),
      );

      final group = useCase(
        name: '  Ooty Trip  ',
        description: '  Cab and stay  ',
        members: const ['You', 'Ananya', 'ananya', 'Rohan'],
        category: ExpenseGroupCategory.trips,
        existingGroups: const [],
      );
      expect(group.name, 'Ooty Trip');
      expect(group.description, 'Cab and stay');
      expect(group.members, ['You', 'Ananya', 'Rohan']);
      expect(group.id, startsWith('GRP-'));
    });

    test('serializes and deserializes ExpenseGroupModel cleanly', () {
      final entity = ExpenseGroup(
        id: 'GRP-ABC123',
        name: 'Team Lunch',
        description: 'Friday biryani outing',
        members: const ['You', 'Meera', 'Kabir'],
        category: ExpenseGroupCategory.food,
        createdAt: DateTime(2026, 12, 31, 12, 0),
        balance: 250.5,
        lastActivityLabel: 'Today',
      );
      final json = ExpenseGroupModel.fromEntity(entity).toJson();
      final restored = ExpenseGroupModel.fromJson(json).toEntity();

      expect(restored.id, entity.id);
      expect(restored.name, entity.name);
      expect(restored.description, entity.description);
      expect(restored.members, entity.members);
      expect(restored.category, entity.category);
      expect(restored.balance, entity.balance);
    });
  });

  testWidgets(
      'GroupsScreen creates a group with unique ID and displays its details',
      (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    var groups = <ExpenseGroup>[];

    await tester.pumpWidget(
      StatefulBuilder(
        builder: (context, setState) {
          return MaterialApp(
            theme: AppTheme.light,
            home: GroupsScreen(
              groups: groups,
              onCreateGroup: (group) async {
                setState(() => groups = [group, ...groups]);
              },
            ),
          );
        },
      ),
    );

    // Open Create Group sheet.
    await tester.tap(find.byTooltip(AppStrings.createGroupTitle));
    await tester.pumpAndSettle();
    expect(find.text(AppStrings.createGroupTitle), findsOneWidget);
    expect(find.textContaining('GRP-'), findsOneWidget);

    // Fill group name, description, and comma-separated members.
    await tester.enterText(
      find.widgetWithText(TextFormField, AppStrings.groupNameLabel),
      'Kodaikanal Trip',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, AppStrings.groupDescriptionLabel),
      'Cottage stay and campfire',
    );
    await tester.enterText(
      find.byWidgetPredicate(
        (w) =>
            w is TextField &&
            w.decoration?.hintText == AppStrings.groupMemberHint,
      ),
      'Ananya, Rohan',
    );
    await tester.tap(find.widgetWithText(FilledButton, AppStrings.addMemberCta));
    await tester.pumpAndSettle();

    expect(find.text('Ananya'), findsOneWidget);
    expect(find.text('Rohan'), findsOneWidget);

    // Submit form.
    await tester.ensureVisible(
      find.widgetWithText(FilledButton, AppStrings.createGroupCta),
    );
    await tester.tap(
      find.widgetWithText(FilledButton, AppStrings.createGroupCta),
    );
    await tester.pumpAndSettle();

    expect(groups, hasLength(1));
    final created = groups.first;
    expect(created.name, 'Kodaikanal Trip');
    expect(created.description, 'Cottage stay and campfire');
    expect(created.members, ['You', 'Ananya', 'Rohan']);
    expect(created.id, matches(RegExp(r'^GRP-[A-Z0-9]{6}$')));

    // Verify group card displays name, description, and unique ID.
    expect(find.text('Kodaikanal Trip'), findsOneWidget);
    expect(find.text('Cottage stay and campfire'), findsOneWidget);
    expect(find.text(created.id), findsOneWidget);

    // Tap card to open group details sheet.
    await tester.tap(find.text('Kodaikanal Trip'));
    await tester.pumpAndSettle();
    expect(find.byType(GroupDetailsSheet), findsOneWidget);
    expect(find.text('Group members (3)'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('CreateGroupSheet fits cleanly on compact mobile screens',
      (tester) async {
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: GroupsScreen(
          groups: const [],
          onCreateGroup: (_) async {},
        ),
      ),
    );

    await tester.tap(find.byTooltip(AppStrings.createGroupTitle));
    await tester.pumpAndSettle();
    expect(find.text(AppStrings.createGroupTitle), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
