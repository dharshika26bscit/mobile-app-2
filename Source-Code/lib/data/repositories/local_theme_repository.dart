import 'package:material_ui/material_ui.dart';

import '../../core/constants/app_constants.dart';
import '../../domain/repositories/theme_repository.dart';
import '../datasources/local_storage_service.dart';

/// Offline-first [ThemeRepository] backed by [LocalStorageService].
class LocalThemeRepository implements ThemeRepository {
  LocalThemeRepository(this._storage);

  final LocalStorageService? _storage;

  @override
  ThemeMode loadThemeMode() {
    final stored = _storage?.readString(AppConstants.themeModeStorageKey);
    return switch (stored) {
      'dark' => ThemeMode.dark,
      'light' => ThemeMode.light,
      _ => ThemeMode.system,
    };
  }

  @override
  Future<void> saveThemeMode(ThemeMode mode) async {
    final storage = _storage;
    if (storage == null) return;
    final value = switch (mode) {
      ThemeMode.dark => 'dark',
      ThemeMode.light => 'light',
      ThemeMode.system => 'system',
    };
    await storage.writeString(AppConstants.themeModeStorageKey, value);
  }
}
