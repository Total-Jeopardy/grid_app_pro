import 'package:shared_preferences/shared_preferences.dart';

const kThemeModeKey = 'theme_mode';
const kHasOnboardedKey = 'has_onboarded';

abstract class AppKvStore {
  Future<void> setString(String key, String value);
  Future<String?> getString(String key);
  Future<void> setBool(String key, bool value);
  Future<bool?> getBool(String key);
}

class SharedPrefsAppKvStore implements AppKvStore {
  SharedPrefsAppKvStore() : _prefsFuture = SharedPreferences.getInstance();

  final Future<SharedPreferences> _prefsFuture;

  Future<SharedPreferences> get _prefs => _prefsFuture;

  @override
  Future<String?> getString(String key) async {
    final prefs = await _prefs;
    return prefs.getString(key);
  }

  @override
  Future<void> setString(String key, String value) async {
    final prefs = await _prefs;
    await prefs.setString(key, value);
  }

  @override
  Future<bool?> getBool(String key) async {
    final prefs = await _prefs;
    return prefs.getBool(key);
  }

  @override
  Future<void> setBool(String key, bool value) async {
    final prefs = await _prefs;
    await prefs.setBool(key, value);
  }
}
