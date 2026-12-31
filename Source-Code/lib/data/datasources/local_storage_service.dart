import 'package:shared_preferences/shared_preferences.dart';

/// Thin wrapper over SharedPreferences for offline-first key-value persistence.
class LocalStorageService {
  LocalStorageService(this._preferences);

  final SharedPreferences _preferences;

  static Future<LocalStorageService> create() async {
    final preferences = await SharedPreferences.getInstance();
    return LocalStorageService(preferences);
  }

  String? readString(String key) => _preferences.getString(key);

  Future<bool> writeString(String key, String value) =>
      _preferences.setString(key, value);

  bool? readBool(String key) => _preferences.getBool(key);

  Future<bool> writeBool(String key, bool value) =>
      _preferences.setBool(key, value);

  Future<bool> remove(String key) => _preferences.remove(key);
}
