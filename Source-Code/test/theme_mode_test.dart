import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:splitra/app.dart';
import 'package:splitra/core/constants/app_constants.dart';
import 'package:splitra/core/constants/app_strings.dart';
import 'package:splitra/core/theme/app_colors.dart';
import 'package:splitra/data/datasources/local_storage_service.dart';
import 'package:splitra/data/repositories/local_theme_repository.dart';
import 'package:splitra/presentation/screens/profile/profile_screen.dart';
import 'package:splitra/presentation/widgets/theme_switcher_button.dart';

void main() {
  group('LocalThemeRepository', () {
    test('defaults to system and persists light, dark, and system modes',
        () async {
      SharedPreferences.setMockInitialValues({});
      final storage = await LocalStorageService.create();
      final repo = LocalThemeRepository(storage);

      expect(repo.loadThemeMode(), ThemeMode.system);

      await repo.saveThemeMode(ThemeMode.dark);
      expect(repo.loadThemeMode(), ThemeMode.dark);
      expect(storage.readString(AppConstants.themeModeStorageKey), 'dark');

      await repo.saveThemeMode(ThemeMode.light);
      expect(repo.loadThemeMode(), ThemeMode.light);
      expect(storage.readString(AppConstants.themeModeStorageKey), 'light');

      await repo.saveThemeMode(ThemeMode.system);
      expect(repo.loadThemeMode(), ThemeMode.system);
    });

    test('falls back to system for unrecognized stored values', () async {
      SharedPreferences.setMockInitialValues({
        AppConstants.themeModeStorageKey: 'sepia',
      });
      final storage = await LocalStorageService.create();
      final repo = LocalThemeRepository(storage);
      expect(repo.loadThemeMode(), ThemeMode.system);
    });
  });

  testWidgets(
      'Splitra restores saved dark theme, toggles globally, and persists changes',
      (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    SharedPreferences.setMockInitialValues({
      AppConstants.themeModeStorageKey: 'dark',
    });
    final storage = await LocalStorageService.create();

    await tester.pumpWidget(SplitraApp(localStorage: storage, skipIntro: true));
    await tester.pumpAndSettle();

    // App restores dark theme from LocalStorageService on cold start.
    var materialApp = tester.widget<MaterialApp>(find.byType(MaterialApp));
    expect(materialApp.themeMode, ThemeMode.dark);
    expect(
      materialApp.darkTheme?.scaffoldBackgroundColor,
      AppColors.darkBackground,
    );

    // Toggle to light mode from the HomeScreen header ThemeSwitcherButton.
    await tester.tap(find.byTooltip(AppStrings.switchToLightMode));
    await tester.pumpAndSettle();

    materialApp = tester.widget<MaterialApp>(find.byType(MaterialApp));
    expect(materialApp.themeMode, ThemeMode.light);
    expect(storage.readString(AppConstants.themeModeStorageKey), 'light');
    expect(
      materialApp.theme?.scaffoldBackgroundColor,
      AppColors.lightBackground,
    );

    // Navigate to ProfileScreen and switch back to Dark via preview tile.
    await tester.tap(
      find.descendant(
        of: find.byType(NavigationBar),
        matching: find.text(AppStrings.navProfile),
      ),
    );
    await tester.pumpAndSettle();

    final previewGrid = find.byType(ThemeModePreviewGrid);
    final profileList = find
        .descendant(
          of: find.byType(ProfileScreen),
          matching: find.byType(Scrollable),
        )
        .first;
    await tester.scrollUntilVisible(previewGrid, 250, scrollable: profileList);
    await tester.ensureVisible(previewGrid);
    await tester.pumpAndSettle();
    await tester.tap(
      find.descendant(of: previewGrid, matching: find.text('Dark')),
    );
    await tester.pumpAndSettle();

    materialApp = tester.widget<MaterialApp>(find.byType(MaterialApp));
    expect(materialApp.themeMode, ThemeMode.dark);
    expect(storage.readString(AppConstants.themeModeStorageKey), 'dark');
  });

  testWidgets('Splitra renders cleanly at 320x640 in both light and dark modes',
      (tester) async {
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    SharedPreferences.setMockInitialValues({
      AppConstants.themeModeStorageKey: 'light',
    });
    final storage = await LocalStorageService.create();

    await tester.pumpWidget(SplitraApp(localStorage: storage, skipIntro: true));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);

    await tester.tap(find.byTooltip(AppStrings.switchToDarkMode));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(storage.readString(AppConstants.themeModeStorageKey), 'dark');
  });
}
