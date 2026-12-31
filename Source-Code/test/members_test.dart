import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:splitra/core/constants/app_strings.dart';
import 'package:splitra/core/errors/failures.dart';
import 'package:splitra/core/theme/app_theme.dart';
import 'package:splitra/data/models/expense_group_model.dart';
import 'package:splitra/domain/entities/expense_group.dart';
import 'package:splitra/domain/entities/group_member.dart';
import 'package:splitra/domain/usecases/add_group_member.dart';
import 'package:splitra/presentation/widgets/add_member_sheet.dart';
import 'package:splitra/presentation/widgets/group_details_sheet.dart';

void main() {
  final baseGroup = ExpenseGroup(
    id: 'GRP-TEST01',
    name: 'Weekend Getaway',
    description: 'Cabin and food',
    members: const ['You'],
    category: ExpenseGroupCategory.trips,
    createdAt: DateTime(2026, 12, 31),
  );

  group('AddGroupMember use case', () {
    const useCase = AddGroupMember();

    test('adds member by name with active status and rejects duplicates', () {
      final updated = useCase(
        group: baseGroup,
        method: MemberInviteMethod.manual,
        name: 'Karthik Nair',
        role: MemberRole.coAdmin,
      );

      expect(updated.memberProfiles, hasLength(2));
      final added = updated.memberProfiles.last;
      expect(added.name, 'Karthik Nair');
      expect(added.initials, 'KN');
      expect(added.role, MemberRole.coAdmin);
      expect(added.status, ParticipationStatus.active);

      expect(
        () => useCase(
          group: updated,
          method: MemberInviteMethod.manual,
          name: 'karthik nair',
        ),
        throwsA(isA<ValidationFailure>()),
      );
    });

    test('adds member by email with pending status and derives name', () {
      final updated = useCase(
        group: baseGroup,
        method: MemberInviteMethod.email,
        email: 'ananya.rao@splitra.app',
      );

      final added = updated.memberProfiles.last;
      expect(added.name, 'Ananya Rao');
      expect(added.email, 'ananya.rao@splitra.app');
      expect(added.status, ParticipationStatus.pending);
      expect(added.inviteMethod, MemberInviteMethod.email);
    });

    test('generates invitation link and tracks pending invite', () {
      final link = AddGroupMember.generateInviteLink(baseGroup.id);
      expect(link, startsWith('https://splitra.app/join/grp-test01?code='));

      final updated = useCase(
        group: baseGroup,
        method: MemberInviteMethod.inviteLink,
        name: 'College Friend',
        inviteLink: link,
      );
      final added = updated.memberProfiles.last;
      expect(added.inviteLink, link);
      expect(added.status, ParticipationStatus.pending);

      expect(
        () => useCase(
          group: baseGroup,
          method: MemberInviteMethod.inviteLink,
          inviteLink: 'not-a-valid-url',
        ),
        throwsA(isA<ValidationFailure>()),
      );
    });

    test('persists memberProfiles and migrates legacy groups without them', () {
      final withEmail = useCase(
        group: baseGroup,
        method: MemberInviteMethod.email,
        email: 'meera@splitra.app',
        role: MemberRole.coAdmin,
      );
      final json = ExpenseGroupModel.fromEntity(withEmail).toJson();
      final restored = ExpenseGroupModel.fromJson(json).toEntity();
      expect(restored.memberProfiles.last.email, 'meera@splitra.app');
      expect(restored.memberProfiles.last.role, MemberRole.coAdmin);
      expect(restored.memberProfiles.last.status, ParticipationStatus.pending);

      // Legacy JSON with only string list `members`.
      final legacy = ExpenseGroupModel.fromJson({
        'id': 'GRP-LEGACY',
        'name': 'Legacy Group',
        'description': '',
        'members': ['You', 'Rohan'],
        'category': 'home',
        'createdAt': '2026-12-30T10:00:00.000',
        'balance': 0,
      }).toEntity();
      expect(legacy.memberProfiles, hasLength(2));
      expect(legacy.memberProfiles.first.role, MemberRole.admin);
      expect(legacy.memberProfiles.last.role, MemberRole.member);
    });
  });

  testWidgets(
      'GroupDetailsSheet adds members by name, email, and link and shows badges',
      (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    ExpenseGroup currentGroup = baseGroup;

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: Scaffold(
          body: GroupDetailsSheet(
            group: currentGroup,
            onGroupUpdated: (updated) async {
              currentGroup = updated;
            },
          ),
        ),
      ),
    );

    expect(find.text('Admin'), findsOneWidget);
    expect(find.text('Active'), findsOneWidget);

    // 1. Add by Name with Co-admin role.
    await tester.ensureVisible(find.text(AppStrings.addMemberConfirmCta));
    await tester.tap(find.text(AppStrings.addMemberConfirmCta));
    await tester.pumpAndSettle();

    expect(find.byType(AddMemberSheet), findsOneWidget);
    await tester.enterText(
      find.widgetWithText(TextFormField, AppStrings.fullNameLabel),
      'Priya Sharma',
    );
    await tester.tap(find.widgetWithText(ChoiceChip, 'Co-admin'));
    await tester.pumpAndSettle();
    final addMemberSubmit = find.descendant(
      of: find.byType(AddMemberSheet),
      matching: find.widgetWithText(
        FilledButton,
        AppStrings.addMemberConfirmCta,
      ),
    );
    await tester.ensureVisible(addMemberSubmit);
    await tester.tap(addMemberSubmit);
    await tester.pumpAndSettle();

    expect(find.text('Priya Sharma'), findsOneWidget);
    expect(find.text('Co-admin'), findsOneWidget);

    // 2. Add by Email (Pending status).
    await tester.ensureVisible(find.text(AppStrings.addMemberConfirmCta));
    await tester.tap(find.text(AppStrings.addMemberConfirmCta));
    await tester.pumpAndSettle();
    await tester.tap(find.text(AppStrings.inviteByEmail));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.widgetWithText(TextFormField, AppStrings.emailLabel),
      'dev@splitra.app',
    );
    await tester.ensureVisible(
      find.widgetWithText(FilledButton, AppStrings.sendInviteCta),
    );
    await tester.tap(
      find.widgetWithText(FilledButton, AppStrings.sendInviteCta),
    );
    await tester.pumpAndSettle();

    expect(find.text('dev@splitra.app'), findsOneWidget);
    expect(find.text('Pending'), findsOneWidget);

    // 3. Add by Invitation link.
    await tester.ensureVisible(find.text(AppStrings.addMemberConfirmCta));
    await tester.tap(find.text(AppStrings.addMemberConfirmCta));
    await tester.pumpAndSettle();
    await tester.tap(find.text(AppStrings.inviteByLink));
    await tester.pumpAndSettle();
    expect(find.textContaining('https://splitra.app/join/'), findsOneWidget);
    await tester.ensureVisible(
      find.widgetWithText(FilledButton, AppStrings.saveInviteLinkCta),
    );
    await tester.tap(
      find.widgetWithText(FilledButton, AppStrings.saveInviteLinkCta),
    );
    await tester.pumpAndSettle();

    expect(currentGroup.memberCount, 4);
    expect(currentGroup.activeMemberCount, 2);
    expect(currentGroup.pendingMemberCount, 2);
    expect(tester.takeException(), isNull);
  });

  testWidgets('AddMemberSheet fits cleanly on compact mobile screens',
      (tester) async {
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: Scaffold(
          body: AddMemberSheet(group: baseGroup),
        ),
      ),
    );

    expect(find.text(AppStrings.addMemberTitle), findsOneWidget);
    await tester.tap(find.text(AppStrings.inviteByLink));
    await tester.pumpAndSettle();
    expect(find.textContaining('https://splitra.app/join/'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
