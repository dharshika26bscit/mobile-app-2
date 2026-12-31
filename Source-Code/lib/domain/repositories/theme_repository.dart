import 'package:material_ui/material_ui.dart';

/// Abstraction for persisting the user's preferred [ThemeMode].
abstract class ThemeRepository {
  ThemeMode loadThemeMode();

  Future<void> saveThemeMode(ThemeMode mode);
}
