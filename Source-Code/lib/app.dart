import 'package:material_ui/material_ui.dart';

import 'core/constants/app_constants.dart';
import 'core/constants/app_strings.dart';
import 'core/theme/app_theme.dart';
import 'data/datasources/local_storage_service.dart';
import 'presentation/screens/activity/activity_screen.dart';
import 'presentation/screens/groups/groups_screen.dart';
import 'presentation/screens/home/home_screen.dart';
import 'presentation/screens/profile/profile_screen.dart';

/// Root widget configuring Material 3 themes and primary navigation shell.
class SplitraApp extends StatefulWidget {
  const SplitraApp({super.key, this.localStorage});

  final LocalStorageService? localStorage;

  @override
  State<SplitraApp> createState() => _SplitraAppState();
}

class _SplitraAppState extends State<SplitraApp> {
  int _selectedIndex = 0;
  late ThemeMode _themeMode = _loadInitialThemeMode();

  ThemeMode _loadInitialThemeMode() {
    final stored = widget.localStorage?.readString(
      AppConstants.themeModeStorageKey,
    );
    return switch (stored) {
      'dark' => ThemeMode.dark,
      'light' => ThemeMode.light,
      _ => ThemeMode.system,
    };
  }

  void _toggleDarkMode(bool enabled) {
    final nextMode = enabled ? ThemeMode.dark : ThemeMode.light;
    setState(() => _themeMode = nextMode);
    widget.localStorage?.writeString(
      AppConstants.themeModeStorageKey,
      enabled ? 'dark' : 'light',
    );
  }

  void _selectTab(int index) {
    setState(() => _selectedIndex = index);
  }

  @override
  Widget build(BuildContext context) {
    final isDarkMode = _themeMode == ThemeMode.dark;

    final screens = <Widget>[
      HomeScreen(
        onOpenGroups: () => _selectTab(1),
        onOpenActivity: () => _selectTab(2),
      ),
      const GroupsScreen(),
      const ActivityScreen(),
      ProfileScreen(
        isDarkMode: isDarkMode,
        onToggleDarkMode: _toggleDarkMode,
      ),
    ];

    return MaterialApp(
      title: AppConstants.appName,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: _themeMode,
      home: Scaffold(
        body: IndexedStack(
          index: _selectedIndex,
          children: screens,
        ),
        bottomNavigationBar: NavigationBar(
          selectedIndex: _selectedIndex,
          onDestinationSelected: _selectTab,
          destinations: const [
            NavigationDestination(
              icon: Icon(Icons.home_outlined),
              selectedIcon: Icon(Icons.home_rounded),
              label: AppStrings.navHome,
            ),
            NavigationDestination(
              icon: Icon(Icons.groups_outlined),
              selectedIcon: Icon(Icons.groups_rounded),
              label: AppStrings.navGroups,
            ),
            NavigationDestination(
              icon: Icon(Icons.receipt_long_outlined),
              selectedIcon: Icon(Icons.receipt_long_rounded),
              label: AppStrings.navActivity,
            ),
            NavigationDestination(
              icon: Icon(Icons.person_outline_rounded),
              selectedIcon: Icon(Icons.person_rounded),
              label: AppStrings.navProfile,
            ),
          ],
        ),
      ),
    );
  }
}
