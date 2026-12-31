import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:splitra/app.dart';
import 'package:splitra/presentation/screens/activity/activity_screen.dart';
import 'package:splitra/presentation/screens/groups/groups_screen.dart';
import 'package:splitra/presentation/screens/profile/profile_screen.dart';

void main() {
  testWidgets('Splitra navigates tabs, filters lists, and opens quick add sheet',
      (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const SplitraApp(skipIntro: true));
    await tester.pumpAndSettle();

    expect(find.text('Splitra'), findsWidgets);
    expect(find.text('₹1840.00'), findsOneWidget);
    expect(find.text('Total shared expenses'), findsOneWidget);
    expect(find.text('Pending requests'), findsOneWidget);
    expect(find.text('Completed payments'), findsOneWidget);

    final homeList = find.byType(Scrollable).first;
    await tester.scrollUntilVisible(find.text('Quick actions'), 250,
        scrollable: homeList);
    expect(find.text('Quick actions'), findsOneWidget);

    await tester.scrollUntilVisible(find.text('Group summaries'), 250,
        scrollable: homeList);
    expect(find.text('Group summaries'), findsOneWidget);

    await tester.scrollUntilVisible(find.text('Recent activity'), 250,
        scrollable: homeList);
    expect(find.text('Recent activity'), findsOneWidget);

    // Open Quick Add bottom sheet from the floating action button.
    await tester.tap(find.text('Split'));
    await tester.pumpAndSettle();
    expect(find.text('Add shared expense'), findsOneWidget);
    Navigator.of(tester.element(find.text('Add shared expense'))).pop();
    await tester.pumpAndSettle();

    final navBar = find.byType(NavigationBar);

    // Switch to Groups and filter.
    await tester.tap(find.descendant(of: navBar, matching: find.text('Groups')));
    await tester.pumpAndSettle();
    final groupsView = find.byType(GroupsScreen);
    expect(
      find.descendant(of: groupsView, matching: find.text('Goa Weekend')),
      findsOneWidget,
    );

    await tester.tap(find.widgetWithText(FilterChip, 'Trips'));
    await tester.pumpAndSettle();
    expect(
      find.descendant(of: groupsView, matching: find.text('Goa Weekend')),
      findsOneWidget,
    );
    expect(
      find.descendant(of: groupsView, matching: find.text('Flat 3B Expenses')),
      findsNothing,
    );

    await tester.enterText(
      find.descendant(of: groupsView, matching: find.byType(TextField)),
      'no-such-group',
    );
    await tester.pumpAndSettle();
    expect(find.text('No matching groups'), findsOneWidget);

    await tester.tap(find.text('Clear filter'));
    await tester.pumpAndSettle();
    expect(
      find.descendant(of: groupsView, matching: find.text('Flat 3B Expenses')),
      findsOneWidget,
    );

    // Switch to Activity and toggle filter chips.
    await tester.tap(
      find.descendant(of: navBar, matching: find.text('Activity')),
    );
    await tester.pumpAndSettle();
    expect(find.text('Monthly summary'), findsOneWidget);
    await tester.tap(find.widgetWithText(ChoiceChip, 'Settled'));
    await tester.pumpAndSettle();
    expect(
      find.descendant(
        of: find.byType(ActivityScreen),
        matching: find.text('Settled with Rohan'),
      ),
      findsOneWidget,
    );

    // Switch to Profile and toggle theme mode.
    await tester.tap(
      find.descendant(of: navBar, matching: find.text('Profile')),
    );
    await tester.pumpAndSettle();
    final segmentedFinder = find.byType(SegmentedButton<ThemeMode>);
    final profileList = find
        .descendant(
          of: find.byType(ProfileScreen),
          matching: find.byType(Scrollable),
        )
        .first;
    await tester.scrollUntilVisible(
      segmentedFinder,
      250,
      scrollable: profileList,
    );
    await tester.ensureVisible(segmentedFinder);
    await tester.pumpAndSettle();
    await tester.tap(
      find.descendant(of: segmentedFinder, matching: find.text('Dark')),
    );
    await tester.pumpAndSettle();
    final segmented = tester.widget<SegmentedButton<ThemeMode>>(
      segmentedFinder,
    );
    expect(segmented.selected, {ThemeMode.dark});
  });

  testWidgets('Splitra adapts cleanly on compact mobile screens',
      (tester) async {
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const SplitraApp(skipIntro: true));
    await tester.pumpAndSettle();

    expect(find.byType(NavigationBar), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Splitra switches to NavigationRail on expanded screens',
      (tester) async {
    tester.view.physicalSize = const Size(840, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const SplitraApp(skipIntro: true));
    await tester.pumpAndSettle();

    expect(find.byType(NavigationRail), findsOneWidget);
    expect(find.byType(NavigationBar), findsNothing);
    expect(tester.takeException(), isNull);
  });
}
