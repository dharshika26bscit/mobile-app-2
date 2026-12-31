import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:splitra/core/constants/app_strings.dart';
import 'package:splitra/core/theme/app_theme.dart';
import 'package:splitra/core/utils/validators.dart';
import 'package:splitra/data/datasources/local_storage_service.dart';
import 'package:splitra/data/repositories/local_profile_repository.dart';
import 'package:splitra/domain/entities/user_profile.dart';
import 'package:splitra/presentation/screens/profile/profile_screen.dart';

void main() {
  group('Validators.validatePhone', () {
    test('accepts empty optional phone and valid phone formats', () {
      expect(Validators.validatePhone(''), isNull);
      expect(Validators.validatePhone('+91 98765 43210'), isNull);
      expect(Validators.validatePhone('(415) 555-0199'), isNull);
    });

    test('rejects invalid phone numbers and required empty values', () {
      expect(
        Validators.validatePhone('', required: true),
        'Please enter your phone number',
      );
      expect(Validators.validatePhone('12345'), isNotNull);
      expect(Validators.validatePhone('+91 98abc 43210'), isNotNull);
    });
  });

  group('LocalProfileRepository', () {
    test('persists profile fields, photo URL removal, and password digest',
        () async {
      SharedPreferences.setMockInitialValues({});
      final storage = await LocalStorageService.create();
      final repo = LocalProfileRepository(storage);

      final initial = repo.loadProfile();
      expect(initial.name, LocalProfileRepository.defaultProfile.name);
      expect(repo.verifyPassword('demo123'), isTrue);

      const updated = UserProfile(
        name: 'Ananya Nair',
        email: 'ananya@splitra.app',
        phoneNumber: '+91 90000 12345',
        avatarStyle: AvatarStyle.ocean,
        photoUrl: 'https://example.com/ananya.png',
      );
      await repo.saveProfile(updated);

      final reloaded = repo.loadProfile();
      expect(reloaded.name, 'Ananya Nair');
      expect(reloaded.email, 'ananya@splitra.app');
      expect(reloaded.phoneNumber, '+91 90000 12345');
      expect(reloaded.avatarStyle, AvatarStyle.ocean);
      expect(reloaded.photoUrl, 'https://example.com/ananya.png');
      expect(reloaded.initials, 'AN');

      await repo.saveProfile(reloaded.copyWith(clearPhotoUrl: true));
      expect(repo.loadProfile().photoUrl, isNull);

      await repo.updatePassword('Splitra@2026');
      expect(repo.verifyPassword('WrongPass1'), isFalse);
      expect(repo.verifyPassword('Splitra@2026'), isTrue);
    });
  });

  testWidgets(
      'ProfileScreen supports photo style, edit profile, change password, and logout',
      (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    var currentProfile = const UserProfile(
      name: 'Dharshika R',
      email: 'dharshika@splitra.app',
      phoneNumber: '+91 98765 43210',
      avatarStyle: AvatarStyle.aurora,
    );
    String storedPassword = 'OldPassword1';
    var loggedOut = false;

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: StatefulBuilder(
          builder: (context, setState) => ProfileScreen(
            themeMode: ThemeMode.system,
            onThemeModeChanged: (_) {},
            profile: currentProfile,
            onUpdateProfile: (updated) async {
              setState(() => currentProfile = updated);
            },
            onVerifyCurrentPassword: (input) => input == storedPassword,
            onChangePassword: (next) async {
              storedPassword = next;
            },
            onSignOut: () => loggedOut = true,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Dharshika R'), findsWidgets);
    expect(find.text('dharshika@splitra.app'), findsWidgets);
    expect(find.text('+91 98765 43210'), findsWidgets);
    expect(find.text('DR'), findsOneWidget);

    // 1. Change profile photo style preset.
    await tester.tap(find.byTooltip('Change profile photo'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(ChoiceChip, 'Ocean'));
    await tester.pumpAndSettle();
    await tester.tap(
      find.widgetWithText(FilledButton, AppStrings.savePhotoCta),
    );
    await tester.pumpAndSettle();
    expect(currentProfile.avatarStyle, AvatarStyle.ocean);

    // 2. Edit profile with validation and save.
    await tester.tap(find.widgetWithText(FilledButton, AppStrings.editProfile));
    await tester.pumpAndSettle();
    final editSheet = find.byType(BottomSheet);
    await tester.enterText(
      find.descendant(of: editSheet, matching: find.byType(TextFormField)).at(2),
      '123',
    );
    await tester.tap(
      find.widgetWithText(FilledButton, AppStrings.saveChangesCta),
    );
    await tester.pumpAndSettle();
    expect(
      find.text('Enter a valid phone number (7–15 digits)'),
      findsOneWidget,
    );

    await tester.enterText(
      find.descendant(of: editSheet, matching: find.byType(TextFormField)).at(0),
      'Priya Kumar',
    );
    await tester.enterText(
      find.descendant(of: editSheet, matching: find.byType(TextFormField)).at(1),
      'priya@splitra.app',
    );
    await tester.enterText(
      find.descendant(of: editSheet, matching: find.byType(TextFormField)).at(2),
      '+91 91234 56789',
    );
    await tester.tap(
      find.widgetWithText(FilledButton, AppStrings.saveChangesCta),
    );
    await tester.pumpAndSettle();
    expect(currentProfile.name, 'Priya Kumar');
    expect(find.text('PK'), findsOneWidget);
    expect(find.text('priya@splitra.app'), findsWidgets);
    expect(find.text('+91 91234 56789'), findsWidgets);

    // 3. Change password: wrong current password then valid update.
    final listScroll = find.byType(Scrollable).first;
    await tester.scrollUntilVisible(
      find.text(AppStrings.changePassword),
      200,
      scrollable: listScroll,
    );
    await tester.ensureVisible(find.text(AppStrings.changePassword));
    await tester.pumpAndSettle();
    await tester.tap(find.text(AppStrings.changePassword));
    await tester.pumpAndSettle();
    final pwSheet = find.byType(BottomSheet);
    final pwFields = find.descendant(
      of: pwSheet,
      matching: find.byType(TextFormField),
    );
    await tester.enterText(pwFields.at(0), 'WrongPass1');
    await tester.enterText(pwFields.at(1), 'NewSplitra@9');
    await tester.enterText(pwFields.at(2), 'NewSplitra@9');
    await tester.tap(
      find.widgetWithText(FilledButton, AppStrings.updatePasswordCta),
    );
    await tester.pumpAndSettle();
    expect(find.text('Current password is incorrect'), findsOneWidget);

    await tester.enterText(pwFields.at(0), 'OldPassword1');
    await tester.tap(
      find.widgetWithText(FilledButton, AppStrings.updatePasswordCta),
    );
    await tester.pumpAndSettle();
    expect(storedPassword, 'NewSplitra@9');

    // 4. Logout confirmation dialog: cancel then confirm.
    await tester.scrollUntilVisible(
      find.text(AppStrings.logoutTitle),
      250,
      scrollable: listScroll,
    );
    await tester.ensureVisible(find.text(AppStrings.logoutTitle));
    await tester.pumpAndSettle();
    await tester.tap(find.text(AppStrings.logoutTitle));
    await tester.pumpAndSettle();
    expect(find.text(AppStrings.logoutConfirmTitle), findsOneWidget);
    await tester.tap(find.widgetWithText(TextButton, AppStrings.cancelCta));
    await tester.pumpAndSettle();
    expect(loggedOut, isFalse);

    await tester.tap(find.text(AppStrings.logoutTitle));
    await tester.pumpAndSettle();
    await tester.tap(
      find.descendant(
        of: find.byType(AlertDialog),
        matching: find.widgetWithText(FilledButton, AppStrings.logoutTitle),
      ),
    );
    await tester.pumpAndSettle();
    expect(loggedOut, isTrue);
  });

  testWidgets('ProfileScreen renders cleanly on compact 320x640 viewport',
      (tester) async {
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: ProfileScreen(
          themeMode: ThemeMode.light,
          onThemeModeChanged: (_) {},
          onSignOut: () {},
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });
}
